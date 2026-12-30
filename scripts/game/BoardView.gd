class_name BoardView
extends Control

# Interactive 8x8 Brass Sweets Tray:
# - Engraved hammered brass outer rim & corner rosettes
# - Subtle recessed warm tray cells
# - Ghost preview & soft golden glow along lines about to clear
# - Squash-and-bounce per-cell drop animation
# - Warm red pulsing edge when board is nearly full
# - Dallah 3x3 target highlight when pour mode is active
# - Tutorial target highlight cells

signal dallah_target_clicked(center_cell: Vector2i)

const GRID_SIZE := BoardModel.SIZE
const RIM_PADDING := 18.0
const CELL_GAP := 3.0

var board: BoardModel = null
var _t: float = 0.0

# Ghost preview state
var ghost_piece: PieceData = null
var ghost_origin: Vector2i = Vector2i(-1, -1)
var ghost_valid: bool = false
var preview_rows: Array[int] = []
var preview_cols: Array[int] = []

# Dallah pour targeting state
var dallah_mode: bool = false
var dallah_hover_center: Vector2i = Vector2i(3, 3)

# Per-cell drop squash-bounce timers: Vector2i -> elapsed_sec (0..0.32)
var _cell_bounce: Dictionary = {}

# Tutorial glowing target cells: Array[Vector2i]
var tutorial_highlight_cells: Array[Vector2i] = []

func _ready() -> void:
	custom_minimum_size = Vector2(616, 616)
	mouse_filter = Control.MOUSE_FILTER_STOP
	ThemePalette.theme_changed.connect(func(_id): queue_redraw())
	GameState.settings_changed.connect(func(): queue_redraw())

func get_inner_rect() -> Rect2:
	var s := minf(size.x, size.y)
	var ox := (size.x - s) * 0.5
	var oy := (size.y - s) * 0.5
	return Rect2(ox + RIM_PADDING, oy + RIM_PADDING, s - RIM_PADDING * 2.0, s - RIM_PADDING * 2.0)

func get_cell_size() -> float:
	var inner := get_inner_rect()
	return inner.size.x / float(GRID_SIZE)

func get_cell_rect(gx: int, gy: int) -> Rect2:
	var inner := get_inner_rect()
	var cs := inner.size.x / float(GRID_SIZE)
	return Rect2(inner.position.x + gx * cs, inner.position.y + gy * cs, cs, cs)

func get_cell_global_center(gx: int, gy: int) -> Vector2:
	return global_position + get_cell_rect(gx, gy).get_center()

func global_to_grid_origin(piece_center_global: Vector2, piece: PieceData) -> Vector2i:
	if piece == null:
		return Vector2i(-1, -1)
	var sd := piece.get_shape()
	var inner := get_inner_rect()
	var cs := inner.size.x / float(GRID_SIZE)
	var local_center := piece_center_global - global_position
	# Top-left cell center of the piece bounding box
	var piece_top_left := local_center - Vector2(float(sd.width) * cs * 0.5, float(sd.height) * cs * 0.5)
	var rel := piece_top_left - inner.position
	var gx := int(round(rel.x / cs))
	var gy := int(round(rel.y / cs))
	return Vector2i(gx, gy)

func global_to_cell(gpos: Vector2) -> Vector2i:
	var inner := get_inner_rect()
	var cs := inner.size.x / float(GRID_SIZE)
	var rel := (gpos - global_position) - inner.position
	var gx := int(floor(rel.x / cs))
	var gy := int(floor(rel.y / cs))
	return Vector2i(gx, gy)

func set_ghost(piece: PieceData, origin: Vector2i) -> void:
	ghost_piece = piece
	ghost_origin = origin
	preview_rows.clear()
	preview_cols.clear()
	if piece != null and board != null:
		ghost_valid = board.can_place_piece(piece, origin)
		if ghost_valid:
			var prev := board.preview_clear_lines(piece, origin)
			preview_rows = prev["rows"]
			preview_cols = prev["cols"]
	else:
		ghost_valid = false
	queue_redraw()

func clear_ghost() -> void:
	ghost_piece = null
	ghost_valid = false
	preview_rows.clear()
	preview_cols.clear()
	queue_redraw()

func trigger_drop_bounce(positions: Array[Vector2i]) -> void:
	if GameState.is_reduced_motion():
		return
	for p in positions:
		_cell_bounce[p] = 0.0
	queue_redraw()

func set_dallah_mode(active: bool) -> void:
	dallah_mode = active
	if active:
		dallah_hover_center = Vector2i(3, 3)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if not dallah_mode:
		return
	if event is InputEventMouseMotion:
		var c := global_to_cell(global_position + event.position)
		if board != null and board.in_bounds(c.x, c.y):
			dallah_hover_center = Vector2i(clampi(c.x, 1, GRID_SIZE - 2), clampi(c.y, 1, GRID_SIZE - 2))
			queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var c := global_to_cell(global_position + event.position)
		if board != null and board.in_bounds(c.x, c.y):
			var clamped := Vector2i(clampi(c.x, 1, GRID_SIZE - 2), clampi(c.y, 1, GRID_SIZE - 2))
			dallah_hover_center = clamped
			emit_signal("dallah_target_clicked", clamped)
			accept_event()

func _process(delta: float) -> void:
	_t += delta
	var keys := _cell_bounce.keys()
	for k in keys:
		var v := float(_cell_bounce[k]) + delta
		if v >= 0.30:
			_cell_bounce.erase(k)
		else:
			_cell_bounce[k] = v
	queue_redraw()

func _draw() -> void:
	var s := minf(size.x, size.y)
	if s <= 10.0:
		return
	var ox := (size.x - s) * 0.5
	var oy := (size.y - s) * 0.5
	var tray_rect := Rect2(ox, oy, s, s)
	var inner := get_inner_rect()
	var cs := inner.size.x / float(GRID_SIZE)
	var reduced := GameState.is_reduced_motion()
	var t_anim := 0.0 if reduced else _t

	var brass := ThemePalette.col("brass_rim")
	var brass_light := ThemePalette.col("gold_light")
	var brass_dark := ThemePalette.col("gold_dark")
	var brass_inner := ThemePalette.col("brass_inner")
	var cell_a := ThemePalette.col("cell_empty_a")
	var cell_b := ThemePalette.col("cell_empty_b")

	# 1. Board nearly full warm red edge pulse
	var near_full := board != null and board.get_fill_ratio() >= 0.75
	if near_full:
		var pulse := 0.55 + 0.45 * sin(t_anim * 4.5)
		SweetRenderer._draw_rounded_rect(self, tray_rect.grow(8.0), 30.0, ThemePalette.col("danger_pulse") * Color(1, 1, 1, 0.38 * pulse))

	# 2. Grounded tray shadow & Hammered Brass Outer Rim
	SweetRenderer._draw_rounded_rect(self, Rect2(tray_rect.position + Vector2(0, 8), tray_rect.size), 26.0, Color(0.10, 0.05, 0.02, 0.42))
	SweetRenderer._draw_rounded_rect(self, tray_rect, 26.0, brass_dark)
	SweetRenderer._draw_rounded_rect(self, tray_rect.grow(-3.0), 24.0, brass)
	SweetRenderer._draw_rounded_rect(self, tray_rect.grow(-6.5), 21.0, brass_light * Color(1, 1, 1, 0.45))
	SweetRenderer._draw_rounded_rect(self, tray_rect.grow(-9.5), 19.0, brass)

	# Decorative engraved brass corner rivets/rosettes
	var corner_off := 11.0
	for cp in [
		tray_rect.position + Vector2(corner_off, corner_off),
		Vector2(tray_rect.end.x - corner_off, tray_rect.position.y + corner_off),
		Vector2(tray_rect.position.x + corner_off, tray_rect.end.y - corner_off),
		tray_rect.end - Vector2(corner_off, corner_off),
	]:
		draw_circle(cp, 4.5, brass_dark)
		draw_circle(cp, 2.8, brass_light)

	# Inner recessed tray bed
	SweetRenderer._draw_rounded_rect(self, inner.grow(4.0), 14.0, brass_inner)

	# 3. Draw 8x8 tray sockets
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var cr := get_cell_rect(x, y).grow(-CELL_GAP * 0.5)
			var base_col := cell_a if (x + y) % 2 == 0 else cell_b
			SweetRenderer._draw_rounded_rect(self, cr, 8.0, base_col)
			# Subtle engraved inner rim highlight
			draw_line(
				Vector2(cr.position.x + 6, cr.end.y - 1.5),
				Vector2(cr.end.x - 6, cr.end.y - 1.5),
				brass * Color(1, 1, 1, 0.12),
				1.2
			)

	# 4. Tutorial highlighted target cells
	if not tutorial_highlight_cells.is_empty():
		var pulse := 0.55 + 0.45 * sin(t_anim * 5.0)
		for tc in tutorial_highlight_cells:
			var cr := get_cell_rect(tc.x, tc.y).grow(-CELL_GAP * 0.5)
			SweetRenderer._draw_rounded_rect(self, cr, 9.0, Color("#F4D47A", 0.34 * pulse))
			draw_rect(cr.grow(-1.0), Color("#FFE28A", 0.85 * pulse), false, 3.0)

	# 5. Soft golden glow along rows & columns about to clear!
	if ghost_valid and (not preview_rows.is_empty() or not preview_cols.is_empty()):
		var glow_pulse := 0.72 + 0.28 * sin(t_anim * 7.0)
		var glow_col := Color("#F7D472", 0.34 * glow_pulse)
		var border_col := Color("#FFE596", 0.82 * glow_pulse)
		for ry in preview_rows:
			var r_rect := Rect2(inner.position.x, inner.position.y + ry * cs, inner.size.x, cs).grow(-1.5)
			SweetRenderer._draw_rounded_rect(self, r_rect, 10.0, glow_col)
			draw_rect(r_rect, border_col, false, 3.0)
		for cx in preview_cols:
			var c_rect := Rect2(inner.position.x + cx * cs, inner.position.y, cs, inner.size.y).grow(-1.5)
			SweetRenderer._draw_rounded_rect(self, c_rect, 10.0, glow_col)
			draw_rect(c_rect, border_col, false, 3.0)

	# 6. Draw placed sweets on the board (with squash & bounce on fresh drops)
	var cb := GameState.is_colorblind()
	if board != null:
		for y in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				var st := board.get_cell(x, y)
				if st == SweetTypes.Type.NONE:
					continue
				var cr := get_cell_rect(x, y)
				var pos := Vector2i(x, y)
				if _cell_bounce.has(pos):
					var bt := float(_cell_bounce[pos]) / 0.30
					# Squash wide then bounce tall then settle to 1.0
					var sx := 1.0 + sin(bt * PI * 2.0) * (1.0 - bt) * 0.20
					var sy := 1.0 - sin(bt * PI * 2.0) * (1.0 - bt) * 0.18
					var c_mid := cr.get_center()
					var bsz := Vector2(cr.size.x * sx, cr.size.y * sy)
					cr = Rect2(c_mid - bsz * 0.5, bsz)

				SweetRenderer.draw_sweet(self, st, cr, 1.0, board.is_golden(x, y), cb, t_anim)

	# 7. Ghost placement preview
	if ghost_piece != null and ghost_valid:
		var cells := ghost_piece.get_cells()
		for i in range(cells.size()):
			var g := ghost_origin + cells[i]
			if board != null and board.in_bounds(g.x, g.y):
				var cr := get_cell_rect(g.x, g.y)
				SweetRenderer._draw_rounded_rect(self, cr.grow(-3.0), 9.0, Color("#F7DC8C", 0.22))
				SweetRenderer.draw_sweet(self, ghost_piece.sweet_type, cr, 0.52, i == ghost_piece.golden_date_index, cb, t_anim)

	# 8. Dallah 3x3 target reticle overlay
	if dallah_mode:
		var cx := clampi(dallah_hover_center.x, 1, GRID_SIZE - 2)
		var cy := clampi(dallah_hover_center.y, 1, GRID_SIZE - 2)
		var z_rect := Rect2(inner.position.x + (cx - 1) * cs, inner.position.y + (cy - 1) * cs, cs * 3.0, cs * 3.0)
		var pulse := 0.72 + 0.28 * sin(t_anim * 6.0)
		SweetRenderer._draw_rounded_rect(self, z_rect, 12.0, Color("#E7B952", 0.28 * pulse))
		draw_rect(z_rect.grow(-2.0), Color("#FFE394", 0.92 * pulse), false, 4.0)
