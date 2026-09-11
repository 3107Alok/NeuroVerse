import re

content = open('lib/core/localization/app_translations.dart', encoding='utf-8').read()
keys = [
    'edit_elder_details', 'sec_basic_elder_details', 'sec_location_household',
    'sec_guardian_contact', 'sec_abha_observations', 'field_elder_name',
    'field_age', 'field_age_req', 'field_gender', 'gender_male', 'gender_female',
    'gender_other', 'field_house_ward', 'field_guardian_name',
    'field_guardian_relation_hint', 'field_phone', 'field_abha_optional',
    'field_asha_observations', 'field_asha_obs_hint', 'btn_save_changes',
    'btn_cancel', 'elder_updated_success', 'field_village_cluster', 'close',
    'field_enter_name_val', 'field_enter_age_val', 'field_valid_age_val'
]

out = []
for k in keys:
    line = f"{k}:"
    for lang in ['en', 'miz']:
        pattern = r"'" + lang + r"':\s*\{(.*?)\n    \},"
        m = re.search(pattern, content, re.DOTALL)
        if m:
            val = re.findall(rf"'{k}':\s*'(.*?)'", m.group(1))
            val_str = val[0] if val else "MISSING"
            line += f" [{lang}] {val_str} |"
    out.append(line)

open('scratch_out.txt', 'w', encoding='utf-8').write('\n'.join(out))
print("Done writing scratch_out.txt")
