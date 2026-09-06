import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'notification_service.dart';

class FirebaseLinkService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NotificationService _notificationService;

  FirebaseLinkService(this._notificationService) {
    _listenToLinkRequests();
  }

  // Send a link request (Caregiver -> Patient)
  Future<void> sendLinkRequest(String shareCode, String caregiverName) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final cleanCode = shareCode.trim().toUpperCase();
    // Find the patient by shareCode
    final snapshot = await _firestore.collection('users').where('shareCode', isEqualTo: cleanCode).get();
    
    if (snapshot.docs.isEmpty) {
      throw Exception('No patient found with code "$cleanCode". Please verify the code.');
    }
    
    final patientDoc = snapshot.docs.first;
    final patientUid = patientDoc.id;
    final patientName = (patientDoc.data())['name'] ?? 'Patient';

    // 1. Check if patient is already linked to this caregiver
    final caregiverDoc = await _firestore.collection('users').doc(user.uid).get();
    final linkedPatients = List<String>.from(caregiverDoc.data()?['linkedPatients'] ?? []);
    if (linkedPatients.contains(patientUid)) {
      throw Exception('This patient is already linked to your account.');
    }

    // 2. Check if a request has ALREADY been sent and is currently pending
    final existingPending = await _firestore
        .collection('link_requests')
        .where('caregiverId', isEqualTo: user.uid)
        .where('patientId', isEqualTo: patientUid)
        .where('status', isEqualTo: 'pending')
        .limit(1)
        .get();

    if (existingPending.docs.isNotEmpty) {
      throw Exception('Request Already Sent: A connection request for $patientName is already pending approval.');
    }

    await _firestore.collection('link_requests').add({
      'caregiverId': user.uid,
      'caregiverName': caregiverName,
      'patientId': patientUid,
      'patientName': patientName,
      'shareCode': cleanCode,
      'status': 'pending',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Accept a link request (Patient -> Caregiver)
  Future<void> acceptLinkRequest(String requestId, String caregiverId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // 1. Update Request
    await _firestore.collection('link_requests').doc(requestId).update({
      'status': 'accepted',
      'acceptedAt': FieldValue.serverTimestamp(),
    });

    // 2. Update Patient Document
    await _firestore.collection('users').doc(user.uid).set({
      'linkedCaregiverId': caregiverId,
      'linkedCaregiverIds': FieldValue.arrayUnion([caregiverId]),
    }, SetOptions(merge: true));

    // 3. Update Caregiver Document
    await _firestore.collection('users').doc(caregiverId).set({
      'linkedPatients': FieldValue.arrayUnion([user.uid]),
    }, SetOptions(merge: true));
  }

  // Reject a link request
  Future<void> rejectLinkRequest(String requestId) async {
    await _firestore.collection('link_requests').doc(requestId).update({
      'status': 'rejected',
    });
  }

  // Background Stream Listener for Notifications
  void _listenToLinkRequests() {
    _auth.authStateChanges().listen((user) {
      if (user == null) return;
      
      // Listen for incoming requests (For Patient)
      _firestore
          .collection('link_requests')
          .where('patientId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'pending')
          .snapshots()
          .listen((snapshot) {
        for (var change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.added) {
            final data = change.doc.data();
            if (data != null) {
              _notificationService.showNotification(
                id: change.doc.id.hashCode,
                title: 'New Caregiver Request',
                body: '${data['caregiverName'] ?? 'Someone'} wants to connect as your caregiver.',
              );
            }
          }
        }
      });

      // Listen for accepted requests (For Caregiver)
      _firestore
          .collection('link_requests')
          .where('caregiverId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'accepted')
          .snapshots()
          .listen((snapshot) {
        for (var change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.modified) {
            // Usually it goes from pending -> accepted
            _notificationService.showNotification(
              id: change.doc.id.hashCode,
              title: 'Request Accepted',
              body: 'A patient has accepted your connection request.',
            );
          }
        }
      });
    });
  }
}
