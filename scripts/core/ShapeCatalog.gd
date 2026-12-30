class_name ShapeCatalog
extends RefCounted

# Difficulty tiers control gentle progression:
# 1 = easy (common from start)
# 2 = medium (moderate at start, grows with score)
# 3 = hard / large / awkward (rare at start, increases with score)

class ShapeDef extends RefCounted:
	var id: String
	var cells: Array[Vector2i]
	var tier: int
	var base_weight: float
	var width: int
	var height: int

	func _init(p_id: String, p_cells: Array, p_tier: int, p_weight: float) -> void:
		id = p_id
		tier = p_tier
		base_weight = p_weight
		cells = []
		var max_x := 0
		var max_y := 0
		for c in p_cells:
			var v := Vector2i(c[0], c[1])
			cells.append(v)
			if v.x > max_x:
				max_x = v.x
			if v.y > max_y:
				max_y = v.y
		width = max_x + 1
		height = max_y + 1

static var _shapes: Array[ShapeDef] = []
static var _by_id: Dictionary = {}

static func _ensure_loaded() -> void:
	if not _shapes.is_empty():
		return
	var defs: Array = [
		# 1 cell
		["dot_1", [[0, 0]], 1, 1.3],

		# Lines of 2 (H & V)
		["line_2h", [[0, 0], [1, 0]], 1, 1.6],
		["line_2v", [[0, 0], [0, 1]], 1, 1.6],

		# Lines of 3 (H & V)
		["line_3h", [[0, 0], [1, 0], [2, 0]], 1, 1.5],
		["line_3v", [[0, 0], [0, 1], [0, 2]], 1, 1.5],

		# Lines of 4 (H & V)
		["line_4h", [[0, 0], [1, 0], [2, 0], [3, 0]], 2, 1.1],
		["line_4v", [[0, 0], [0, 1], [0, 2], [0, 3]], 2, 1.1],

		# Lines of 5 (H & V)
		["line_5h", [[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]], 3, 0.85],
		["line_5v", [[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]], 3, 0.85],

		# Squares 2x2 and 3x3
		["sq_2x2", [[0, 0], [1, 0], [0, 1], [1, 1]], 1, 1.7],
		["sq_3x3", [
			[0, 0], [1, 0], [2, 0],
			[0, 1], [1, 1], [2, 1],
			[0, 2], [1, 2], [2, 2],
		], 3, 0.9],

		# Rectangles 2x3 and 3x2
		["rect_2x3", [
			[0, 0], [1, 0],
			[0, 1], [1, 1],
			[0, 2], [1, 2],
		], 3, 0.8],
		["rect_3x2", [
			[0, 0], [1, 0], [2, 0],
			[0, 1], [1, 1], [2, 1],
		], 3, 0.8],

		# Small L (3 cells, 4 orientations)
		["small_l_0", [[0, 0], [0, 1], [1, 1]], 1, 1.0],
		["small_l_1", [[1, 0], [0, 1], [1, 1]], 1, 1.0],
		["small_l_2", [[0, 0], [1, 0], [0, 1]], 1, 1.0],
		["small_l_3", [[0, 0], [1, 0], [1, 1]], 1, 1.0],

		# Big L (5 cells, 4 orientations)
		["big_l_0", [[0, 0], [0, 1], [0, 2], [1, 2], [2, 2]], 3, 0.65],
		["big_l_1", [[2, 0], [2, 1], [0, 2], [1, 2], [2, 2]], 3, 0.65],
		["big_l_2", [[0, 0], [1, 0], [2, 0], [0, 1], [0, 2]], 3, 0.65],
		["big_l_3", [[0, 0], [1, 0], [2, 0], [2, 1], [2, 2]], 3, 0.65],

		# L (4 cells, 4 orientations)
		["l4_0", [[0, 0], [0, 1], [0, 2], [1, 2]], 2, 0.7],
		["l4_1", [[0, 0], [1, 0], [2, 0], [0, 1]], 2, 0.7],
		["l4_2", [[0, 0], [1, 0], [1, 1], [1, 2]], 2, 0.7],
		["l4_3", [[2, 0], [0, 1], [1, 1], [2, 1]], 2, 0.7],

		# J (4 cells, 4 orientations)
		["j4_0", [[1, 0], [1, 1], [1, 2], [0, 2]], 2, 0.7],
		["j4_1", [[0, 0], [0, 1], [1, 1], [2, 1]], 2, 0.7],
		["j4_2", [[0, 0], [1, 0], [0, 1], [0, 2]], 2, 0.7],
		["j4_3", [[0, 0], [1, 0], [2, 0], [2, 1]], 2, 0.7],

		# T (4 cells, 4 orientations)
		["t4_0", [[0, 0], [1, 0], [2, 0], [1, 1]], 2, 0.75],
		["t4_1", [[1, 0], [0, 1], [1, 1], [2, 1]], 2, 0.75],
		["t4_2", [[0, 0], [0, 1], [0, 2], [1, 1]], 2, 0.75],
		["t4_3", [[1, 0], [0, 1], [1, 1], [1, 2]], 2, 0.75],

		# S and Z (both orientations each)
		["s4_h", [[1, 0], [2, 0], [0, 1], [1, 1]], 2, 0.65],
		["s4_v", [[0, 0], [0, 1], [1, 1], [1, 2]], 2, 0.65],
		["z4_h", [[0, 0], [1, 0], [1, 1], [2, 1]], 2, 0.65],
		["z4_v", [[1, 0], [0, 1], [1, 1], [0, 2]], 2, 0.65],

		# 2-cell diagonals (both orientations)
		["diag_2a", [[0, 0], [1, 1]], 2, 0.6],
		["diag_2b", [[1, 0], [0, 1]], 2, 0.6],

		# 3-cell diagonals (both orientations)
		["diag_3a", [[0, 0], [1, 1], [2, 2]], 3, 0.45],
		["diag_3b", [[2, 0], [1, 1], [0, 2]], 3, 0.45],

		# Plus shape (5 cells)
		["plus_5", [[1, 0], [0, 1], [1, 1], [2, 1], [1, 2]], 3, 0.55],
	]

	for d in defs:
		var sd := ShapeDef.new(d[0], d[1], d[2], d[3])
		_shapes.append(sd)
		_by_id[sd.id] = sd

static func get_all() -> Array[ShapeDef]:
	_ensure_loaded()
	return _shapes

static func get_by_id(id: String) -> ShapeDef:
	_ensure_loaded()
	return _by_id.get(id, null)

static func get_weight_for_score(shape: ShapeDef, score: int) -> float:
	# Gentle difficulty ramp from score 0 up to ~4000
	var t := clampf(float(score) / 4000.0, 0.0, 1.0)
	var tier_mult := 1.0
	match shape.tier:
		1:
			# Easy pieces start strong, gradually soften
			tier_mult = lerpf(1.9, 0.85, t)
		2:
			# Medium pieces start modest, peak mid-game
			tier_mult = lerpf(0.55, 1.15, t)
		3:
			# Large & awkward pieces are rare at the start, rise gently
			tier_mult = lerpf(0.08, 1.15, t * t * 0.6 + t * 0.4)
	return shape.base_weight * tier_mult
