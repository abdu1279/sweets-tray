class_name TraySlotView
extends Control

# Lower serving tray slot for one piece.
# Handles one-finger touch pickup, floating lifted piece above finger at full board size with drop shadow,
# invalid drop shake + smooth glide back, and crisp spring arrival for new sets.

signal drag_started(slot_index: int, piece: PieceData, global_pos: Vector2)
signal drag_moved(slot_index: int, piece: PieceData, global_pos: Vector2)
signal drag_ended(slot_index: int, piece: PieceData, global_pos: Vector2)

var slot_index: int = 0
var piece: PieceData = null
var is_dragging: bool = false
var is_fitting_on_board: bool = true
var input_locked: bool = false

var _t: float = 0.0
var _appear_progress: float = 1.0
var _shake_timer: float = 0.0
var _return_anim_active: bool = false
var _return_from_global: Vector2 = Vector2.ZERO
var _return_elapsed: float = 0.0
const RETURN_DUR := 0.22

func _ready() -> void:
	custom_minimum_size = Vector2(188, 174)
	mouse_filter = Control.MOUSE_FILTER_STOP
	GameState.settings_changed.connect(func(): queue_redraw())

func set_piece(p: PieceData, animate_in: bool = true) -> void:
	piece = p
	is_dragging = false
	_return_anim_active = false
	_shake_timer = 0.0
	if animate_in and not GameState.is_reduced_motion():
		_appear_progress = 0.0
	else:
		_appear_progress = 1.0
	queue_redraw()

func set_fitting(fits: bool) -> void:
	is_fitting_on_board = fits
	queue_redraw()

func play_invalid_return(from_global: Vector2) -> void:
	is_dragging = false
	if GameState.is_reduced_motion():
		queue_redraw()
		return
	_shake_timer = 0.28
	_return_anim_active = true
	_return_from_global = from_global
	_return_elapsed = 0.0
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if input_locked or piece == null or piece.placed:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			is_dragging = true
			_return_anim_active = false
			AudioManager.play_pickup()
			emit_signal("drag_started", slot_index, piece, global_position + event.position)
			queue_redraw()
			accept_event()
		elif is_dragging:
			is_dragging = false
			emit_signal("drag_ended", slot_index, piece, global_position + event.position)
			queue_redraw()
			accept_event()
	elif event is InputEventMouseMotion and is_dragging:
		emit_signal("drag_moved", slot_index, piece, global_position + event.position)
		accept_event()

func _process(delta: float) -> void:
	_t += delta
	var need_redraw := false
	if _appear_progress < 1.0:
		_appear_progress = minf(1.0, _appear_progress + delta * 4.5)
		need_redraw = true
	if _shake_timer > 0.0:
		_shake_timer = maxf(0.0, _shake_timer - delta)
		need_redraw = true
	if _return_anim_active:
		_return_elapsed += delta
		if _return_elapsed >= RETURN_DUR:
			_return_anim_active = false
		need_redraw = true
	if piece != null and not piece.placed and piece.has_golden_date():
		need_redraw = true
	if need_redraw:
		queue_redraw()

func _draw() -> void:
	# Subtle recessed coaster slot on the wooden tray
	var slot_rect := Rect2(6, 6, size.x - 12, size.y - 12)
	SweetRenderer._draw_rounded_rect(self, slot_rect, 18.0, ThemePalette.col("wood_dark") * Color(1, 1, 1, 0.32))
	draw_rect(slot_rect, ThemePalette.col("gold") * Color(1, 1, 1, 0.25), false, 2.0)

	if piece == null or piece.placed or is_dragging:
		return

	var sd := piece.get_shape()
	var max_dim := maxi(sd.width, sd.height)
	var usable := minf(size.x - 32.0, size.y - 32.0)
	var cs := minf(36.0, usable / float(maxi(2, max_dim)))

	# Spring scale-in curve
	var s_ease := _appear_progress
	if s_ease < 1.0:
		var ov := 1.0 - pow(1.0 - s_ease, 3.0)
		s_ease = ov + sin(s_ease * PI) * 0.10

	var piece_size := Vector2(float(sd.width) * cs, float(sd.height) * cs) * s_ease
	var center := size * 0.5
	if _return_anim_active:
		var u := clampf(_return_elapsed / RETURN_DUR, 0.0, 1.0)
		var ease_u := 1.0 - pow(1.0 - u, 3.0)
		var start_local := _return_from_global - global_position
		center = start_local.lerp(size * 0.5, ease_u)
	if _shake_timer > 0.0:
		center.x += sin(_shake_timer * 52.0) * 11.0 * (_shake_timer / 0.28)

	var top_left := center - piece_size * 0.5
	var cell_sz := cs * s_ease
	var alpha := 1.0 if is_fitting_on_board else 0.42
	var cb := GameState.is_colorblind()
	var cells := piece.get_cells()

	for i in range(cells.size()):
		var c := cells[i]
		var r := Rect2(top_left + Vector2(c.x * cell_sz, c.y * cell_sz), Vector2(cell_sz, cell_sz))
		SweetRenderer.draw_sweet(self, piece.sweet_type, r, alpha, i == piece.golden_date_index, cb, _t)
