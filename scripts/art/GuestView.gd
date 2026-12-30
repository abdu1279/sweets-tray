class_name GuestView
extends Control

# Illustrated Arab hospitality guest sitting above the brass tray with:
# - Blinking eyes & expressive happy celebration animation
# - Small serving plate where cleared sweets land
# - Speech bubble displaying current order, sweet icon, progress, and coin reward

var _order: GuestSystem.GuestOrder = null
var _custom_title: String = ""
var _custom_progress_text: String = ""
var _custom_sweet: int = SweetTypes.Type.NONE
var _custom_reward: int = 0

var _t: float = 0.0
var _blink_timer: float = 2.8
var _is_blinking: bool = false
var _happy_timer: float = 0.0
var _plate_bounce: float = 0.0
var _served_sweets_on_plate: Array[int] = []

func _ready() -> void:
	custom_minimum_size = Vector2(470, 124)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	L10n.language_changed.connect(func(_l): queue_redraw())
	ThemePalette.theme_changed.connect(func(_t_id): queue_redraw())

func set_guest_order(order: GuestSystem.GuestOrder) -> void:
	_order = order
	_custom_title = ""
	_custom_progress_text = ""
	_served_sweets_on_plate.clear()
	queue_redraw()

func set_custom_goal(guest_idx: int, desc: String, sweet_type: int, coin_reward: int) -> void:
	_order = GuestSystem.GuestOrder.new()
	_order.guest_index = guest_idx
	_custom_title = desc
	_custom_sweet = sweet_type
	_custom_reward = coin_reward
	queue_redraw()

func trigger_happy_reaction(coins_won: int = 0) -> void:
	_happy_timer = 1.65
	if coins_won > 0:
		_custom_progress_text = L10n.tr_key("guest_happy") % coins_won
	queue_redraw()

func receive_sweet_on_plate(sweet_type: int) -> void:
	if _served_sweets_on_plate.size() >= 4:
		_served_sweets_on_plate.pop_front()
	_served_sweets_on_plate.append(sweet_type)
	_plate_bounce = 1.0
	queue_redraw()

func get_plate_global_center() -> Vector2:
	var rtl := L10n.is_rtl()
	var px := size.x - 122.0 if rtl else 122.0
	return global_position + Vector2(px, size.y * 0.72)

func _process(delta: float) -> void:
	_t += delta
	if _happy_timer > 0.0:
		_happy_timer = maxf(0.0, _happy_timer - delta)
		if _happy_timer == 0.0:
			_custom_progress_text = ""
	if _plate_bounce > 0.0:
		_plate_bounce = maxf(0.0, _plate_bounce - delta * 4.5)

	_blink_timer -= delta
	if _blink_timer <= 0.0:
		if _is_blinking:
			_is_blinking = false
			_blink_timer = randf_range(2.6, 5.2)
		else:
			_is_blinking = true
			_blink_timer = 0.14
	queue_redraw()

func _draw() -> void:
	if _order == null:
		return

	var rtl := L10n.is_rtl()
	var reduced := GameState.is_reduced_motion()
	var guest := _order.get_guest()
	var parchment := ThemePalette.col("parchment")
	var gold := ThemePalette.col("gold")
	var wood := ThemePalette.col("wood")
	var text_dark := ThemePalette.col("text_dark")
	var text_muted := ThemePalette.col("text_muted")

	# Avatar & serving plate positions flip nicely for RTL / LTR
	var avatar_cx := size.x - 56.0 if rtl else 56.0
	var avatar_cy := size.y * 0.54
	var bounce_y := 0.0
	if not reduced:
		if _happy_timer > 0.0:
			bounce_y = -absf(sin(_happy_timer * 10.0)) * 9.0
		else:
			bounce_y = sin(_t * 1.8) * 1.6

	# 1. Guest portrait medallion
	var ac := Vector2(avatar_cx, avatar_cy + bounce_y)
	draw_circle(ac + Vector2(0, 4), 46.0, Color(0.12, 0.06, 0.02, 0.28))
	draw_circle(ac, 46.0, gold)
	draw_circle(ac, 42.0, ThemePalette.col("parchment_dark"))
	_draw_guest_character(ac, guest, _happy_timer > 0.0, _is_blinking)

	# Happy floating sparkles around guest
	if _happy_timer > 0.0 and not reduced:
		for i in range(4):
			var ang := -PI * 0.85 + float(i) * 0.58 + sin(_t * 4.0) * 0.1
			var sp := ac + Vector2(cos(ang), sin(ang)) * 52.0
			SweetRenderer._draw_star4(self, sp, 7.0, ThemePalette.col("gold_light"))

	# 2. Small brass serving plate right beside the guest
	var plate_cx := size.x - 122.0 if rtl else 122.0
	var plate_cy := size.y * 0.74 - _plate_bounce * 5.0
	draw_circle(Vector2(plate_cx, plate_cy + 4.0), 23.0, Color(0, 0, 0, 0.22))
	draw_circle(Vector2(plate_cx, plate_cy), 22.0, gold)
	draw_circle(Vector2(plate_cx, plate_cy), 18.0, parchment)
	for i in range(_served_sweets_on_plate.size()):
		var off := Vector2((float(i % 2) - 0.5) * 11.0, (float(int(i / 2)) - 0.5) * 9.0)
		SweetRenderer.draw_sweet(self, _served_sweets_on_plate[i], Rect2(Vector2(plate_cx, plate_cy) + off - Vector2(8, 8), Vector2(16, 16)), 1.0, false, false, _t)

	# 3. Parchment speech bubble for Guest Order
	var bx := 6.0 if rtl else 150.0
	var bw := size.x - 156.0
	var bubble := Rect2(bx, 10.0, bw, size.y - 20.0)
	SweetRenderer._draw_rounded_rect(self, Rect2(bubble.position + Vector2(0, 4), bubble.size), 18.0, Color(0.14, 0.07, 0.02, 0.24))
	SweetRenderer._draw_rounded_rect(self, bubble, 18.0, gold)
	SweetRenderer._draw_rounded_rect(self, bubble.grow(-3.0), 15.0, parchment)

	# Speech pointer triangle toward guest
	var tip_x := bubble.end.x + 12.0 if rtl else bubble.position.x - 12.0
	var base_x := bubble.end.x - 2.0 if rtl else bubble.position.x + 2.0
	var tri := PackedVector2Array([
		Vector2(base_x, bubble.position.y + 26.0),
		Vector2(tip_x, bubble.position.y + 38.0),
		Vector2(base_x, bubble.position.y + 48.0),
	])
	draw_colored_polygon(tri, parchment)

	# Guest name + order text inside bubble
	var lang := L10n.lang
	var gname: String = guest["name_ar"] if lang == "ar" else guest["name_en"]
	var desc := _custom_title if not _custom_title.is_empty() else _order.get_description(lang)
	if not _custom_progress_text.is_empty():
		desc = _custom_progress_text

	var show_sweet := _custom_sweet if not _custom_title.is_empty() else (
		_order.sweet_type if _order.order_type == "sweet_lines" else SweetTypes.Type.NONE
	)

	var pad_x := 14.0
	var icon_space := 48.0 if show_sweet != SweetTypes.Type.NONE else 0.0
	if show_sweet != SweetTypes.Type.NONE:
		var ix := (bubble.end.x - pad_x - 40.0) if rtl else (bubble.position.x + pad_x)
		SweetRenderer.draw_sweet(self, show_sweet, Rect2(ix, bubble.position.y + 30.0, 40.0, 40.0), 1.0, false, GameState.is_colorblind(), _t)

	var tx := (bubble.position.x + pad_x) if rtl else (bubble.position.x + pad_x + icon_space)
	var tw := bubble.size.x - pad_x * 2.0 - icon_space
	var align := HORIZONTAL_ALIGNMENT_RIGHT if rtl else HORIZONTAL_ALIGNMENT_LEFT

	var font_b := UIStyle.font_bold()
	var font_m := UIStyle.font_medium()
	draw_string(font_m, Vector2(tx, bubble.position.y + 26.0), gname, align, tw, 17, text_muted)
	draw_string(font_b, Vector2(tx, bubble.position.y + 54.0), desc, align, tw, 21, text_dark)

	# Bottom progress bar & coin reward pill (for regular guest orders)
	var reward := _custom_reward if not _custom_title.is_empty() else _order.coin_reward
	if _custom_title.is_empty():
		var prog_str := "%d / %d" % [_order.progress, _order.target]
		var bar_w := minf(tw * 0.56, 130.0)
		var bar_x := (tx + tw - bar_w) if rtl else tx
		var bar_y := bubble.end.y - 22.0
		SweetRenderer._draw_rounded_rect(self, Rect2(bar_x, bar_y, bar_w, 12.0), 6.0, ThemePalette.col("parchment_dark"))
		var frac := clampf(float(_order.progress) / float(maxi(1, _order.target)), 0.0, 1.0)
		if frac > 0.01:
			SweetRenderer._draw_rounded_rect(self, Rect2(bar_x, bar_y, bar_w * frac, 12.0), 6.0, ThemePalette.col("pistachio"))
		var num_x := (bar_x - 46.0) if rtl else (bar_x + bar_w + 8.0)
		draw_string(font_b, Vector2(num_x, bar_y + 11.0), prog_str, HORIZONTAL_ALIGNMENT_LEFT, 44.0, 16, wood)

	# Coin reward badge
	if reward > 0:
		var rx := (bubble.position.x + 12.0) if rtl else (bubble.end.x - 66.0)
		var ry := bubble.position.y + 10.0
		SweetRenderer._draw_rounded_rect(self, Rect2(rx, ry, 54.0, 22.0), 11.0, gold * Color(1, 1, 1, 0.22))
		draw_circle(Vector2(rx + 12.0, ry + 11.0), 6.5, gold)
		draw_string(font_b, Vector2(rx + 21.0, ry + 17.0), "+%d" % reward, HORIZONTAL_ALIGNMENT_LEFT, 32.0, 15, wood)

func _draw_guest_character(c: Vector2, guest: Dictionary, happy: bool, blinking: bool) -> void:
	var skin: Color = guest["skin"]
	var garb: Color = guest["garb"]
	var head: Color = guest["headwear"]
	var style: String = guest["style"]

	# Shoulders / robe curved neatly inside the circular r=42 medallion
	var sh_pts := PackedVector2Array()
	var sh_r := 39.5
	for i in range(17):
		var ang := lerpf(0.22 * PI, 0.78 * PI, float(i) / 16.0)
		sh_pts.append(c + Vector2(cos(ang) * sh_r, sin(ang) * sh_r))
	sh_pts.append(c + Vector2(-18.0, 16.0))
	sh_pts.append(c + Vector2(18.0, 16.0))
	draw_colored_polygon(sh_pts, garb)

	# Headwear draped behind head (neatly inside medallion)
	if style == "ghutra":
		draw_circle(c + Vector2(0, -3), 24.5, head)
		draw_rect(Rect2(c.x - 21, c.y - 2, 42, 22), head)
	elif style in ["shayla", "elder_shayla"]:
		draw_circle(c + Vector2(0, -3), 24.5, garb.darkened(0.1))
		draw_arc(c + Vector2(0, -4), 21.5, PI * 0.9, TAU + 0.3, 20, head, 3.8, true)

	# Face
	var fc := c + Vector2(0, -2)
	draw_circle(fc, 17.5, skin)
	# Warm rosy cheeks when happy
	if happy:
		draw_circle(fc + Vector2(-9, 4), 3.8, Color("#D9738B", 0.45))
		draw_circle(fc + Vector2(9, 4), 3.8, Color("#D9738B", 0.45))

	# Ghutra agal headband or hair
	if style == "ghutra":
		draw_line(Vector2(fc.x - 16, fc.y - 13), Vector2(fc.x + 16, fc.y - 13), Color("#2B211A"), 5.0, true)
		draw_line(Vector2(fc.x - 14, fc.y - 9), Vector2(fc.x + 14, fc.y - 9), Color("#2B211A"), 3.2, true)
	elif style == "young":
		draw_arc(fc + Vector2(0, -4), 17.0, PI * 1.05, TAU - 0.05, 16, head, 6.5, true)

	# Eyes (happy arcs, blinking lines, or warm dark eyes with glint)
	var eye_col := Color("#2B1A10")
	for sx in [-6.2, 6.2]:
		var ep := fc + Vector2(sx, -1.0)
		if happy:
			draw_arc(ep + Vector2(0, 2.0), 4.0, PI * 1.1, TAU - 0.1, 10, eye_col, 2.4, true)
		elif blinking:
			draw_line(ep + Vector2(-3.5, 0), ep + Vector2(3.5, 0), eye_col, 2.2, true)
		else:
			draw_circle(ep, 2.7, eye_col)
			draw_circle(ep + Vector2(-0.9, -0.9), 1.0, Color.WHITE)

	# Beard for Abu Faisal
	if bool(guest.get("beard", false)):
		draw_arc(fc + Vector2(0, 5), 12.5, 0.15, PI - 0.15, 16, Color("#564336"), 5.0, true)

	# Warm smile
	if happy:
		draw_arc(fc + Vector2(0, 5), 6.8, 0.15, PI - 0.15, 12, Color("#7A3E2B"), 2.6, true)
	else:
		draw_arc(fc + Vector2(0, 5), 5.0, 0.25, PI - 0.25, 10, Color("#7A3E2B"), 2.2, true)
