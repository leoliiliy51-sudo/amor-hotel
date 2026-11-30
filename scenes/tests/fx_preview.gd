extends Node
## Preview of the peak-moment effects (close-up, rewind) for renders:
##   godot --path . --write-movie /tmp/fx/f.png --fixed-fps 20 res://scenes/tests/fx_preview.tscn
## Also usable headless as a crash test; quits when done.

const SCRIPT := """
[background arg="res://assets/bg/bg_royal_suite.webp" fade="0.0"]
do GameState.enter_wonderland()
join char_rabbit (sweet) center [animation="fade in" length="0.3"]
char_rabbit (sweet): 또 와 주셨네요, 스위티.
do ScreenFX.closeup("char_rabbit", 1.35)
char_rabbit (yandere): 그러니까… 저한테 주세요. 네?
do ScreenFX.closeup_end("char_rabbit")
do GameState.advance_time(-50)
do ScreenFX.rewind(50)
char_rabbit (blush): 들려요? 아무 소리도 안 나요.
"""


func _ready() -> void:
	for pair in [["dch", "res://dialogic/characters"], ["dtl", "res://dialogic/timelines"]]:
		var found := {}
		for file in DirAccess.get_files_at(pair[1]):
			var f := file.trim_suffix(".remap")
			if f.get_extension() == pair[0]:
				found[f.get_basename()] = pair[1].path_join(f)
		DialogicResourceUtil.set_directory(pair[0], found)
	Locale.set_locale("ko")
	GameState.reset_night()
	GameState.advance_time(90)
	Dialogic.Inputs.auto_advance.enabled_forced = true
	Dialogic.Inputs.auto_advance.fixed_delay = 1.0
	Dialogic.Inputs.auto_advance.per_character_delay = 0.03
	var tl := DialogicTimeline.new()
	tl.from_text(SCRIPT)
	Dialogic.timeline_ended.connect(func() -> void:
		print("[test] fx_preview OK")
		get_tree().quit())
	Dialogic.start(tl)
