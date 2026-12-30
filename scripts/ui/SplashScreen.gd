class_name SplashScreen
extends Control

# Animated Splash Screen:
# An ornate hammered brass tray lid (cloche/ghata) smoothly lifts upward,
# revealing the steaming brass sweets tray with all 5 signature sweets and the title.

signal splash_completed()

var _t: float = 0.0
var _lid_lift: float = 0.0 # 0 = closed, 1 = lifted off screen
var _done_emitted: bool = false
var _played_sound: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
	# Allow tapping to skip smoothly once revealed
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _t > 0.35:
			_finish()

func _process(delta: float) -> void:
	if not visible or _done_emitted:
		return
	_t += delta
	if not _played_sound and _t >= 0.25:
		_played_sound = true
		AudioManager.play_sfx("lid_lift", 1.0, -2.0)

	if GameState.is_reduced_motion():
		_lid_lift = clampf((_t - 0.1) / 0.6, 0.0, 1.0)
	else:
		var u := clampf((_t - 0.25) / 1.25, 0.0, 1.0)
		_lid_lift = 1.0 - pow(1.0 - u, 3.0)

	queue_redraw()
	if _t >= 2.25:
		_finish()

func _finish() -> void:
	if _done_emitted:
		return
	_done_emitted = true
	emit_signal("splash_completed")

func _draw() -> void:
	var sz := size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return

	var cream := ThemePalette.col("bg_top")
	var cream_bot := ThemePalette.col("bg_bottom")
	var wood := ThemePalette.col("wood")
	var wood_dark := ThemePalette.col("wood_dark")
	var gold := ThemePalette.col("gold")
	var gold_light := ThemePalette.col("gold_light")
	var gold_dark := ThemePalette.col("gold_dark")

	# Warm parchment background
	draw_rect(Rect2(Vector2.ZERO, sz), cream)
	draw_rect(Rect2(0, sz.y * 0.55, sz.x, sz.y * 0.45), cream_bot * Color(1, 1, 1, 0.5))

	var cx := sz.x * 0.5
	var tray_cy := sz.y * 0.56

	# 1. Brass sweets tray base revealed underneath the lid
	var tray_rx := 230.0
	var tray_ry := 105.0
	_draw_ellipse(Vector2(cx, tray_cy + 16.0), tray_rx + 14.0, tray_ry + 8.0, Color(0.16, 0.08, 0.03, 0.30))
	_draw_ellipse(Vector2(cx, tray_cy), tray_rx, tray_ry, gold_dark)
	_draw_ellipse(Vector2(cx, tray_cy - 5.0), tray_rx * 0.94, tray_ry * 0.90, gold)
	_draw_ellipse(Vector2(cx, tray_cy - 7.0), tray_rx * 0.84, tray_ry * 0.78, wood)

	# 2. All 5 signature Arabic sweets arranged beautifully on the tray!
	var sweet_spots := [
		[SweetTypes.Type.BAKLAVA, Vector2(cx - 105, tray_cy - 22)],
		[SweetTypes.Type.KUNAFA, Vector2(cx + 105, tray_cy - 22)],
		[SweetTypes.Type.MAAMOUL, Vector2(cx - 56, tray_cy + 20)],
		[SweetTypes.Type.ROSE_DELIGHT, Vector2(cx + 56, tray_cy + 20)],
		[SweetTypes.Type.LUQAIMAT, Vector2(cx, tray_cy - 34)],
	]
	for sp in sweet_spots:
		var p: Vector2 = sp[1]
		SweetRenderer.draw_sweet(self, int(sp[0]), Rect2(p - Vector2(36, 36), Vector2(72, 72)), 1.0, false, false, _t)

	# Soft rising warm aroma wisps once lid starts lifting
	if _lid_lift > 0.15:
		for i in range(4):
			var ph := fmod(_t * 0.8 + float(i) * 0.25, 1.0)
			var sx := cx + (float(i) - 1.5) * 44.0 + sin(ph * TAU) * 10.0
			var sy := tray_cy - 50.0 - ph * 110.0
			draw_circle(Vector2(sx, sy), 6.0 + ph * 10.0, Color(1.0, 0.96, 0.88, (1.0 - ph) * 0.35 * _lid_lift))

	# 3. Lifting Ornate Domed Brass Tray Lid!
	var lid_y := tray_cy - 18.0 - _lid_lift * 540.0
	var lid_alpha := clampf(1.0 - maxf(0.0, (_lid_lift - 0.65) / 0.35), 0.0, 1.0)
	if lid_alpha > 0.01:
		var dome_pts := PackedVector2Array()
		var segs := 28
		var dome_rx := tray_rx * 0.94
		var dome_h := 165.0
		for i in range(segs + 1):
			var ang := PI + PI * float(i) / float(segs)
			dome_pts.append(Vector2(cx + cos(ang) * dome_rx, lid_y + sin(ang) * dome_h))
		draw_colored_polygon(dome_pts, gold * Color(1, 1, 1, lid_alpha))
		# Specular brass dome shine band
		var shine_pts := PackedVector2Array([
			Vector2(cx - dome_rx * 0.48, lid_y - 12.0),
			Vector2(cx - dome_rx * 0.22, lid_y - 12.0),
			Vector2(cx - dome_rx * 0.08, lid_y - dome_h * 0.94),
			Vector2(cx - dome_rx * 0.26, lid_y - dome_h * 0.88),
		])
		draw_colored_polygon(shine_pts, gold_light * Color(1, 1, 1, 0.45 * lid_alpha))
		# Rim & top finial knob
		_draw_ellipse(Vector2(cx, lid_y), dome_rx, 24.0, gold_dark * Color(1, 1, 1, lid_alpha))
		_draw_ellipse(Vector2(cx, lid_y - 4.0), dome_rx * 0.96, 18.0, gold_light * Color(1, 1, 1, lid_alpha))
		draw_circle(Vector2(cx, lid_y - dome_h - 16.0), 18.0, gold_dark * Color(1, 1, 1, lid_alpha))
		draw_circle(Vector2(cx, lid_y - dome_h - 18.0), 14.0, gold_light * Color(1, 1, 1, lid_alpha))

	# 4. Calligraphic Title emerging smoothly as the lid rises
	var title_a := clampf(_lid_lift * 1.4, 0.0, 1.0)
	var ty := sz.y * 0.27
	draw_string_outline(UIStyle.font_display(), Vector2(0, ty), "صينية الحلا", HORIZONTAL_ALIGNMENT_CENTER, sz.x, 76, 8, Color(wood_dark, 0.25 * title_a))
	draw_string(UIStyle.font_display(), Vector2(0, ty), "صينية الحلا", HORIZONTAL_ALIGNMENT_CENTER, sz.x, 76, Color(wood_dark, title_a))
	draw_string(UIStyle.font_bold(), Vector2(0, ty + 54.0), "SWEETS TRAY", HORIZONTAL_ALIGNMENT_CENTER, sz.x, 30, Color(gold_dark, title_a))
	draw_string(UIStyle.font_medium(), Vector2(0, sz.y * 0.84), L10n.tr_key("tap_to_start"), HORIZONTAL_ALIGNMENT_CENTER, sz.x, 22, Color(ThemePalette.col("text_muted"), title_a))

func _draw_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var n := 32
	for i in range(n):
		var ang := TAU * float(i) / float(n)
		pts.append(center + Vector2(cos(ang) * rx, sin(ang) * ry))
	draw_colored_polygon(pts, col)
