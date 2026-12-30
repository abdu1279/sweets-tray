class_name ScoreEngine
extends RefCounted

const POINTS_PER_CELL := 10
const POINTS_PER_LINE := 100
const PERFECT_CLEAR_BONUS := 1000
const GOLDEN_DATE_CELL_BONUS := 25
const DALLAH_CELL_BONUS := 10

static func calculate_move_score(
	cells_placed: int,
	line_details: Array,
	next_combo: int,
	golden_extra_cleared: int,
	is_perfect_clear: bool
) -> Dictionary:
	var placement_points := cells_placed * POINTS_PER_CELL
	var lines_count := line_details.size()
	var line_points := 0
	var single_type_count := 0
	var combo_multiplier := 1.0

	if lines_count > 0:
		var raw_line_sum := 0
		for ld in line_details:
			var per_line := POINTS_PER_LINE
			if bool(ld.get("single_type", false)):
				per_line *= 2
				single_type_count += 1
			raw_line_sum += per_line
		# Multiple lines at once: multiply by the number of lines
		var multi_line_base := raw_line_sum * lines_count
		# Combo: consecutive moves that clear lines add x0.5 each (combo 1 -> 1.0x, combo 2 -> 1.5x, combo 3 -> 2.0x)
		combo_multiplier = 1.0 + 0.5 * float(maxi(0, next_combo - 1))
		line_points = int(round(float(multi_line_base) * combo_multiplier))

	var golden_points := golden_extra_cleared * GOLDEN_DATE_CELL_BONUS
	var perfect_points := PERFECT_CLEAR_BONUS if is_perfect_clear else 0
	var total := placement_points + line_points + golden_points + perfect_points

	return {
		"placement_points": placement_points,
		"line_points": line_points,
		"golden_points": golden_points,
		"perfect_points": perfect_points,
		"total_points": total,
		"lines_count": lines_count,
		"single_type_count": single_type_count,
		"combo": next_combo if lines_count > 0 else 0,
		"combo_multiplier": combo_multiplier,
		"is_perfect_clear": is_perfect_clear,
	}

static func calculate_dallah_charge(lines_count: int, combo: int) -> float:
	if lines_count <= 0:
		return 0.0
	# Fills meaningfully with combos & multi-line clears
	# 1 line combo 1 -> +14%, 1 line combo 2 -> +28%, 2 lines combo 2 -> +46%
	var base := float(lines_count) * 14.0
	var combo_bonus := float(maxi(0, combo - 1)) * 18.0
	var multi_bonus := float(maxi(0, lines_count - 1)) * 8.0
	return base + combo_bonus + multi_bonus
