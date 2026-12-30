class_name UIStyle
extends RefCounted

static var _font_display: Font = null
static var _font_bold: Font = null
static var _font_medium: Font = null
static var _font_regular: Font = null

static func font_display() -> Font:
	if _font_display == null:
		_font_display = load("res://assets/fonts/Amiri-Bold.ttf")
	return _font_display

static func font_bold() -> Font:
	if _font_bold == null:
		_font_bold = load("res://assets/fonts/Tajawal-Bold.ttf")
	return _font_bold

static func font_medium() -> Font:
	if _font_medium == null:
		_font_medium = load("res://assets/fonts/Tajawal-Medium.ttf")
	return _font_medium

static func font_regular() -> Font:
	if _font_regular == null:
		_font_regular = load("res://assets/fonts/Tajawal-Regular.ttf")
	return _font_regular

static func make_parchment_panel(radius: int = 22, border_w: int = 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = ThemePalette.col("parchment")
	sb.border_color = ThemePalette.col("gold")
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.18, 0.09, 0.04, 0.28)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 5)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb

static func make_wood_panel(radius: int = 22, border_w: int = 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = ThemePalette.col("wood")
	sb.border_color = ThemePalette.col("gold")
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.12, 0.06, 0.02, 0.38)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 5)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb

static func make_pill_panel(bg: Color, border: Color, radius: int = 16) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb

static func style_button(btn: Button, variant: String = "wood", font_size: int = 26, min_h: int = 62) -> void:
	btn.custom_minimum_size.y = maxf(btn.custom_minimum_size.y, float(min_h))
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", font_bold())
	btn.add_theme_font_size_override("font_size", font_size)

	var bg: Color
	var bg_hover: Color
	var bg_pressed: Color
	var border: Color
	var fg: Color

	match variant:
		"gold":
			bg = ThemePalette.col("gold")
			bg_hover = ThemePalette.col("gold_light")
			bg_pressed = ThemePalette.col("gold_dark")
			border = ThemePalette.col("wood_dark")
			fg = ThemePalette.col("wood_dark")
		"pistachio":
			bg = ThemePalette.col("pistachio")
			bg_hover = ThemePalette.col("pistachio").lightened(0.1)
			bg_pressed = ThemePalette.col("pistachio").darkened(0.15)
			border = ThemePalette.col("gold_light")
			fg = ThemePalette.col("text_light")
		"parchment":
			bg = ThemePalette.col("parchment")
			bg_hover = ThemePalette.col("parchment").lightened(0.05)
			bg_pressed = ThemePalette.col("parchment_dark")
			border = ThemePalette.col("gold")
			fg = ThemePalette.col("text_dark")
		"danger":
			bg = ThemePalette.col("danger_pulse")
			bg_hover = ThemePalette.col("danger_pulse").lightened(0.1)
			bg_pressed = ThemePalette.col("danger_pulse").darkened(0.18)
			border = ThemePalette.col("gold_light")
			fg = ThemePalette.col("text_light")
		_: # "wood"
			bg = ThemePalette.col("wood")
			bg_hover = ThemePalette.col("wood_light")
			bg_pressed = ThemePalette.col("wood_dark")
			border = ThemePalette.col("gold")
			fg = ThemePalette.col("text_light")

	var sb_n := _btn_box(bg, border, 4)
	var sb_h := _btn_box(bg_hover, border.lightened(0.12), 4)
	var sb_p := _btn_box(bg_pressed, border, 2)
	var sb_d := _btn_box(bg.darkened(0.25) * Color(1, 1, 1, 0.55), border * Color(1, 1, 1, 0.45), 1)

	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_p)
	btn.add_theme_stylebox_override("disabled", sb_d)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_pressed_color", fg)
	btn.add_theme_color_override("font_disabled_color", fg * Color(1, 1, 1, 0.92 if variant == "pistachio" else 0.55))

	attach_soft_press(btn)

static func _btn_box(bg: Color, border: Color, shadow_y: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(18)
	sb.shadow_color = Color(0.12, 0.06, 0.02, 0.34)
	sb.shadow_size = 6 if shadow_y > 2 else 2
	sb.shadow_offset = Vector2(0, shadow_y)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

static func attach_soft_press(btn: BaseButton) -> void:
	if btn.has_meta("_soft_press_wired"):
		return
	btn.set_meta("_soft_press_wired", true)
	btn.button_down.connect(func():
		btn.pivot_offset = btn.size * 0.5
		if not GameState.is_reduced_motion():
			var tw := btn.create_tween()
			tw.tween_property(btn, "scale", Vector2(0.95, 0.95), 0.07).set_trans(Tween.TRANS_SINE)
	)
	btn.button_up.connect(func():
		btn.pivot_offset = btn.size * 0.5
		if not GameState.is_reduced_motion():
			var tw := btn.create_tween()
			tw.tween_property(btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			btn.scale = Vector2.ONE
	)
	btn.pressed.connect(func():
		AudioManager.play_ui_tap()
	)
