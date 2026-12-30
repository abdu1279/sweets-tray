extends Node

signal coins_changed(new_coins: int)
signal settings_changed()
signal majlis_changed()
signal best_score_changed(new_best: int)

var save: SaveManager

# Launch parameters for GameScreen
var pending_mode: String = "classic" # "classic", "continue", "journey", "daily", "tutorial"
var pending_journey_level: int = 1
var pending_daily_date: String = ""

func _ready() -> void:
	save = SaveManager.new()
	save.load_save()
	_sync_subsystems()

func _sync_subsystems() -> void:
	var s: Dictionary = save.data["settings"]
	L10n.set_language(String(s.get("language", "ar")))
	ThemePalette.set_theme(String(save.data.get("theme", "morning_majlis")))
	AudioManager.apply_settings(
		bool(s.get("music", true)),
		bool(s.get("sound", true)),
		bool(s.get("vibration", true))
	)

func get_coins() -> int:
	return int(save.data.get("coins", 0))

func add_coins(amount: int) -> void:
	if amount == 0:
		return
	save.data["coins"] = maxi(0, get_coins() + amount)
	save.save_now()
	emit_signal("coins_changed", get_coins())

func get_best_score() -> int:
	return int(save.data.get("best_score", 0))

func update_best_score(score: int) -> bool:
	if score > get_best_score():
		save.data["best_score"] = score
		save.save_now()
		emit_signal("best_score_changed", score)
		return true
	return false

func record_lines_cleared(count: int) -> void:
	save.data["total_lines_cleared"] = int(save.data.get("total_lines_cleared", 0)) + count

func get_setting(key: String, default_val = false):
	return save.data["settings"].get(key, default_val)

func set_setting(key: String, val) -> void:
	save.data["settings"][key] = val
	save.save_now()
	var s: Dictionary = save.data["settings"]
	if key == "language":
		L10n.set_language(String(s.get("language", "ar")))
	elif key in ["music", "sound", "vibration"]:
		AudioManager.apply_settings(
			bool(s.get("music", true)),
			bool(s.get("sound", true)),
			bool(s.get("vibration", true))
		)
	emit_signal("settings_changed")

func is_reduced_motion() -> bool:
	return bool(get_setting("reduced_motion", false))

func is_colorblind() -> bool:
	return bool(get_setting("colorblind", false))

func is_tutorial_done() -> bool:
	return bool(save.data.get("tutorial_done", false))

func mark_tutorial_done() -> void:
	save.data["tutorial_done"] = true
	save.save_now()

func get_equipped_decor(category: String) -> String:
	return String(save.data["majlis_equipped"].get(category, ""))

func is_decor_unlocked(category: String, item_id: String) -> bool:
	var arr: Array = save.data["majlis_unlocked"].get(category, [])
	return arr.has(item_id)

func is_theme_unlocked(theme_id: String) -> bool:
	var arr: Array = save.data.get("unlocked_themes", [])
	return arr.has(theme_id)

func unlock_or_equip_decor(category: String, item_id: String) -> bool:
	var ok := save.unlock_and_equip_decor(category, item_id)
	if ok:
		emit_signal("coins_changed", get_coins())
		emit_signal("majlis_changed")
	return ok

func unlock_or_equip_theme(theme_id: String) -> bool:
	var ok := save.unlock_and_equip_theme(theme_id)
	if ok:
		ThemePalette.set_theme(theme_id)
		emit_signal("coins_changed", get_coins())
		emit_signal("majlis_changed")
	return ok

func reset_all_progress() -> void:
	save.reset_progress()
	_sync_subsystems()
	emit_signal("coins_changed", get_coins())
	emit_signal("best_score_changed", get_best_score())
	emit_signal("majlis_changed")
	emit_signal("settings_changed")
