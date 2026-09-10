import asyncio
import os
import edge_tts

PHRASES = {
    "hi": {
        "voice": "hi-IN-SwaraNeural",
        "rate": "+6%",  # Natural, fluent flow without dragging
        "clips": {
            "greeting": "नमस्ते, मैं आपकी मदद के लिए यहाँ हूँ, आप आज कैसा महसूस कर रहे हैं?",
            "calm_anxiety": "कोई बात नहीं, कभी-कभी घबराहट होती है, एक लंबी और गहरी सांस लीजिए, सब ठीक हो जाएगा।",
            "open_focus": "आपके लिए फोकस फाइंडर गेम शुरू कर रही हूँ, पूरा ध्यान लगाइए!",
            "open_pattern": "पैटर्न पाथ गेम शुरू कर रही हूँ, टाइल्स को ध्यान से याद रखिए!",
            "open_memory": "मेमोरी मैच गेम शुरू कर रही हूँ, अपना सर्वश्रेष्ठ प्रयास कीजिए!",
            "pattern_watch": "पैटर्न को ध्यान से देखिए।",
            "pattern_win": "बहुत बढ़िया, आपने पूरा पैटर्न बिल्कुल सही याद रखा!",
            "match_find": "सभी मैचिंग कार्ड्स ढूंढिए!",
            "match_win": "शाबाश, आपने सभी कार्ड्स सही मिला दिए!",
            "recall_images": "चित्रों को ध्यान से याद रखिए।",
        }
    },
    "en": {
        "voice": "en-IN-NeerjaExpressiveNeural",
        "rate": "+8%",  # Brisk, natural conversational cadence with minimal pauses
        "clips": {
            "greeting": "Hello and welcome to NeuroVerse, I am here to help you, how are you feeling today?",
            "calm_anxiety": "Don't worry, it is completely okay, take a deep gentle breath, everything will be fine.",
            "open_focus": "Opening Focus Finder game for you, let's focus and have fun!",
            "open_pattern": "Starting the Pattern Path game, watch the tiles closely and remember the path!",
            "open_memory": "Starting the Memory Match game for you, best of luck!",
            "pattern_watch": "Watch the pattern closely.",
            "pattern_win": "Excellent, you remembered the entire pattern correctly!",
            "match_find": "Find all the matching pairs!",
            "match_win": "Great job, you matched all the pairs!",
            "recall_images": "Memorize these images.",
        }
    },
    "bn": {
        "voice": "bn-IN-TanishaaNeural",
        "rate": "+6%",  # Fluent, smooth regional Bengali
        "clips": {
            "greeting": "নমস্কার, আমি আপনাকে সাহায্য করতে এখানে আছি, আপনি আজ কেমন বোধ করছেন?",
            "calm_anxiety": "কোন চিন্তা করবেন না, মাঝে মাঝে এমন অস্বস্তি হয়, একটি দীর্ঘ শ্বাস নিন, সব ঠিক হয়ে যাবে।",
            "open_focus": "আপনার জন্য ফোকাস ফাইন্ডার গেম শুরু করছি, মনোযোগ দিন!",
            "open_pattern": "প্যাটার্ন পাথ গেম শুরু করছি, টাইলসগুলি মনোযোগ দিয়ে মনে রাখুন!",
            "open_memory": "মেমরি ম্যাচ গেম শুরু করছি, আপনার জন্য শুভকামনা!",
            "pattern_watch": "প্যাটার্নটি মনোযোগ দিয়ে দেখুন।",
            "pattern_win": "অসাধারণ, আপনি পুরো প্যাটার্নটি সঠিকভাবে মনে রেখেছেন!",
            "match_find": "সমস্ত ম্যাচিং কার্ড খুঁজে বের করুন!",
            "match_win": "দারুণ, আপনি সমস্ত জোড়া সঠিকভাবে মিলিয়েছেন!",
            "recall_images": "ছবিগুলি মনোযোগ দিয়ে মনে রাখুন।",
        }
    },
    "as": {
        "voice": "bn-IN-TanishaaNeural",
        "rate": "+5%",  # Fluent, authentic Assamese cadence
        "clips": {
            "greeting": "নমস্কাৰ, মই আপোনাক সহায় কৰিবলৈ ইয়াত আছোঁ, আপুনি আজি কেনে অনুভৱ কৰিছে?",
            "calm_anxiety": "কোনো চিন্তা নকৰিব, কেতিয়াবা এনেকুৱা অস্থিৰ অনুভৱ হয়, এটা দীঘল আৰু শান্ত উশাহ লওক, সকলো ঠিকেই হ'ব।",
            "open_focus": "আপোনাৰ বাবে ফ'কাচ ফাইণ্ডাৰ গেম আৰম্ভ কৰিছোঁ, সম্পূৰ্ণ মনোযোগ দিয়ক!",
            "open_pattern": "পেটাৰ্ন পাথ গেম আৰম্ভ কৰিছোঁ, টাইলছবোৰ মনোযোগেৰে মনত ৰাখক!",
            "open_memory": "মেম'ৰি মেচ গেম আৰম্ভ কৰিছোঁ, আপোনাৰ বাবে শুভকামনা!",
            "pattern_watch": "পেটাৰ্নটো মনোযোগেৰে চাওক।",
            "pattern_win": "অসাধাৰণ, আপুনি গোটেই পেটাৰ্নটো সঠিকভাৱে মনত ৰাখিলে!",
            "match_find": "সকলো মিলা কাৰ্ড বিচাৰি উলিয়াওক!",
            "match_win": "অতি সুন্দৰ, আপুনি সকলো কাৰ্ড সঠিকভাৱে মিলাই দিলে!",
            "recall_images": "ছবিবোৰ মনোযোগেৰে মনত ৰাখক।",
        }
    },
    "mni": {
        "voice": "bn-IN-TanishaaNeural",
        "rate": "+5%",  # Meitei / Manipuri in Bengali-Assamese literary script
        "clips": {
            "greeting": "খুরুমজরি, ঐহাক্না নখোয়বু মতেং পাংনবা মফমসিদা লৈরি, অদোম ঙসি করম্না তৌরি?",
            "calm_anxiety": "ৱাখল ৱাবা তৌগনু, মতম মতমদা অসুম্না ফাওবা য়াঈ, নিংশিংনা শাংনা লুহৌবা লোউ, লোইনা ফগনি।",
            "open_focus": "নখোয়গীদমক ফোকস ফাইন্ডার শান্নবা হৌরে, নীংথিনা মিৎয়েং থম্মু!",
            "open_pattern": "প্যাটার্ন পাথ শান্নবা হৌরে, বোতামশিং নীংথিনা নিংশিংউ!",
            "open_memory": "মেমোরি ম্যাচ শান্নবা হৌরে, থোইদোক্না শান্নবীয়ু!",
            "pattern_watch": "প্যাটার্ন অসিবু নীংথিনা য়েংউ।",
            "pattern_win": "য়াম্না ফরে, অদোম্না প্যাটার্ন পুম্নমক চপ চানা নিংশিংলি!",
            "match_find": "মান্নবা কার্দ পুম্নমক থিদোকউ!",
            "match_win": "য়াম্না থাগৎচরি, অদোম্না কার্দ পুম্নমক চপ চানা চান্নহল্লে!",
            "recall_images": "মিৎয়েংশিং অসিবু নীংথিনা নিংশিংউ।",
        }
    },
    "miz": {
        "voice": "en-IN-NeerjaNeural",
        "rate": "+4%",  # Authentic Mizo ṭawng in Latin script
        "clips": {
            "greeting": "Chibai, NeuroVerse ah kan lo lawm a che, engtin nge vawiin i awm?",
            "calm_anxiety": "Lungngai suh, a chang chuan hetiang hi a thleng thin, thawk la vak la, engkim a tha vek mai ang.",
            "open_focus": "Focus Finder game kan tan e, rilru pe la han ti teh le!",
            "open_pattern": "Pattern Path game kan tan e, tile awmdan kha ngun takin vawng reng rawh!",
            "open_memory": "Memory Match game kan tan e, theih tawp chhuah ang che!",
            "pattern_watch": "A kalphung kha ngun takin en rawh.",
            "pattern_win": "A va ropui em, a kalphung zawng zawng i hre dik vek e!",
            "match_find": "A inmil zawng zawng zawng chhuak rawh le!",
            "match_win": "I ti tha lutuk, a inmil zawng zawng i zawng chhuak vek e!",
            "recall_images": "Heng lemte hi ngun takin vawng reng rawh.",
        }
    }
}

async def generate():
    base_dir = os.path.join(os.getcwd(), "assets", "audio", "voice")
    for lang, data in PHRASES.items():
        lang_dir = os.path.join(base_dir, lang)
        os.makedirs(lang_dir, exist_ok=True)
        voice = data["voice"]
        rate = data["rate"]
        print(f"\nGenerating {lang} audio clips using {voice}...")
        for key, text in data["clips"].items():
            output_path = os.path.join(lang_dir, f"{key}.mp3")
            communicate = edge_tts.Communicate(text, voice, rate=rate)
            await communicate.save(output_path)
            size = os.path.getsize(output_path)
            print(f"  [OK] {lang}/{key}.mp3 ({size} bytes)")
    print("\nAll audio clips generated successfully!")

if __name__ == "__main__":
    asyncio.run(generate())
