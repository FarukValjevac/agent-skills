"""Check every skill: SKILL.md front matter, name matches the folder, linked files exist, marketplace lists it."""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
errors: list[str] = []
marketplace = json.loads((ROOT / ".claude-plugin/marketplace.json").read_text())
listed = {s for p in marketplace["plugins"] for s in p.get("skills", [])}

skills = sorted(p for p in (ROOT / "skills").iterdir() if p.is_dir())
for skill in skills:
    md = skill / "SKILL.md"
    if not md.exists():
        errors.append(f"{skill.name}: SKILL.md missing")
        continue
    text = md.read_text()
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not m:
        errors.append(f"{skill.name}: no front matter")
        continue
    fields = dict(re.findall(r"^(\w+):\s*(.+)$", m.group(1), re.M))
    if fields.get("name") != skill.name:
        errors.append(f"{skill.name}: front matter name is {fields.get('name')!r}, expected the folder name")
    if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", skill.name) or len(skill.name) > 64:
        errors.append(f"{skill.name}: name must be lowercase words joined by hyphens, at most 64 characters")
    desc = fields.get("description", "")
    if not desc or len(desc) > 1024:
        errors.append(f"{skill.name}: description must be 1 to 1024 characters (is {len(desc)})")
    if len(text.splitlines()) > 500:
        errors.append(f"{skill.name}: SKILL.md over 500 lines")
    for target in re.findall(r"\]\(([^)#\s]+)\)", text):
        if not target.startswith(("http://", "https://")) and not (skill / target).exists():
            errors.append(f"{skill.name}: SKILL.md links to missing file {target}")
    if f"./skills/{skill.name}" not in listed:
        errors.append(f"{skill.name}: not listed in .claude-plugin/marketplace.json")

for path in listed:
    if not (ROOT / path / "SKILL.md").exists():
        errors.append(f"marketplace lists {path}, which has no SKILL.md")

print("\n".join(errors) if errors else f"{len(skills)} skills OK")
sys.exit(1 if errors else 0)
