class_name JourneyLevels
extends RefCounted

const TOTAL_LEVELS := 60

const CHAPTERS: Array[Dictionary] = [
	{
		"index": 0,
		"theme_id": "morning_majlis",
		"name_en": "Morning Hospitality",
		"name_ar": "ضيافة الصباح",
		"range": [1, 15],
	},
	{
		"index": 1,
		"theme_id": "desert_sunset",
		"name_en": "Desert Caravan",
		"name_ar": "قافلة الغروب",
		"range": [16, 30],
	},
	{
		"index": 2,
		"theme_id": "ramadan_night",
		"name_en": "Ramadan Evenings",
		"name_ar": "ليالي رمضان",
		"range": [31, 45],
	},
	{
		"index": 3,
		"theme_id": "eid_feast",
		"name_en": "Grand Eid Feast",
		"name_ar": "وليمة العيد",
		"range": [46, 60],
	},
]

static func get_chapter_for_level(level_num: int) -> Dictionary:
	var idx := clampi(int((level_num - 1) / 15), 0, CHAPTERS.size() - 1)
	return CHAPTERS[idx]

static func get_level(level_num: int) -> Dictionary:
	var lvl := clampi(level_num, 1, TOTAL_LEVELS)
	var chapter_idx := int((lvl - 1) / 15)
	var local_idx := (lvl - 1) % 15 # 0..14
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026000 + lvl * 7919

	var sweet_cycle := SweetTypes.ALL_TYPES
	var primary_sweet: int = sweet_cycle[(lvl - 1) % sweet_cycle.size()]
	var guest_idx := (lvl - 1) % GuestSystem.GUESTS.size()

	# Determine goal type & target for rich variety across all 60 levels
	var goal_type := "sweet_lines"
	var goal_target := 2
	var goal_sweet := primary_sweet

	var pattern_mod := local_idx % 5
	if lvl == 1:
		goal_type = "any_lines"
		goal_target = 2
		goal_sweet = SweetTypes.Type.NONE
	elif lvl == 2:
		goal_type = "sweet_lines"
		goal_target = 1
		goal_sweet = SweetTypes.Type.KUNAFA
	elif pattern_mod == 0:
		goal_type = "any_lines"
		goal_target = 3 + chapter_idx * 2 + int(local_idx / 5)
		goal_sweet = SweetTypes.Type.NONE
	elif pattern_mod == 1 or pattern_mod == 3:
		goal_type = "sweet_lines"
		goal_target = 1 + int((lvl + 4) / 18)
		goal_sweet = primary_sweet
	elif pattern_mod == 2:
		goal_type = "score"
		goal_target = 650 + lvl * 45
		goal_sweet = SweetTypes.Type.NONE
	else:
		# Milestone every 5th level: single-type line or higher sweet order
		if local_idx == 14:
			goal_type = "score"
			goal_target = 1200 + chapter_idx * 650
			goal_sweet = SweetTypes.Type.NONE
		else:
			goal_type = "single_type"
			goal_target = 1 + int(chapter_idx / 2)
			goal_sweet = SweetTypes.Type.NONE

	var prefill := _generate_pattern_cells(lvl, chapter_idx, local_idx, primary_sweet, rng)
	var coin_reward := 25 + chapter_idx * 10 + (15 if local_idx == 14 else 0)
	var base_difficulty_score := (lvl - 1) * 55

	return {
		"level": lvl,
		"chapter": chapter_idx,
		"theme_id": CHAPTERS[chapter_idx]["theme_id"],
		"guest_index": guest_idx,
		"goal_type": goal_type,
		"goal_sweet": goal_sweet,
		"goal_target": goal_target,
		"prefill": prefill,
		"coin_reward": coin_reward,
		"difficulty_score": base_difficulty_score,
		"seed": 99000 + lvl * 131,
	}

static func get_goal_text(level_data: Dictionary, progress: int, lang: String) -> String:
	var gtype := String(level_data.get("goal_type", "any_lines"))
	var target := int(level_data.get("goal_target", 2))
	var gsweet := int(level_data.get("goal_sweet", SweetTypes.Type.NONE))
	var cur := mini(progress, target)
	match gtype:
		"sweet_lines":
			var sname := SweetTypes.get_localized_name(gsweet, lang)
			if lang == "ar":
				return "%s: %d/%d أسطر (5+)" % [sname, cur, target]
			return "%s lines (5+): %d/%d" % [sname, cur, target]
		"any_lines":
			if lang == "ar":
				return "أكمل %d/%d أسطر" % [cur, target]
			return "Clear %d/%d lines" % [cur, target]
		"score":
			if lang == "ar":
				return "النقاط: %d / %d" % [cur, target]
			return "Score: %d / %d" % [cur, target]
		"single_type":
			if lang == "ar":
				return "أسطر موحّدة: %d/%d" % [cur, target]
			return "Pure lines: %d/%d" % [cur, target]
	return ""

static func _generate_pattern_cells(lvl: int, chapter_idx: int, local_idx: int, primary_sweet: int, rng: RandomNumberGenerator) -> Array:
	var cells: Array = []
	var alt_sweet: int = SweetTypes.ALL_TYPES[(primary_sweet) % SweetTypes.ALL_TYPES.size()]
	var third_sweet: int = SweetTypes.ALL_TYPES[(primary_sweet + 2) % SweetTypes.ALL_TYPES.size()]
	var style := (lvl - 1) % 8

	# Level 1 starts super welcoming with an almost-complete row!
	if lvl == 1:
		for x in [0, 1, 2, 4, 5, 6]:
			cells.append({"x": x, "y": 4, "sweet": SweetTypes.Type.BAKLAVA, "golden": false})
		return cells

	match style:
		0:
			# Four corner gems
			for p in [[0, 0], [1, 0], [0, 1], [7, 0], [6, 0], [7, 1], [0, 7], [1, 7], [0, 6], [7, 7], [6, 7], [7, 6]]:
				if chapter_idx == 0 and (p[0] == 1 or p[0] == 6):
					continue
				cells.append({"x": p[0], "y": p[1], "sweet": primary_sweet if (p[0] + p[1]) % 2 == 0 else alt_sweet, "golden": false})
		1:
			# Center arabesque diamond
			var coords := [[3, 2], [4, 2], [2, 3], [5, 3], [2, 4], [5, 4], [3, 5], [4, 5]]
			for i in range(coords.size()):
				var p = coords[i]
				cells.append({"x": p[0], "y": p[1], "sweet": primary_sweet if i % 2 == 0 else alt_sweet, "golden": i == 0 and chapter_idx >= 1})
		2:
			# Twin pillars
			for y in range(1, 7):
				if y == 3 or y == 4:
					continue
				cells.append({"x": 2, "y": y, "sweet": primary_sweet, "golden": false})
				cells.append({"x": 5, "y": y, "sweet": alt_sweet, "golden": false})
		3:
			# Crescent arch
			var arch := [[2, 1], [3, 1], [4, 1], [5, 1], [1, 2], [6, 2], [1, 5], [6, 5], [2, 6], [5, 6]]
			for i in range(arch.size()):
				var p = arch[i]
				cells.append({"x": p[0], "y": p[1], "sweet": primary_sweet if i < 6 else alt_sweet, "golden": i == 2 and chapter_idx >= 2})
		4:
			# Checkerboard oasis in center
			for y in range(2, 6):
				for x in range(2, 6):
					if (x + y) % 2 == 0:
						cells.append({"x": x, "y": y, "sweet": primary_sweet if y < 4 else alt_sweet, "golden": false})
		5:
			# Horizontal ribbons with gaps ready to clear
			for x in [0, 1, 2, 5, 6, 7]:
				cells.append({"x": x, "y": 2, "sweet": primary_sweet, "golden": false})
				cells.append({"x": x, "y": 5, "sweet": alt_sweet, "golden": false})
		6:
			# Diagonal sash
			for i in range(8):
				if i == 3 or i == 4:
					continue
				cells.append({"x": i, "y": i, "sweet": primary_sweet, "golden": i == 1 and chapter_idx >= 1})
				if chapter_idx >= 2 and i != 0 and i != 7:
					cells.append({"x": 7 - i, "y": i, "sweet": third_sweet, "golden": false})
		7:
			# Grand lantern frame
			for x in [1, 2, 5, 6]:
				cells.append({"x": x, "y": 1, "sweet": primary_sweet, "golden": false})
				cells.append({"x": x, "y": 6, "sweet": alt_sweet, "golden": false})
			for y in [3, 4]:
				cells.append({"x": 1, "y": y, "sweet": third_sweet, "golden": false})
				cells.append({"x": 6, "y": y, "sweet": third_sweet, "golden": false})

	# Add a couple extra scattered sweets in later chapters (safely never completing a full row/col)
	var extra_count := mini(6, chapter_idx * 2 + int(local_idx / 5))
	var occupied: Dictionary = {}
	for c in cells:
		occupied[Vector2i(c["x"], c["y"])] = true

	var attempts := 0
	while extra_count > 0 and attempts < 40:
		attempts += 1
		var rx := rng.randi_range(0, 7)
		var ry := rng.randi_range(0, 7)
		var v := Vector2i(rx, ry)
		if occupied.has(v):
			continue
		# Ensure row/col stays <= 5 occupied so no pre-filled complete line
		var row_c := 0
		var col_c := 0
		for k in occupied.keys():
			if k.y == ry:
				row_c += 1
			if k.x == rx:
				col_c += 1
		if row_c >= 5 or col_c >= 5:
			continue
		occupied[v] = true
		cells.append({"x": rx, "y": ry, "sweet": SweetTypes.ALL_TYPES[rng.randi_range(0, 4)], "golden": false})
		extra_count -= 1

	return cells
