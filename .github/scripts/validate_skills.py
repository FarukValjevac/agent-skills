"""Check every plugin and skill.

Layout: plugins/<plugin>/skills/<skill>/SKILL.md. Every plugin folder is one marketplace entry whose source is
./plugins/<plugin> and whose skills list exactly the skill folders inside it. Every skill has front matter whose
name matches its folder, a description within the limit, at most 500 lines and no links to missing files.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
errors: list[str] = []
marketplace = json.loads((ROOT / ".claude-plugin/marketplace.json").read_text())
entries = {p["name"]: p for p in marketplace["plugins"]}

if (ROOT / "skills").exists():
    errors.append("skills/ at the root: skills live in plugins/<plugin>/skills/<skill>/")

plugins = sorted(p for p in (ROOT / "plugins").iterdir() if p.is_dir())
skill_count = 0
for plugin in plugins:
    entry = entries.get(plugin.name)
    if entry is None:
        errors.append(f"plugins/{plugin.name}: not listed in .claude-plugin/marketplace.json")
        continue
    if entry.get("source") != f"./plugins/{plugin.name}":
        errors.append(f"{plugin.name}: marketplace source is {entry.get('source')!r}, expected './plugins/{plugin.name}'")

    skills = sorted(p for p in (plugin / "skills").iterdir() if p.is_dir()) if (plugin / "skills").is_dir() else []
    if not skills:
        errors.append(f"plugins/{plugin.name}: no skills in plugins/{plugin.name}/skills/")
    listed = set(entry.get("skills", []))
    found = {f"./skills/{s.name}" for s in skills}
    for path in sorted(found - listed):
        errors.append(f"{plugin.name}: {path} exists but the marketplace entry does not list it")
    for path in sorted(listed - found):
        errors.append(f"{plugin.name}: marketplace lists {path}, which has no folder")

    for skill in skills:
        skill_count += 1
        label = f"{plugin.name}/{skill.name}"
        md = skill / "SKILL.md"
        if not md.exists():
            errors.append(f"{label}: SKILL.md missing")
            continue
        text = md.read_text()
        m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
        if not m:
            errors.append(f"{label}: no front matter")
            continue
        fields = dict(re.findall(r"^(\w+):\s*(.+)$", m.group(1), re.M))
        if fields.get("name") != skill.name:
            errors.append(f"{label}: front matter name is {fields.get('name')!r}, expected the folder name")
        if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", skill.name) or len(skill.name) > 64:
            errors.append(f"{label}: name must be lowercase words joined by hyphens, at most 64 characters")
        desc = fields.get("description", "")
        if not desc or len(desc) > 1024:
            errors.append(f"{label}: description must be 1 to 1024 characters (is {len(desc)})")
        if len(text.splitlines()) > 500:
            errors.append(f"{label}: SKILL.md over 500 lines")
        for target in re.findall(r"\]\(([^)#\s]+)\)", text):
            if not target.startswith(("http://", "https://")) and not (skill / target).exists():
                errors.append(f"{label}: SKILL.md links to missing file {target}")

for name in sorted(set(entries) - {p.name for p in plugins}):
    errors.append(f"marketplace lists plugin {name}, which has no folder plugins/{name}/")

print("\n".join(errors) if errors else f"{len(plugins)} plugins, {skill_count} skills OK")
sys.exit(1 if errors else 0)
