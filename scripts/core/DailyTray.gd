class_name DailyTray
extends RefCounted

static func get_today_key() -> String:
	var dt := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(dt["year"]), int(dt["month"]), int(dt["day"])]

static func date_key_to_seed(date_key: String) -> int:
	var parts := date_key.split("-")
	if parts.size() != 3:
		return 20260101
	var y := int(parts[0])
	var m := int(parts[1])
	var d := int(parts[2])
	return y * 10000 + m * 100 + d

static func build_daily_challenge(date_key: String) -> Dictionary:
	var seed_val := date_key_to_seed(date_key)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val * 31337 + 42

	var sweet_type: int = SweetTypes.ALL_TYPES[rng.randi_range(0, SweetTypes.ALL_TYPES.size() - 1)]
	var alt_sweet: int = SweetTypes.ALL_TYPES[(sweet_type + 1) % SweetTypes.ALL_TYPES.size()]
	var guest_idx := rng.randi_range(0, GuestSystem.GUESTS.size() - 1)
	var themes := ["morning_majlis", "desert_sunset", "ramadan_night", "eid_feast"]
	var theme_id: String = themes[seed_val % themes.size()]

	# Deterministic symmetric prefill (10 to 16 cells, guaranteed no full rows/cols)
	var prefill: Array = []
	var used: Dictionary = {}
	var pairs := rng.randi_range(5, 8)
	var tries := 0
	while pairs > 0 and tries < 60:
		tries += 1
		var x := rng.randi_range(0, 3)
		var y := rng.randi_range(0, 7)
		var p1 := Vector2i(x, y)
		var p2 := Vector2i(7 - x, y)
		if used.has(p1) or used.has(p2):
			continue
		# Keep rows <= 5 and cols <= 5
		var row_c := 0
		var c1 := 0
		var c2 := 0
		for k in used.keys():
			if k.y == y:
				row_c += 1
			if k.x == p1.x:
				c1 += 1
			if k.x == p2.x:
				c2 += 1
		if row_c >= 4 or c1 >= 5 or c2 >= 5:
			continue
		used[p1] = true
		used[p2] = true
		var st := sweet_type if pairs % 2 == 0 else alt_sweet
		prefill.append({"x": p1.x, "y": p1.y, "sweet": st, "golden": false})
		prefill.append({"x": p2.x, "y": p2.y, "sweet": st, "golden": false})
		pairs -= 1

	# Place one deterministic Golden Date on the daily tray for extra excitement
	if not prefill.is_empty():
		prefill[0]["golden"] = true

	var goal_kind := rng.randi_range(0, 2)
	var goal_type := "score"
	var goal_target := 1400
	var goal_sweet := SweetTypes.Type.NONE
	if goal_kind == 0:
		goal_type = "sweet_lines"
		goal_sweet = sweet_type
		goal_target = 2
	elif goal_kind == 1:
		goal_type = "any_lines"
		goal_target = 6
	else:
		goal_type = "score"
		goal_target = 1500

	return {
		"date_key": date_key,
		"seed": seed_val * 97 + 13,
		"theme_id": theme_id,
		"guest_index": guest_idx,
		"goal_type": goal_type,
		"goal_sweet": goal_sweet,
		"goal_target": goal_target,
		"prefill": prefill,
		"coin_reward": 60,
	}

static func days_in_month(year: int, month: int) -> int:
	if month in [1, 3, 5, 7, 8, 10, 12]:
		return 31
	if month in [4, 6, 9, 11]:
		return 30
	var is_leap := (year % 4 == 0 and year % 100 != 0) or (year % 400 == 0)
	return 29 if is_leap else 28

static func first_weekday_of_month(year: int, month: int) -> int:
	# Zeller / Sakamoto algorithm -> 0 = Sunday .. 6 = Saturday
	var t := [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
	var y := year
	if month < 3:
		y -= 1
	return (y + int(y / 4) - int(y / 100) + int(y / 400) + t[month - 1] + 1) % 7
