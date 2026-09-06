import sys
import io

def update_readme():
    filepath = 'd:/NeuroVerse/README.md'
    with io.open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    target = "- **Real-Time Cloud Sync** — Sync button with live status indicator (Green dot = synced, Orange = pending) and 2.3-second auto-closing confirmation modal.\n- **Smart Alerts Engine**"
    replacement = "- **Real-Time Cloud Sync** — Sync button with live status indicator (Green dot = synced, Orange = pending) and 2.3-second auto-closing confirmation modal.\n- **Direct Game & Health Reminders** — Instantly send high-priority push notifications and in-app alerts to one or multiple linked patients to prompt daily brain exercises, hydration, or medication routines.\n- **Smart Alerts Engine**"

    if target in content:
        new_content = content.replace(target, replacement)
        with io.open(filepath, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print("README updated successfully.")
    else:
        print("Target string not found in README.")

update_readme()
