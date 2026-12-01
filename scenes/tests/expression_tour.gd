extends Node
## Every expression of every character in turn (checks the packed sprite layout):
##   godot --path . --write-movie /tmp/fx/f.png --fixed-fps 20 res://scenes/tests/expression_tour.tscn
## Also usable headless as a crash test; quits when done.

const SCRIPT := """
[background arg="res://assets/bg/bg_lobby_reality.webp" fade="0.0"]
join char_rabbit (sweet) center
[wait time="0.6"]
update char_rabbit (sweet)
[wait time="0.6"]
update char_rabbit (pout)
[wait time="0.6"]
update char_rabbit (cold)
[wait time="0.6"]
update char_rabbit (yandere)
[wait time="0.6"]
update char_rabbit (surprised)
[wait time="0.6"]
update char_rabbit (blush)
[wait time="0.6"]
update char_rabbit (teasing)
[wait time="0.6"]
update char_rabbit (worried)
[wait time="0.6"]
leave char_rabbit
join char_jester (grin) center
[wait time="0.6"]
update char_jester (grin)
[wait time="0.6"]
update char_jester (laugh)
[wait time="0.6"]
update char_jester (blank)
[wait time="0.6"]
update char_jester (mad_smile)
[wait time="0.6"]
update char_jester (surprised)
[wait time="0.6"]
update char_jester (sulk)
[wait time="0.6"]
update char_jester (gentle)
[wait time="0.6"]
update char_jester (annoyed)
[wait time="0.6"]
leave char_jester
join char_arthur (grace) center
[wait time="0.6"]
update char_arthur (grace)
[wait time="0.6"]
update char_arthur (melancholy)
[wait time="0.6"]
update char_arthur (muse)
[wait time="0.6"]
update char_arthur (obsessed)
[wait time="0.6"]
update char_arthur (surprised)
[wait time="0.6"]
update char_arthur (cold_anger)
[wait time="0.6"]
update char_arthur (tender)
[wait time="0.6"]
update char_arthur (despair)
[wait time="0.6"]
leave char_arthur
join char_manager (lazy) center
[wait time="0.6"]
update char_manager (lazy)
[wait time="0.6"]
update char_manager (sigh)
[wait time="0.6"]
update char_manager (harpy_wings)
[wait time="0.6"]
update char_manager (grin)
[wait time="0.6"]
update char_manager (serious)
[wait time="0.6"]
update char_manager (worried)
[wait time="0.6"]
update char_manager (surprised)
[wait time="0.6"]
leave char_manager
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
		print("[test] expression_tour OK")
		get_tree().quit())
	Dialogic.start(tl)
