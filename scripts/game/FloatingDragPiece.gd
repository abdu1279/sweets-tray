class_name FloatingDragPiece
extends Control

# Renders the currently picked-up piece floating cleanly ABOVE the player's finger:
# - Grows smoothly to full board cell size
# - Casts a warm soft shadow below to give tactile height
# - Never blocks input (MOUSE_FILTER_IGNORE)

const FINGER_LIFT_Y := 112.0

var piece: PieceData = null
var target_cell_size: float = 72.0
var finger_global_pos: Vector2 = Vector2.ZERO
var _scale_t: float = 0.0
var _t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func start_drag(p: PieceData, cell_sz: float, gpos: Vector2) -> void:
	piece = p
	target_cell_size = cell_sz
	finger_global_pos = gpos
	_scale_t = 1.0 if GameState.is_reduced_motion() else 0.45
	visible = true
	queue_redraw()

func update_drag(gpos: Vector2) -> void:
	finger_global_pos = gpos
	queue_redraw()

func stop_drag() -> void:
	piece = null
	visible = false
	queue_redraw()

func get_floating_center_global() -> Vector2:
	return finger_global_pos - Vector2(0.0, FINGER_LIFT_Y)

func _process(delta: float) -> void:
	if not visible or piece == null:
		return
	_t += delta
	if _scale_t < 1.0:
		_scale_t = minf(1.0, _scale_t + delta * 9.5)
	queue_redraw()

func _draw() -> void:
	if piece == null:
		return
	var sd := piece.get_shape()
	var cs := target_cell_size * _scale_t
	var local_center := get_floating_center_global() - global_position
	var piece_size := Vector2(float(sd.width) * cs, float(sd.height) * cs)
	var top_left := local_center - piece_size * 0.5
	var cells := piece.get_cells()
	var cb := GameState.is_colorblind()

	# Elevated drop shadow beneath the lifted piece
	var shadow_off := Vector2(0.0, 22.0 * _scale_t)
	for c in cells:
		var sr := Rect2(top_left + Vector2(c.x * cs, c.y * cs) + shadow_off, Vector2(cs, cs)).grow(-cs * 0.10)
		SweetRenderer._draw_rounded_rect(self, sr, cs * 0.24, Color(0.10, 0.05, 0.02, 0.30))

	# Draw the crisp lifted sweets at full board size
	for i in range(cells.size()):
		var c := cells[i]
		var r := Rect2(top_left + Vector2(c.x * cs, c.y * cs), Vector2(cs, cs))
		SweetRenderer.draw_sweet(self, piece.sweet_type, r, 0.98, i == piece.golden_date_index, cb, _t)
