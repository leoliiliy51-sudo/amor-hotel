#!/usr/bin/env python3
"""story/*.src -> dialogic/timelines/*.dtl + rows in localization/dialogue.csv.
A line with `#id:X` must be followed by `@en ...` and `@ja ...` lines."""
import csv, re, sys
from pathlib import Path
REPO = Path(sys.argv[1]); SRC = Path(__file__).parent
ID_RE = re.compile(r"#id:\s*(\S+)\s*$")
SPEAKER_RE = re.compile(r"^(?P<who>char_\w+)\s*(\([^)]*\))?\s*:\s*(?P<text>.*)$")
CHOICE_RE = re.compile(r"^-\s*(?P<text>(?:\\\||[^|])*?)\s*(\|.*)?$")
rows = {}
errors = []
for src in sorted(SRC.glob("day*.src")):
    out = []
    lines = src.read_text(encoding="utf-8").splitlines()
    i = 0
    while i < len(lines):
        raw = lines[i]; st = raw.strip()
        if i == 0 and st.startswith("#"):
            out.append(raw.replace("Source of truth for Korean; ", "")); i += 1; continue
        if st.startswith("@en") or st.startswith("@ja"):
            errors.append(f"{src.name}:{i+1} stray {st[:3]}"); i += 1; continue
        m = ID_RE.search(st)
        if m and not st.startswith("#"):
            tid = m.group(1)
            body = st[:m.start()].rstrip()
            if body.startswith("-"):
                kind = "Choice"; text = CHOICE_RE.match(body).group("text").strip()
            else:
                sm = SPEAKER_RE.match(body)
                kind = "Text"; text = sm.group("text").strip() if sm else body
            try:
                en = lines[i+1].strip(); ja = lines[i+2].strip()
                assert en.startswith("@en ") and ja.startswith("@ja ")
            except Exception:
                errors.append(f"{src.name}:{i+1} {tid} missing @en/@ja"); i += 1; continue
            key = f"{kind}/{tid}/text"
            if key in rows: errors.append(f"duplicate {tid}")
            rows[key] = (text, en[4:].strip(), ja[4:].strip())
            for lang, t in (("en", en[4:]), ("ja", ja[4:])):
                if text.count("{mc_name}") != t.count("{mc_name}"): errors.append(f"{tid} {lang} mc_name mismatch")
                if ("[i]" in text) != ("[i]" in t): errors.append(f"{tid} {lang} italics mismatch")
            out.append(raw); i += 3; continue
        out.append(raw); i += 1
    (REPO / "dialogic/timelines" / (src.stem + ".dtl")).write_text("\n".join(out) + "\n", encoding="utf-8")
if errors:
    print("\n".join(errors)); sys.exit(1)
csv_path = REPO / "localization/dialogue.csv"
old = list(csv.reader(csv_path.open(encoding="utf-8")))
header = old[0]
chars = {r[0]: r for r in old[1:] if r[0].startswith("Character/")}
chars["Character/jester/name"] = ["Character/jester/name", "제스터", "Jester", "ジェスター"]
chars["Character/arthur/name"] = ["Character/arthur/name", "팬텀", "Phantom", "ファントム"]
chars["Character/manager/name"] = ["Character/manager/name", "사장님", "Boss", "支配人"]
chars["Character/owner/name"] = ["Character/owner/name", "오너", "The Owner", "オーナー"]
chars["Character/ally/name"] = ["Character/ally/name", "앨리", "Ally", "アリー"]
with csv_path.open("w", encoding="utf-8", newline="") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(header)
    for k in ["Character/rabbit/name","Character/jester/name","Character/arthur/name","Character/manager/name","Character/owner/name","Character/ally/name"]:
        w.writerow(chars[k])
    for k, (ko, en, ja) in rows.items():
        w.writerow([k, ko, en, ja])
print(f"{len(rows)} lines")
