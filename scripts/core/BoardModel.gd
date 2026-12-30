class_name BoardModel
extends RefCounted

const SIZE := 8

# grid[y][x] -> SweetTypes.Type (0 = empty)
var grid: Array = []
# golden[y][x] -> bool (whether cell contains a Golden Date)
var golden: Array = []

func _init() -> void:
	clear_board()

func clear_board() -> void:
	grid = []
	golden = []
	for y in range(SIZE):
		var row: Array[int] = []
		var grow: Array[bool] = []
		for x in range(SIZE):
			row.append(SweetTypes.Type.NONE)
			grow.append(false)
		grid.append(row)
		golden.append(grow)

func clone() -> BoardModel:
	var copy := BoardModel.new()
	for y in range(SIZE):
		for x in range(SIZE):
			copy.grid[y][x] = grid[y][x]
			copy.golden[y][x] = golden[y][x]
	return copy

func in_bounds(x: int, y: int) -> bool:
	return x >= 0 and x < SIZE and y >= 0 and y < SIZE

func get_cell(x: int, y: int) -> int:
	if not in_bounds(x, y):
		return SweetTypes.Type.NONE
	return int(grid[y][x])

func is_golden(x: int, y: int) -> bool:
	if not in_bounds(x, y):
		return false
	return bool(golden[y][x])

func set_cell(x: int, y: int, sweet_type: int, is_gold: bool = false) -> void:
	if not in_bounds(x, y):
		return
	grid[y][x] = sweet_type
	golden[y][x] = is_gold and sweet_type != SweetTypes.Type.NONE

func get_occupied_count() -> int:
	var count := 0
	for y in range(SIZE):
		for x in range(SIZE):
			if int(grid[y][x]) != SweetTypes.Type.NONE:
				count += 1
	return count

func get_fill_ratio() -> float:
	return float(get_occupied_count()) / float(SIZE * SIZE)

func is_empty() -> bool:
	return get_occupied_count() == 0

func has_any_golden_date() -> bool:
	for y in range(SIZE):
		for x in range(SIZE):
			if bool(golden[y][x]):
				return true
	return false

func can_place_cells(cells: Array[Vector2i], origin: Vector2i) -> bool:
	for c in cells:
		var gx := origin.x + c.x
		var gy := origin.y + c.y
		if not in_bounds(gx, gy):
			return false
		if int(grid[gy][gx]) != SweetTypes.Type.NONE:
			return false
	return true

func can_place_piece(piece: PieceData, origin: Vector2i) -> bool:
	if piece == null or piece.placed:
		return false
	return can_place_cells(piece.get_cells(), origin)

func has_any_valid_placement_for_cells(cells: Array[Vector2i]) -> bool:
	for y in range(SIZE):
		for x in range(SIZE):
			if can_place_cells(cells, Vector2i(x, y)):
				return true
	return false

func has_any_valid_placement_for_piece(piece: PieceData) -> bool:
	if piece == null or piece.placed:
		return false
	return has_any_valid_placement_for_cells(piece.get_cells())

func has_any_legal_move(pieces: Array) -> bool:
	for p in pieces:
		if p != null and not p.placed and has_any_valid_placement_for_piece(p):
			return true
	return false

func is_game_over(pieces: Array, dallah_full: bool) -> bool:
	# Game over when no piece fits AND no rescue (full coffee pot) is available
	if dallah_full:
		return false
	var any_unplaced := false
	for p in pieces:
		if p != null and not p.placed:
			any_unplaced = true
			if has_any_valid_placement_for_piece(p):
				return false
	return any_unplaced

func preview_clear_lines(piece: PieceData, origin: Vector2i) -> Dictionary:
	var result := {"rows": [] as Array[int], "cols": [] as Array[int]}
	if not can_place_piece(piece, origin):
		return result
	var temp := clone()
	var cells := piece.get_cells()
	for i in range(cells.size()):
		var c := cells[i]
		temp.set_cell(origin.x + c.x, origin.y + c.y, piece.sweet_type, i == piece.golden_date_index)

	for y in range(SIZE):
		var full := true
		for x in range(SIZE):
			if int(temp.grid[y][x]) == SweetTypes.Type.NONE:
				full = false
				break
		if full:
			result["rows"].append(y)

	for x in range(SIZE):
		var full := true
		for y in range(SIZE):
			if int(temp.grid[y][x]) == SweetTypes.Type.NONE:
				full = false
				break
		if full:
			result["cols"].append(x)

	return result

func place_piece(piece: PieceData, origin: Vector2i, current_combo: int) -> Dictionary:
	if not can_place_piece(piece, origin):
		return {"ok": false}

	var cells := piece.get_cells()
	var placed_positions: Array[Vector2i] = []
	for i in range(cells.size()):
		var pos := origin + cells[i]
		set_cell(pos.x, pos.y, piece.sweet_type, i == piece.golden_date_index)
		placed_positions.append(pos)

	piece.placed = true

	# Find full rows and columns
	var full_rows: Array[int] = []
	var full_cols: Array[int] = []

	for y in range(SIZE):
		var full := true
		for x in range(SIZE):
			if int(grid[y][x]) == SweetTypes.Type.NONE:
				full = false
				break
		if full:
			full_rows.append(y)

	for x in range(SIZE):
		var full := true
		for y in range(SIZE):
			if int(grid[y][x]) == SweetTypes.Type.NONE:
				full = false
				break
		if full:
			full_cols.append(x)

	# Gather line details BEFORE clearing (for single-type x2 & guest 5+ sweet orders)
	var line_details: Array = []
	for y in full_rows:
		line_details.append(_analyze_row(y))
	for x in full_cols:
		line_details.append(_analyze_col(x))

	# Collect unique cells cleared by full lines + check for Golden Date
	var cleared_map: Dictionary = {}
	var cleared_cells: Array = []
	var triggered_golden_types: Array[int] = []
	var golden_origins: Array[Vector2i] = []

	for y in full_rows:
		for x in range(SIZE):
			var pos := Vector2i(x, y)
			if not cleared_map.has(pos):
				cleared_map[pos] = true
				var st := get_cell(x, y)
				var is_g := is_golden(x, y)
				cleared_cells.append({"pos": pos, "sweet_type": st, "golden": is_g})
				if is_g and st != SweetTypes.Type.NONE:
					golden_origins.append(pos)
					if not triggered_golden_types.has(st):
						triggered_golden_types.append(st)

	for x in full_cols:
		for y in range(SIZE):
			var pos := Vector2i(x, y)
			if not cleared_map.has(pos):
				cleared_map[pos] = true
				var st := get_cell(x, y)
				var is_g := is_golden(x, y)
				cleared_cells.append({"pos": pos, "sweet_type": st, "golden": is_g})
				if is_g and st != SweetTypes.Type.NONE:
					golden_origins.append(pos)
					if not triggered_golden_types.has(st):
						triggered_golden_types.append(st)

	# Actually clear the line cells
	for entry in cleared_cells:
		var p: Vector2i = entry["pos"]
		set_cell(p.x, p.y, SweetTypes.Type.NONE, false)

	# Golden Date cascade: clears whole sweet type from the board
	var golden_extra_cells: Array = []
	if not triggered_golden_types.is_empty():
		var pending_types: Array[int] = triggered_golden_types.duplicate()
		var processed_types: Dictionary = {}
		while not pending_types.is_empty():
			var target_type: int = pending_types.pop_front()
			if processed_types.has(target_type):
				continue
			processed_types[target_type] = true
			for y in range(SIZE):
				for x in range(SIZE):
					if get_cell(x, y) == target_type:
						var pos := Vector2i(x, y)
						var is_g := is_golden(x, y)
						golden_extra_cells.append({"pos": pos, "sweet_type": target_type, "golden": is_g})
						set_cell(x, y, SweetTypes.Type.NONE, false)

	var lines_count := line_details.size()
	var next_combo := (current_combo + 1) if lines_count > 0 else 0
	var is_perfect := (lines_count > 0 or not golden_extra_cells.is_empty()) and is_empty()

	var score_info := ScoreEngine.calculate_move_score(
		cells.size(),
		line_details,
		next_combo,
		golden_extra_cells.size(),
		is_perfect
	)

	return {
		"ok": true,
		"placed_positions": placed_positions,
		"full_rows": full_rows,
		"full_cols": full_cols,
		"line_details": line_details,
		"cleared_cells": cleared_cells,
		"golden_triggered": not triggered_golden_types.is_empty(),
		"golden_types": triggered_golden_types,
		"golden_origins": golden_origins,
		"golden_extra_cells": golden_extra_cells,
		"score_info": score_info,
		"next_combo": next_combo,
		"is_perfect_clear": is_perfect,
	}

func pour_dallah_3x3(center: Vector2i) -> Dictionary:
	# Clamp 3x3 center to [1..SIZE-2] so a full 3x3 area is always inside the board
	var cx := clampi(center.x, 1, SIZE - 2)
	var cy := clampi(center.y, 1, SIZE - 2)
	var cleared_cells: Array = []
	var triggered_golden_types: Array[int] = []
	var golden_origins: Array[Vector2i] = []

	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var px := cx + dx
			var py := cy + dy
			var st := get_cell(px, py)
			if st != SweetTypes.Type.NONE:
				var is_g := is_golden(px, py)
				var pos := Vector2i(px, py)
				cleared_cells.append({"pos": pos, "sweet_type": st, "golden": is_g})
				set_cell(px, py, SweetTypes.Type.NONE, false)
				if is_g:
					golden_origins.append(pos)
					if not triggered_golden_types.has(st):
						triggered_golden_types.append(st)

	var golden_extra_cells: Array = []
	for target_type in triggered_golden_types:
		for y in range(SIZE):
			for x in range(SIZE):
				if get_cell(x, y) == target_type:
					golden_extra_cells.append({"pos": Vector2i(x, y), "sweet_type": target_type, "golden": is_golden(x, y)})
					set_cell(x, y, SweetTypes.Type.NONE, false)

	var points := cleared_cells.size() * ScoreEngine.DALLAH_CELL_BONUS + golden_extra_cells.size() * ScoreEngine.GOLDEN_DATE_CELL_BONUS
	var is_perfect := (not cleared_cells.is_empty()) and is_empty()
	if is_perfect:
		points += ScoreEngine.PERFECT_CLEAR_BONUS

	return {
		"ok": true,
		"center": Vector2i(cx, cy),
		"cleared_cells": cleared_cells,
		"golden_triggered": not triggered_golden_types.is_empty(),
		"golden_types": triggered_golden_types,
		"golden_origins": golden_origins,
		"golden_extra_cells": golden_extra_cells,
		"points": points,
		"is_perfect_clear": is_perfect,
	}

func _analyze_row(y: int) -> Dictionary:
	var counts: Dictionary = {}
	var first_type := get_cell(0, y)
	var single_type := first_type != SweetTypes.Type.NONE
	for x in range(SIZE):
		var st := get_cell(x, y)
		counts[st] = int(counts.get(st, 0)) + 1
		if st != first_type:
			single_type = false
	return {
		"axis": "row",
		"index": y,
		"counts": counts,
		"single_type": single_type,
		"single_sweet_type": first_type if single_type else SweetTypes.Type.NONE,
	}

func _analyze_col(x: int) -> Dictionary:
	var counts: Dictionary = {}
	var first_type := get_cell(x, 0)
	var single_type := first_type != SweetTypes.Type.NONE
	for y in range(SIZE):
		var st := get_cell(x, y)
		counts[st] = int(counts.get(st, 0)) + 1
		if st != first_type:
			single_type = false
	return {
		"axis": "col",
		"index": x,
		"counts": counts,
		"single_type": single_type,
		"single_sweet_type": first_type if single_type else SweetTypes.Type.NONE,
	}

func to_dict() -> Dictionary:
	var g_copy: Array = []
	var gold_copy: Array = []
	for y in range(SIZE):
		g_copy.append(grid[y].duplicate())
		gold_copy.append(golden[y].duplicate())
	return {
		"grid": g_copy,
		"golden": gold_copy,
	}

func from_dict(d: Dictionary) -> void:
	clear_board()
	var g: Array = d.get("grid", [])
	var gold: Array = d.get("golden", [])
	for y in range(mini(SIZE, g.size())):
		var row: Array = g[y]
		var grow: Array = gold[y] if y < gold.size() else []
		for x in range(mini(SIZE, row.size())):
			var st := int(row[x])
			var is_g := bool(grow[x]) if x < grow.size() else false
			set_cell(x, y, st, is_g)
