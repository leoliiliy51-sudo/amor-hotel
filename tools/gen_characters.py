#!/usr/bin/env python3
"""Generate Dialogic character files (.dch) from one table.

Every expression points at the shared AmourPortrait scene. When an expression
image does not exist yet, the character's base sprite is used, so timelines
can already reference every expression tag.

usage: python3 tools/gen_characters.py   (run from the project root)
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PORTRAIT_SCENE = "res://scenes/portraits/amour_portrait.tscn"
SCALE = 1.1   # portrait height relative to the 1080 px container (FIT_SCALE_HEIGHT)
OFFSET_Y = 100  # push the hips below the bottom edge so the face sits higher

# id, folder, display name (ko source), name colour, default, {expression: reaction}
CHARACTERS = [
    ("char_rabbit", "rabbit", "시계토끼", "d9a441", "sweet", {
        "sweet": "", "pout": "drop", "cold": "", "yandere": "flash",
        "surprised": "hop", "blush": "", "teasing": "lean", "worried": "drop"}),
    ("char_jester", "jester", "제스터", "c0283c", "grin", {
        "grin": "", "laugh": "hop", "blank": "", "mad_smile": "flash",
        "surprised": "hop", "sulk": "drop", "gentle": "", "annoyed": "shake"}),
    ("char_knight", "knight", "이름 없는 기사", "9aa6b8", "idle", {
        "idle": "", "guard": "lean", "blush_turn": "", "kneel": "drop",
        "alert": "hop", "tilt": "", "downcast": "drop", "resolve": ""}),
    ("char_arthur", "arthur", "팬텀", "a37be0", "grace", {
        "grace": "", "melancholy": "drop", "muse": "", "obsessed": "flash",
        "surprised": "hop", "cold_anger": "shake", "tender": "", "despair": "drop"}),
    ("char_manager", "manager", "사장님", "e0b43a", "lazy", {
        "lazy": "", "sigh": "drop", "harpy_wings": "flash", "grin": "lean",
        "serious": "", "worried": "drop", "surprised": "hop"}),
]


def gd_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def color(hexstr: str) -> str:
    r, g, b = (int(hexstr[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return f"Color({r:.4g}, {g:.4g}, {b:.4g}, 1)"


def image_for(folder: str, expr: str, suffix: str = "") -> str:
    """res:// path of an expression layer, falling back to the base sprite."""
    name = f"{folder}_{expr}{suffix}.webp"
    if (ROOT / "assets/characters" / folder / name).exists():
        return f"res://assets/characters/{folder}/{name}"
    return "" if suffix else f"res://assets/characters/{folder}/{folder}_base.webp"


LAYOUT_FILE = ROOT / "assets/characters/layout.json"
LAYOUT = json.loads(LAYOUT_FILE.read_text()) if LAYOUT_FILE.exists() else {}


def vec(p) -> str:
    return f"Vector2({p[0]}, {p[1]})"


def portrait_block(folder: str, expr: str, reaction: str, cid: str = "") -> str:
    packed = LAYOUT.get(cid, {}).get("expressions", {}).get(expr)
    raw = {}  # values written verbatim (non-string exports)
    if packed:
        # sprite-dicing layout from tools/asset_pipeline/expression_patches.py
        overrides = {"image": packed["image"]}
        if "patch" in packed:
            overrides["patch_image"] = packed["patch"]
            raw["patch_pos"] = vec(packed["patch_pos"])
        for layer in ("blink", "talk"):
            if layer in packed:
                overrides[layer + "_image"] = packed[layer]
                raw[layer + "_pos"] = vec(packed[layer + "_pos"])
    else:
        overrides = {"image": image_for(folder, expr)}
        blink = image_for(folder, expr, "_blink")
        talk = image_for(folder, expr, "_talk")
        if blink:
            overrides["blink_image"] = blink
        if talk:
            overrides["talk_image"] = talk
    if reaction:
        overrides["reaction"] = reaction
    items = [f'{gd_str(k)}: {gd_str(gd_str(v))}' for k, v in overrides.items()]
    items += [f'{gd_str(k)}: {gd_str(v)}' for k, v in raw.items()]
    ov = ",\n".join(items)
    return (f'{gd_str(expr)}: {{\n"export_overrides": {{\n{ov}\n}},\n'
            f'"mirror": false,\n"offset": Vector2(0, 0),\n"scale": 1,\n'
            f'"scene": {gd_str(PORTRAIT_SCENE)}\n}}')


def build(cid, folder, name, col, default, exprs) -> str:
    portraits = ",\n".join(portrait_block(folder, e, r, cid) for e, r in exprs.items())
    return f"""{{
"@path": "res://addons/dialogic/Resources/character.gd",
"@subpath": NodePath(""),
"_translation_id": {gd_str(folder)},
"color": {color(col)},
"custom_info": {{
"sound_mood_default": "",
"sound_moods": {{}},
"style": ""
}},
"default_portrait": {gd_str(default)},
"description": "",
"display_name": {gd_str(name)},
"mirror": false,
"nicknames": [""],
"offset": Vector2(0, {OFFSET_Y}),
"portraits": {{
{portraits}
}},
"scale": {SCALE}
}}"""


def main():
    out = ROOT / "dialogic/characters"
    out.mkdir(parents=True, exist_ok=True)
    for row in CHARACTERS:
        path = out / f"{row[0]}.dch"
        path.write_text(build(*row), encoding="utf-8")
        print("wrote", path.relative_to(ROOT))


if __name__ == "__main__":
    main()
