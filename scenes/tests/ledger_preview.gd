extends Node
## Preview driver for the 숙박부 / 청소 일지 menus (renders PNG stills).
##   xvfb-run -a godot --path . res://scenes/tests/ledger_preview.tscn -- --locale=ko --out=/tmp/b-ledger/ko --shots=save,load,backlog
## Plays the first night quickly, makes a few real saves (with thumbnails) along
## the way, then opens each menu and screenshots the interesting moments.

var _out := "/tmp/b-ledger"
var _shots := PackedStringArray(["save", "load", "backlog"])
var _rabbit_lines := 0
var _manager_lines := 0
var _started := false


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	_register_dialogic_resources()
	Locale.set_locale(args.get("locale", "ko"))
	_out = args.get("out", _out)
	if args.has("shots"):
		_shots = str(args.shots).split(",")
	DirAccess.make_dir_recursive_absolute(_out)
	for slot in SaveService.all_slots():
		SaveService.delete_slot(slot)
	Dialogic.Inputs.auto_advance.enabled_forced = true
	Dialogic.Inputs.auto_advance.fixed_delay = 0.3
	Dialogic.Inputs.auto_advance.per_character_delay = 0.0
	Dialogic.Settings.set(&"text_speed", 0.0)
	Dialogic.Choices.question_shown.connect(_on_question)
	Dialogic.Text.text_started.connect(_on_text_finished)
	Engine.time_scale = 3.0
	Dialogic.start("day1")


func _on_question(info: Dictionary) -> void:
	var choices: Array = info.get("choices", [])
	await get_tree().create_timer(0.8).timeout
	Dialogic.Choices._on_choice_selected(choices[mini(1, choices.size() - 1)])


func _on_text_finished(info: Dictionary) -> void:
	var ch = info.get("character")
	var id: String = ch.get_identifier() if ch is DialogicCharacter else ""
	# let the line render once so the thumbnail shows it
	await _drawn()
	await _drawn()
	if id == "char_manager":
		_manager_lines += 1
		if _manager_lines == 1:
			SaveService.save_slot("slot_01")
		elif _manager_lines == 3:
			SaveService.save_slot("slot_02")
	elif id == "char_rabbit":
		_rabbit_lines += 1
		if _rabbit_lines == 1:
			SaveService.save_slot("slot_05")
			SaveService.autosave()
		elif _rabbit_lines == 2 and not _started:
			_started = true
			Dialogic.Inputs.auto_advance.enabled_forced = false
			Engine.time_scale = 1.0
			_run_shots()


func _run_shots() -> void:
	await _wait(1.0)
	for shot in _shots:
		match shot:
			"save":
				var m: Control = Menus.open(&"save")
				await _wait(2.2)
				await _snap("save_open")
				m._set_focus(4)
				await _wait(0.6)
				m._on_card_activated(3)     # vacant room -> stamp
				await _wait(0.32)
				await _snap("save_stamp")
				await _wait(1.3)
				await _snap("save_after")
				Menus.close_top()
				await _wait(1.2)
			"load":
				var m: Control = Menus.open(&"load")
				await _wait(2.2)
				await _snap("load_open")
				m._turn_to(4)
				await _wait(0.22)
				await _snap("load_flip")
				await _wait(1.6)
				await _snap("load_auto")
				m._turn_to(0)
				await _wait(1.6)
				m._on_card_activated(1)
				await _wait(0.6)
				await _snap("load_confirm")
				if m._slip:
					m._slip.finish(false)
				await _wait(0.5)
				Menus.close_top()
				await _wait(1.2)
			"backlog":
				# pad the history so the notebook has to scroll
				var h: Array = Dialogic.History.simple_history_content
				var seed := h.duplicate(true)
				for k in 3:
					for e in seed:
						h.insert(0, e.duplicate(true))
				var m: Control = Menus.open(&"backlog")
				await _wait(1.8)
				await _snap("backlog")
				for i in 3:
					m._wheel(-1.0)
				await _wait(1.4)
				await _snap("backlog_scrolled")
				Menus.close_top()
				await _wait(0.8)
	print("[preview] done -> ", _out)
	get_tree().quit()


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _drawn() -> void:
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw


func _snap(name: String) -> void:
	await _drawn()
	var img := get_viewport().get_texture().get_image()
	if img:
		img.save_png(_out.path_join(name + ".png"))
		print("[preview] ", name)


func _register_dialogic_resources() -> void:
	for pair in [["dch", "res://dialogic/characters"], ["dtl", "res://dialogic/timelines"]]:
		var found := {}
		for file in DirAccess.get_files_at(pair[1]):
			var f := file.trim_suffix(".remap")
			if f.get_extension() == pair[0]:
				found[f.get_basename()] = pair[1].path_join(f)
		DialogicResourceUtil.set_directory(pair[0], found)
