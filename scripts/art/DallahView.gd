class_name DallahView
extends Control

# Ornate brass Arabic coffee pot (Dallah) HUD control:
# - Smoothly fills from 0..100% with combos & line clears
# - Gentle rising steam wisps when warm or ready
# - Pulses with golden hospitality glow when full (and urgent rescue beacon when board is stuck!)
# - Tappable button target to activate/cancel 3x3 pour mode

signal dallah_tapped()

var charge: float = 0.0 # 0..100
var display_charge: float = 0.0
var is_pouring_mode: bool = false
var rescue_needed: bool = false
var _t: float = 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(146, 124)
	mouse_filter = Control.MOUSE_FILTER_STOP
	L10n.language_changed.connect(func(_l): queue_redraw())
	ThemePalette.theme_changed.connect(func(_t_id): queue_redraw())

func is_full() -> bool:
	return charge >= 100.0 - 0.01

func set_charge(val: float) -> void:
	charge = clampf(val, 0.0, 100.0)
	queue_redraw()

func set_pouring_mode(active: bool) -> void:
	is_pouring_mode = active
	queue_redraw()

func set_rescue_needed(needed: bool) -> void:
	rescue_needed = needed
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		AudioManager.play_ui_tap()
		emit_signal("dallah_tapped")
		accept_event()

func _process(delta: float) -> void:
	_t += delta
	display_charge = lerpf(display_charge, charge, minf(1.0, delta * 8.0))
	queue_redraw()

func _draw() -> void:
	var reduced := GameState.is_reduced_motion()
	var t_anim := 0.0 if reduced else _t
	var full := is_full()

	var gold := ThemePalette.col("gold")
	var gold_light := ThemePalette.col("gold_light")
	var gold_dark := ThemePalette.col("gold_dark")
	var wood := ThemePalette.col("wood")
	var parchment := ThemePalette.col("parchment")

	var bg_rect := Rect2(4, 8, size.x - 8, size.y - 16)
	# Outer glow if full or selected for pour
	if full or is_pouring_mode:
		var pulse := 0.72 + 0.28 * sin(t_anim * (6.0 if rescue_needed else 3.2))
		var glow_col := ThemePalette.col("danger_pulse") if rescue_needed else gold_light
		SweetRenderer._draw_rounded_rect(self, bg_rect.grow(5.0), 22.0, glow_col * Color(1, 1, 1, 0.36 * pulse))

	# Wood/parchment card behind Dallah
	var border_col := gold_light if (full or is_pouring_mode) else gold
	var card_bg := wood if is_pouring_mode else parchment
	SweetRenderer._draw_rounded_rect(self, Rect2(bg_rect.position + Vector2(0, 4), bg_rect.size), 18.0, Color(0.14, 0.07, 0.02, 0.25))
	SweetRenderer._draw_rounded_rect(self, bg_rect, 18.0, border_col)
	SweetRenderer._draw_rounded_rect(self, bg_rect.grow(-3.0), 15.0, card_bg)

	var cx := size.x * 0.5
	var base_y := size.y - 44.0
	var bob := sin(t_anim * 4.0) * 2.2 if (full and not reduced) else 0.0

	# Rising warm coffee steam wisps
	if display_charge >= 25.0:
		var steam_strength := clampf((display_charge - 20.0) / 80.0, 0.25, 1.0)
		for i in range(3):
			var ph := fmod(t_anim * 0.75 + float(i) * 0.33, 1.0)
			var sx := cx + 22.0 + sin(ph * TAU + float(i)) * 5.0
			var sy := base_y - 42.0 - ph * 22.0 + bob
			var r := 2.6 + ph * 3.8
			draw_circle(Vector2(sx, sy), r, Color(0.98, 0.94, 0.85, (1.0 - ph) * 0.42 * steam_strength))

	# Ornate Arabic Dallah silhouette
	var dc := Vector2(cx - 2.0, base_y + bob)
	# Curved handle on left
	draw_arc(dc + Vector2(-16, -24), 13.0, PI * 0.45, PI * 1.65, 16, gold_dark, 4.2, true)
	draw_arc(dc + Vector2(-16, -24), 13.0, PI * 0.45, PI * 1.65, 16, gold, 2.4, true)
	# Long graceful curved spout on right
	var spout := PackedVector2Array([
		dc + Vector2(9, -16),
		dc + Vector2(26, -34),
		dc + Vector2(29, -39),
		dc + Vector2(22, -36),
		dc + Vector2(8, -26),
	])
	draw_colored_polygon(spout, gold)

	# Pedestal foot
	var foot := PackedVector2Array([
		dc + Vector2(-12, 0),
		dc + Vector2(12, 0),
		dc + Vector2(8, -6),
		dc + Vector2(-8, -6),
	])
	draw_colored_polygon(foot, gold_dark)

	# Lower belly & waisted neck
	draw_circle(dc + Vector2(0, -16), 16.5, gold_dark)
	draw_circle(dc + Vector2(0, -16), 14.8, gold)
	# Coffee fill gauge clipped visually inside the Dallah belly!
	var fill_frac := clampf(display_charge / 100.0, 0.0, 1.0)
	if fill_frac > 0.02:
		var coffee_col := Color("#4A2511") if not full else Color("#7A3E2B")
		var h_fill := 25.0 * fill_frac
		var fill_y := dc.y - 4.0 - h_fill
		SweetRenderer._draw_rounded_rect(self, Rect2(dc.x - 12.0, fill_y, 24.0, h_fill), 6.0, coffee_col)
		draw_line(Vector2(dc.x - 10.0, fill_y + 1.5), Vector2(dc.x + 10.0, fill_y + 1.5), gold_light, 2.0)

	# Waisted brass neck
	var neck := PackedVector2Array([
		dc + Vector2(-9, -26),
		dc + Vector2(9, -26),
		dc + Vector2(12, -40),
		dc + Vector2(-12, -40),
	])
	draw_colored_polygon(neck, gold)
	# Pointed dome lid + spire finial
	var lid := PackedVector2Array([
		dc + Vector2(-13, -40),
		dc + Vector2(13, -40),
		dc + Vector2(3.5, -51),
		dc + Vector2(0, -58),
		dc + Vector2(-3.5, -51),
	])
	draw_colored_polygon(lid, gold_light)
	# Specular brass shine
	draw_line(dc + Vector2(-5.5, -22), dc + Vector2(-7.5, -11), Color(1.0, 0.96, 0.84, 0.65), 2.3, true)

	# Bottom progress bar (cleanly above the label!)
	var bar_w := size.x - 28.0
	var bar_x := 14.0
	var bar_y := size.y - 38.0
	SweetRenderer._draw_rounded_rect(self, Rect2(bar_x, bar_y, bar_w, 9.0), 4.5, ThemePalette.col("wood_dark") * Color(1, 1, 1, 0.28))
	if fill_frac > 0.01:
		var bar_col := ThemePalette.col("pistachio") if full else gold
		SweetRenderer._draw_rounded_rect(self, Rect2(bar_x, bar_y, bar_w * fill_frac, 9.0), 4.5, bar_col)

	var label := L10n.tr_key("dallah_ready") if full else ("%d%%" % int(round(display_charge)))
	if rescue_needed and full:
		label = L10n.tr_key("dallah_label") + "!"
	var txt_col := ThemePalette.col("text_light") if is_pouring_mode else ThemePalette.col("text_dark")
	draw_string(UIStyle.font_bold(), Vector2(8.0, size.y - 14.0), label, HORIZONTAL_ALIGNMENT_CENTER, size.x - 16.0, 14, txt_col)
