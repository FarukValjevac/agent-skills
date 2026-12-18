"""Check every skill and the marketplace.

Layout: everything lives in skills/. A folder there is either
- a single skill (it has a SKILL.md): its own plugin, named like the folder, listing ./skills/<skill>; or
- a bundle (no SKILL.md, a README.md and skill subfolders): one plugin, named like the folder, listing
  ./skills/<bundle>/<skill> for every skill in it.
Every skill has front matter whose name matches its folder, a description within the limit, at most 500 lines and
no links to missing files. Its evals/evals.json names the skill and lists only sample files that exist, and its
evals/trigger-evals.json has at least one prompt that should trigger the skill and one that should not.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
errors: list[str] = []
marketplace = json.loads((ROOT / ".claude-plugin/marketplace.json").read_text())
entries = {p["name"]: p for p in marketplace["plugins"]}


def check_skill(skill: Path) -> None:
    label = str(skill.relative_to(ROOT / "skills"))
    md = skill / "SKILL.md"
    text = md.read_text()
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not m:
        errors.append(f"{label}: no front matter")
        return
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
    check_evals(skill, label)


def check_evals(skill: Path, label: str) -> None:
    evals = skill / "evals/evals.json"
    if not evals.exists():
        errors.append(f"{label}: evals/evals.json missing")
    else:
        data = json.loads(evals.read_text())
        if data.get("skill_name") != skill.name:
            errors.append(f"{label}: evals.json skill_name is {data.get('skill_name')!r}, expected {skill.name!r}")
        for case in data.get("evals", []):
            for path in case.get("files", []):
                if not (skill / path).exists():
                    errors.append(f"{label}: eval {case.get('id')} lists missing file {path}")
    triggers = skill / "evals/trigger-evals.json"
    if not triggers.exists():
        errors.append(f"{label}: evals/trigger-evals.json missing")
        return
    kinds = {item.get("should_trigger") for item in json.loads(triggers.read_text())}
    if True not in kinds or False not in kinds:
        errors.append(f"{label}: trigger-evals.json needs prompts that should and should not trigger the skill")


skill_count = 0
folders = sorted(p for p in (ROOT / "skills").iterdir() if p.is_dir())
for folder in folders:
    if (folder / "SKILL.md").exists():
        skills = [folder]
    else:
        skills = sorted(p for p in folder.iterdir() if p.is_dir())
        if not (folder / "README.md").exists():
            errors.append(f"{folder.name}: a bundle needs a README.md (or this folder is a skill missing SKILL.md)")
        if not skills:
            errors.append(f"{folder.name}: neither a skill (SKILL.md) nor a bundle (skill subfolders)")
        for skill in skills:
            if not (skill / "SKILL.md").exists():
                errors.append(f"{folder.name}/{skill.name}: SKILL.md missing")
        skills = [s for s in skills if (s / "SKILL.md").exists()]

    for skill in skills:
        skill_count += 1
        check_skill(skill)

    entry = entries.get(folder.name)
    if entry is None:
        errors.append(f"{folder.name}: no plugin of that name in .claude-plugin/marketplace.json")
        continue
    if entry.get("source") != "./":
        errors.append(f"{folder.name}: marketplace source is {entry.get('source')!r}, expected './'")
    expected = {"./" + str(s.relative_to(ROOT)) for s in skills}
    listed = set(entry.get("skills", []))
    for path in sorted(expected - listed):
        errors.append(f"{folder.name}: marketplace entry does not list {path}")
    for path in sorted(listed - expected):
        errors.append(f"{folder.name}: marketplace lists {path}, which is not a skill in skills/{folder.name}/")

for name in sorted(set(entries) - {f.name for f in folders}):
    errors.append(f"marketplace lists plugin {name}, which has no folder skills/{name}/")

print("\n".join(errors) if errors else f"{len(folders)} plugins, {skill_count} skills OK")
sys.exit(1 if errors else 0)
