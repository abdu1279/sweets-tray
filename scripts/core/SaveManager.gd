class_name SaveManager
extends RefCounted

const DEFAULT_PATH := "user://sweets_tray_save.json"
const SAVE_VERSION := 1

var save_path: String = DEFAULT_PATH
var data: Dictionary = {}

func _init(p_path: String = DEFAULT_PATH) -> void:
	save_path = p_path
	data = create_default_data()

static func create_default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"coins": 50,
		"best_score": 0,
		"total_lines_cleared": 0,
		"total_games_played": 0,
		"tutorial_done": false,
		"settings": {
			"music": true,
			"sound": true,
			"vibration": true,
			"language": "ar",
			"reduced_motion": false,
			"colorblind": false,
		},
		"theme": "morning_majlis",
		"unlocked_themes": ["morning_majlis"],
		"majlis_equipped": {
			"carpets": "kilim_warm",
			"lanterns": "brass_simple",
			"cups": "clay_finjan",
			"cushions": "cream_linen",
		},
		"majlis_unlocked": {
			"carpets": ["kilim_warm"],
			"lanterns": ["brass_simple"],
			"cups": ["clay_finjan"],
			"cushions": ["cream_linen"],
		},
		"journey_highest_unlocked": 1,
		"journey_completed": {},
		"daily_stamps": {},
		"active_classic_round": {},
	}

func load_save() -> bool:
	if not FileAccess.file_exists(save_path):
		data = create_default_data()
		return false
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		data = create_default_data()
		return false
	var raw := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		data = create_default_data()
		return false
	data = _merge_defaults(create_default_data(), parsed)
	return true

func save_now() -> bool:
	var dir_path := save_path.get_base_dir()
	if not dir_path.is_empty() and dir_path != "user:/" and not dir_path.begins_with("user://"):
		DirAccess.make_dir_recursive_absolute(dir_path)
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	return true

func reset_progress() -> void:
	# Preserve language preference when resetting progress, reset everything else
	var lang := String(data.get("settings", {}).get("language", "ar"))
	data = create_default_data()
	data["settings"]["language"] = lang
	save_now()

func has_active_classic_round() -> bool:
	var r = data.get("active_classic_round", {})
	return typeof(r) == TYPE_DICTIONARY and not r.is_empty() and bool(r.get("active", false))

func clear_active_classic_round() -> void:
	data["active_classic_round"] = {}
	save_now()

func save_classic_round(round_dict: Dictionary) -> void:
	var copy := round_dict.duplicate(true)
	copy["active"] = true
	data["active_classic_round"] = copy
	save_now()

func unlock_and_equip_theme(theme_id: String) -> bool:
	var th := MajlisCatalog.get_theme(theme_id)
	var unlocked: Array = data["unlocked_themes"]
	if unlocked.has(theme_id):
		data["theme"] = theme_id
		save_now()
		return true
	var cost := int(th.get("cost", 0))
	if int(data["coins"]) < cost:
		return false
	data["coins"] = int(data["coins"]) - cost
	unlocked.append(theme_id)
	data["theme"] = theme_id
	save_now()
	return true

func unlock_and_equip_decor(category: String, item_id: String) -> bool:
	var item := MajlisCatalog.get_item(category, item_id)
	if item.is_empty():
		return false
	var unlocked: Array = data["majlis_unlocked"][category]
	if unlocked.has(item_id):
		data["majlis_equipped"][category] = item_id
		save_now()
		return true
	var cost := int(item.get("cost", 0))
	if int(data["coins"]) < cost:
		return false
	data["coins"] = int(data["coins"]) - cost
	unlocked.append(item_id)
	data["majlis_equipped"][category] = item_id
	save_now()
	return true

func record_journey_win(level_num: int, score: int, coin_reward: int) -> int:
	var key := str(level_num)
	var completed: Dictionary = data["journey_completed"]
	var first_time := not completed.has(key)
	var prev_score := int(completed.get(key, 0))
	completed[key] = maxi(prev_score, score)
	if level_num >= int(data["journey_highest_unlocked"]) and level_num < JourneyLevels.TOTAL_LEVELS:
		data["journey_highest_unlocked"] = level_num + 1
	var earned := coin_reward if first_time else int(coin_reward / 3)
	data["coins"] = int(data["coins"]) + earned
	save_now()
	return earned

func record_daily_win(date_key: String, score: int, coin_reward: int) -> int:
	var stamps: Dictionary = data["daily_stamps"]
	var first_time := not stamps.has(date_key)
	stamps[date_key] = maxi(int(stamps.get(date_key, 0)), score)
	var earned := coin_reward if first_time else 15
	data["coins"] = int(data["coins"]) + earned
	save_now()
	return earned

static func _merge_defaults(defaults: Dictionary, loaded: Dictionary) -> Dictionary:
	var out := defaults.duplicate(true)
	for k in loaded.keys():
		if out.has(k) and typeof(out[k]) == TYPE_DICTIONARY and typeof(loaded[k]) == TYPE_DICTIONARY:
			if k in ["journey_completed", "daily_stamps", "active_classic_round"]:
				out[k] = loaded[k].duplicate(true)
			else:
				out[k] = _merge_defaults(out[k], loaded[k])
		else:
			out[k] = loaded[k]
	return out
