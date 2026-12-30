class_name PieceGenerator
extends RefCounted

var rng: RandomNumberGenerator

func _init(seed_value: int = -1) -> void:
	rng = RandomNumberGenerator.new()
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()

func generate_set(
	board: BoardModel,
	score: int,
	allow_golden_date: bool = true,
	preferred_sweet_type: int = SweetTypes.Type.NONE,
	moves_played: int = 0
) -> Array[PieceData]:
	var all_shapes := ShapeCatalog.get_all()
	var fitting_shapes: Array[ShapeCatalog.ShapeDef] = []
	for sd in all_shapes:
		if board.has_any_valid_placement_for_cells(sd.cells):
			fitting_shapes.append(sd)

	var result: Array[PieceData] = []
	var has_legal_in_set := false
	var golden_already_exists := board.has_any_golden_date()
	var used_shape_ids: Dictionary = {}

	for slot in range(3):
		var chosen_shape: ShapeCatalog.ShapeDef = null
		# Guarantee at least one legal move whenever the board allows it
		var must_fit := (slot == 2 and not has_legal_in_set and not fitting_shapes.is_empty())
		if must_fit:
			chosen_shape = _pick_weighted_shape(fitting_shapes, score, used_shape_ids)
		else:
			# On tight boards (>65% full), gently bias slot 0 toward fitting shapes for fairness
			if slot == 0 and board.get_fill_ratio() > 0.65 and not fitting_shapes.is_empty() and rng.randf() < 0.75:
				chosen_shape = _pick_weighted_shape(fitting_shapes, score, used_shape_ids)
			else:
				chosen_shape = _pick_weighted_shape(all_shapes, score, used_shape_ids)

		if chosen_shape == null:
			chosen_shape = all_shapes[0]

		used_shape_ids[chosen_shape.id] = true
		if board.has_any_valid_placement_for_cells(chosen_shape.cells):
			has_legal_in_set = true

		var sweet_type := _pick_sweet_type(preferred_sweet_type)
		var golden_idx := -1
		if allow_golden_date and not golden_already_exists and moves_played >= 3:
			# Rare golden date (~8% per piece, max 1 at a time across board & tray)
			if rng.randf() < 0.08:
				golden_idx = rng.randi_range(0, chosen_shape.cells.size() - 1)
				golden_already_exists = true

		result.append(PieceData.new(chosen_shape.id, sweet_type, golden_idx, false))

	# Shuffle piece order so guaranteed legal piece isn't always slot 2
	for i in range(result.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := result[i]
		result[i] = result[j]
		result[j] = tmp

	return result

func _pick_weighted_shape(pool: Array[ShapeCatalog.ShapeDef], score: int, used_ids: Dictionary) -> ShapeCatalog.ShapeDef:
	if pool.is_empty():
		return null
	var total_weight := 0.0
	var weights: Array[float] = []
	for sd in pool:
		var w := ShapeCatalog.get_weight_for_score(sd, score)
		# Mildly discourage duplicate identical shapes in the same set of 3
		if used_ids.has(sd.id):
			w *= 0.25
		weights.append(w)
		total_weight += w

	if total_weight <= 0.0:
		return pool[rng.randi_range(0, pool.size() - 1)]

	var roll := rng.randf() * total_weight
	var acc := 0.0
	for i in range(pool.size()):
		acc += weights[i]
		if roll <= acc:
			return pool[i]
	return pool[pool.size() - 1]

func _pick_sweet_type(preferred_sweet_type: int) -> int:
	# Gentle bias toward guest's ordered sweet so orders feel achievable and rewarding
	if preferred_sweet_type != SweetTypes.Type.NONE and rng.randf() < 0.34:
		return preferred_sweet_type
	var all_types := SweetTypes.ALL_TYPES
	return all_types[rng.randi_range(0, all_types.size() - 1)]
