class_name MajlisScene
extends Control

# Animated traditional Arabic Majlis living room shown behind the Main Menu and in the Majlis decorator.
# Adapts live to equipped theme (Morning Majlis, Desert Sunset, Ramadan Night, Eid)
# and equipped decor (Carpets, Lanterns, Cups, Cushions).

var _t: float = 0.0
var show_floor_furniture: bool = true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ThemePalette.theme_changed.connect(func(_id): queue_redraw())
	GameState.majlis_changed.connect(func(): queue_redraw())

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var sz := size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return

	var reduced := GameState.is_reduced_motion()
	var t_anim := 0.0 if reduced else _t

	var wall := ThemePalette.col("wall")
	var wall_arch := ThemePalette.col("wall_arch")
	var wood := ThemePalette.col("wood")
	var wood_dark := ThemePalette.col("wood_dark")
	var gold := ThemePalette.col("gold")
	var gold_light := ThemePalette.col("gold_light")
	var sky_top := ThemePalette.col("window_sky_top")
	var sky_bot := ThemePalette.col("window_sky_bottom")

	# 1. Warm room wall backdrop with subtle vertical gradient bands
	draw_rect(Rect2(Vector2.ZERO, sz), wall)
	draw_rect(Rect2(Vector2(0, 0), Vector2(sz.x, sz.y * 0.25)), wall.darkened(0.06))

	# Subtle geometric Islamic wall wainscoting diamonds
	var pattern_col := wall_arch * Color(1, 1, 1, 0.35)
	var step := 64.0
	for gx in range(-1, int(sz.x / step) + 2):
		for gy in range(0, int(sz.y * 0.62 / step) + 1):
			var cx := gx * step + (step * 0.5 if gy % 2 == 1 else 0.0)
			var cy := gy * step + 28.0
			var d := 14.0
			var pts := PackedVector2Array([
				Vector2(cx, cy - d), Vector2(cx + d, cy), Vector2(cx, cy + d), Vector2(cx - d, cy), Vector2(cx, cy - d)
			])
			draw_polyline(pts, pattern_col, 1.5, true)

	# 2. Central pointed-arch Majlis window
	var win_w := minf(sz.x * 0.50, 355.0)
	var win_h := minf(sz.y * 0.23, 290.0)
	var win_cx := sz.x * 0.5
	var win_top := sz.y * 0.165 if show_floor_furniture else sz.y * 0.08
	var win_bot := win_top + win_h
	_draw_pointed_arch(Vector2(win_cx, win_top), win_w + 24.0, win_h + 16.0, wall_arch)
	_draw_pointed_arch(Vector2(win_cx, win_top + 8.0), win_w + 10.0, win_h + 8.0, wood)
	_draw_pointed_arch(Vector2(win_cx, win_top + 13.0), win_w, win_h, sky_top)

	# Lower sky band & distant desert dunes inside window
	var lower_sky := Rect2(win_cx - win_w * 0.48, win_top + win_h * 0.48, win_w * 0.96, win_h * 0.52)
	draw_rect(lower_sky, sky_bot * Color(1, 1, 1, 0.72))

	# Stars & golden crescent moon in Ramadan Night; warm sun in Desert Sunset / Morning
	if ThemePalette.is_night():
		var star_coords := [
			Vector2(-0.28, 0.27), Vector2(0.24, 0.22), Vector2(-0.12, 0.40),
			Vector2(0.31, 0.39), Vector2(0.05, 0.21), Vector2(-0.32, 0.46),
		]
		for idx in range(star_coords.size()):
			var sp := Vector2(win_cx + star_coords[idx].x * win_w, win_top + star_coords[idx].y * win_h)
			var tw := 0.65 + 0.35 * sin(t_anim * 2.2 + float(idx) * 1.4)
			draw_circle(sp, 2.8 * tw, Color(1.0, 0.95, 0.76, 0.85 * tw))
		# Golden crescent moon
		var mc := Vector2(win_cx + win_w * 0.14, win_top + win_h * 0.32)
		draw_circle(mc, 23.0, gold_light)
		draw_circle(mc + Vector2(8.0, -4.5), 19.5, sky_top)
	else:
		# Warm sun glow
		var sc := Vector2(win_cx + win_w * 0.16, win_top + win_h * 0.35)
		var sun_col := Color("#F3B462") if ThemePalette.current_theme_id == "desert_sunset" else Color("#F8E5A8")
		draw_circle(sc, 34.0, sun_col * Color(1, 1, 1, 0.35))
		draw_circle(sc, 21.0, sun_col * Color(1, 1, 1, 0.88))

	# Gentle rolling desert dunes silhouette inside window
	var dune_col := Color("#9A5334") if ThemePalette.current_theme_id == "desert_sunset" else (
		Color("#1B2D48") if ThemePalette.is_night() else Color("#C8A878")
	)
	var dune_pts := PackedVector2Array([
		Vector2(win_cx - win_w * 0.5, win_bot),
		Vector2(win_cx - win_w * 0.5, win_bot - 42.0),
		Vector2(win_cx - win_w * 0.18, win_bot - 64.0),
		Vector2(win_cx + win_w * 0.12, win_bot - 46.0),
		Vector2(win_cx + win_w * 0.34, win_bot - 60.0),
		Vector2(win_cx + win_w * 0.5, win_bot - 38.0),
		Vector2(win_cx + win_w * 0.5, win_bot),
	])
	draw_colored_polygon(dune_pts, dune_col)

	# Mashrabiya wooden window lattice bars
	draw_line(Vector2(win_cx, win_top + 16.0), Vector2(win_cx, win_bot), wood, 4.5)
	draw_line(Vector2(win_cx - win_w * 0.48, win_top + win_h * 0.58), Vector2(win_cx + win_w * 0.48, win_top + win_h * 0.58), wood, 4.5)
	# Window sill
	draw_rect(Rect2(win_cx - win_w * 0.54, win_bot - 4.0, win_w * 1.08, 14.0), wood_dark)
	draw_rect(Rect2(win_cx - win_w * 0.52, win_bot - 4.0, win_w * 1.04, 4.5), gold)

	# 3. Eid festive bunting garlands if Eid theme is active
	if ThemePalette.has_bunting():
		_draw_eid_bunting(sz, t_anim)

	# 4. Swaying Hanging Brass Lanterns (clearly visible beside the arched window!)
	var lantern_id := GameState.get_equipped_decor("lanterns")
	var lantern_item := MajlisCatalog.get_item("lanterns", lantern_id)
	var side_cord := 268.0 if show_floor_furniture else 128.0
	_draw_hanging_lantern(Vector2(sz.x * 0.13, 0.0), side_cord, t_anim, 0.0, lantern_item)
	_draw_hanging_lantern(Vector2(sz.x * 0.87, 0.0), side_cord - 16.0, t_anim, 1.3, lantern_item)
	if lantern_id in ["crescent_ramadan", "eid_jeweled"]:
		_draw_hanging_lantern(Vector2(sz.x * 0.50, 0.0), 215.0 if show_floor_furniture else 82.0, t_anim, 0.7, lantern_item)

	if not show_floor_furniture:
		return

	# 5. Wooden floor & patterned Majlis Carpet clearly visible in the showcase stage!
	var floor_y := sz.y * 0.475
	draw_rect(Rect2(0, floor_y, sz.x, sz.y - floor_y), wood_dark)
	draw_line(Vector2(0, floor_y), Vector2(sz.x, floor_y), gold, 3.0)

	var carpet_id := GameState.get_equipped_decor("carpets")
	var carpet_item := MajlisCatalog.get_item("carpets", carpet_id)
	_draw_carpet(sz, floor_y, carpet_item)

	# 6. Floor Majlis Cushions (equipped style!)
	var cushion_id := GameState.get_equipped_decor("cushions")
	var cushion_item := MajlisCatalog.get_item("cushions", cushion_id)
	_draw_cushions(sz, floor_y, cushion_item)

	# 7. Low Carved Coffee Table with Dallah & Finjan Cups (equipped style!)
	var cups_id := GameState.get_equipped_decor("cups")
	var cups_item := MajlisCatalog.get_item("cups", cups_id)
	_draw_coffee_table_and_cups(sz, floor_y, cups_item, t_anim)

func _draw_pointed_arch(top_center: Vector2, w: float, h: float, col: Color) -> void:
	var half := w * 0.5
	var shoulder_y := top_center.y + h * 0.42
	var bot_y := top_center.y + h
	var pts := PackedVector2Array()
	pts.append(Vector2(top_center.x - half, bot_y))
	pts.append(Vector2(top_center.x - half, shoulder_y))
	# Left curved arch up to point
	for i in range(1, 9):
		var t := float(i) / 8.0
		var x := lerpf(top_center.x - half, top_center.x, t)
		var y := lerpf(shoulder_y, top_center.y, sin(t * PI * 0.5))
		pts.append(Vector2(x, y))
	# Right curved arch down to shoulder
	for i in range(1, 9):
		var t := float(i) / 8.0
		var x := lerpf(top_center.x, top_center.x + half, t)
		var y := lerpf(top_center.y, shoulder_y, 1.0 - cos(t * PI * 0.5))
		pts.append(Vector2(x, y))
	pts.append(Vector2(top_center.x + half, bot_y))
	draw_colored_polygon(pts, col)

func _draw_eid_bunting(sz: Vector2, t_anim: float) -> void:
	var rope_y := 52.0
	var colors := [Color("#C9973B"), Color("#8DA05A"), Color("#D9738B"), Color("#F5E9D3")]
	var segs := 10
	var prev := Vector2(0, rope_y)
	for i in range(1, segs + 1):
		var fx := float(i) / float(segs)
		var sag := sin(fx * PI) * 44.0 + sin(t_anim * 1.4 + fx * 3.0) * 3.0
		var cur := Vector2(fx * sz.x, rope_y + sag)
		draw_line(prev, cur, Color("#8C631E"), 2.5, true)
		var mid := (prev + cur) * 0.5
		var flag := PackedVector2Array([
			prev.lerp(cur, 0.15),
			prev.lerp(cur, 0.85),
			mid + Vector2(0, 26.0),
		])
		draw_colored_polygon(flag, colors[i % colors.size()])
		prev = cur

func _draw_hanging_lantern(anchor: Vector2, cord_len: float, t_anim: float, phase: float, item: Dictionary) -> void:
	var sway := sin(t_anim * 1.35 + phase) * 0.065
	var dir := Vector2(sin(sway), cos(sway))
	var tip := anchor + dir * cord_len
	var body_col: Color = item.get("body", Color("#C9973B"))
	var glow_col: Color = item.get("glow", Color("#F3CA6B"))
	var lid := String(item.get("id", "brass_simple"))

	# Brass hanging chain
	draw_line(anchor, tip, body_col.darkened(0.25), 3.0, true)

	# Warm lantern ambient light halo (stronger at night)
	var glow_alpha := 0.28 if ThemePalette.is_night() else 0.14
	var pulse := 0.92 + 0.08 * sin(t_anim * 3.0 + phase)
	var lantern_center := tip + dir * 32.0
	draw_circle(lantern_center, 66.0 * pulse, glow_col * Color(1, 1, 1, glow_alpha * 0.55))
	draw_circle(lantern_center, 38.0 * pulse, glow_col * Color(1, 1, 1, glow_alpha))

	# Lantern dome cap
	var cap := PackedVector2Array([
		tip + Vector2(0, -4),
		tip + Vector2(18, 14),
		tip + Vector2(-18, 14),
	])
	draw_colored_polygon(cap, body_col)

	# Lantern glowing glass body
	var body_rect := Rect2(tip.x - 15.0, tip.y + 14.0, 30.0, 36.0)
	draw_rect(body_rect, body_col.darkened(0.18))
	draw_rect(body_rect.grow(-4.0), glow_col * Color(1, 1, 1, 0.92))
	# Pierced brass filigree bars
	draw_line(Vector2(tip.x, tip.y + 14.0), Vector2(tip.x, tip.y + 50.0), body_col, 2.5)
	if lid == "starlight_pierced" or lid == "eid_jeweled":
		draw_line(Vector2(tip.x - 11.0, tip.y + 32.0), Vector2(tip.x + 11.0, tip.y + 32.0), body_col, 2.0)
	if lid == "crescent_ramadan":
		draw_circle(Vector2(tip.x, tip.y + 32.0), 7.5, body_col)
		draw_circle(Vector2(tip.x + 3.0, tip.y + 30.0), 6.0, glow_col)

	# Lantern base finial
	var base := PackedVector2Array([
		tip + Vector2(-18, 50),
		tip + Vector2(18, 50),
		tip + Vector2(0, 62),
	])
	draw_colored_polygon(base, body_col)

func _draw_carpet(sz: Vector2, floor_y: float, item: Dictionary) -> void:
	var pri: Color = item.get("primary", Color("#8B3E2F"))
	var acc: Color = item.get("accent", Color("#D9A441"))
	var margin_top := 56.0
	var margin_bot := 20.0
	var top_y := floor_y + 18.0
	var bot_y := minf(sz.y - 12.0, floor_y + 215.0)
	var trap := PackedVector2Array([
		Vector2(margin_top, top_y),
		Vector2(sz.x - margin_top, top_y),
		Vector2(sz.x - margin_bot, bot_y),
		Vector2(margin_bot, bot_y),
	])
	draw_colored_polygon(trap, pri)

	# Woven gold/cream inner border
	var inner := PackedVector2Array([
		Vector2(margin_top + 22.0, top_y + 12.0),
		Vector2(sz.x - margin_top - 22.0, top_y + 12.0),
		Vector2(sz.x - margin_bot - 26.0, bot_y - 14.0),
		Vector2(margin_bot + 26.0, bot_y - 14.0),
		Vector2(margin_top + 22.0, top_y + 12.0),
	])
	draw_polyline(inner, acc, 4.0, true)

	# Traditional central diamond medallions
	var mid_y := lerpf(top_y, bot_y, 0.56)
	for dx: float in [-140.0, 0.0, 140.0]:
		var cx: float = sz.x * 0.5 + dx
		var dm := PackedVector2Array([
			Vector2(cx, mid_y - 26.0),
			Vector2(cx + 42.0, mid_y),
			Vector2(cx, mid_y + 26.0),
			Vector2(cx - 42.0, mid_y),
		])
		draw_colored_polygon(dm, acc * Color(1, 1, 1, 0.78))
		var dm_in := PackedVector2Array([
			Vector2(cx, mid_y - 12.0),
			Vector2(cx + 20.0, mid_y),
			Vector2(cx, mid_y + 12.0),
			Vector2(cx - 20.0, mid_y),
		])
		draw_colored_polygon(dm_in, pri.darkened(0.15))

func _draw_cushions(sz: Vector2, floor_y: float, item: Dictionary) -> void:
	var ccol: Color = item.get("color", Color("#E8D6B7"))
	var scol: Color = item.get("stripe", Color("#A96B3D"))
	# Left & right traditional floor majlis backrests + bolsters
	var left_rect := Rect2(14.0, floor_y - 52.0, 136.0, 82.0)
	var right_rect := Rect2(sz.x - 150.0, floor_y - 52.0, 136.0, 82.0)
	for r in [left_rect, right_rect]:
		SweetRenderer._draw_rounded_rect(self, Rect2(r.position + Vector2(0, 6), r.size), 18.0, Color(0, 0, 0, 0.28))
		SweetRenderer._draw_rounded_rect(self, r, 18.0, ccol)
		# Woven stripe bands
		draw_rect(Rect2(r.position.x + 14.0, r.position.y + 18.0, r.size.x - 28.0, 10.0), scol)
		draw_rect(Rect2(r.position.x + 14.0, r.position.y + 44.0, r.size.x - 28.0, 10.0), scol)
		# Gold corner tassels
		draw_circle(r.position + Vector2(8, 12), 5.0, ThemePalette.col("gold"))
		draw_circle(Vector2(r.end.x - 8, r.position.y + 12), 5.0, ThemePalette.col("gold"))

func _draw_coffee_table_and_cups(sz: Vector2, floor_y: float, item: Dictionary, t_anim: float) -> void:
	var cx := sz.x * 0.5
	var ty := floor_y + 20.0
	var wood := ThemePalette.col("wood")
	var wood_dark := ThemePalette.col("wood_dark")
	var gold := ThemePalette.col("gold")
	var cup_col: Color = item.get("color", Color("#F5E9D3"))
	var trim_col: Color = item.get("trim", Color("#C9973B"))

	# Carved low table legs & tabletop
	draw_rect(Rect2(cx - 88.0, ty + 14.0, 14.0, 34.0), wood_dark)
	draw_rect(Rect2(cx + 74.0, ty + 14.0, 14.0, 34.0), wood_dark)
	SweetRenderer._draw_rounded_rect(self, Rect2(cx - 108.0, ty, 216.0, 20.0), 8.0, wood)
	draw_line(Vector2(cx - 100.0, ty + 4.0), Vector2(cx + 100.0, ty + 4.0), gold, 3.0)

	# Miniature brass dallah on table
	var dx := cx - 26.0
	var dy := ty - 2.0
	draw_circle(Vector2(dx, dy - 16.0), 15.0, gold)
	draw_rect(Rect2(dx - 7.0, dy - 38.0, 14.0, 20.0), gold.darkened(0.1))
	var lid := PackedVector2Array([Vector2(dx - 9, dy - 38), Vector2(dx + 9, dy - 38), Vector2(dx, dy - 52)])
	draw_colored_polygon(lid, gold.lightened(0.1))
	draw_line(Vector2(dx + 10, dy - 22), Vector2(dx + 24, dy - 35), gold, 4.0, true)

	# Gentle rising steam from dallah
	for i in range(3):
		var ph := fmod(t_anim * 0.55 + float(i) * 0.33, 1.0)
		var sx := dx + 24.0 + sin(ph * TAU + float(i)) * 5.0
		var sy := dy - 40.0 - ph * 34.0
		draw_circle(Vector2(sx, sy), 3.5 + ph * 4.5, Color(1.0, 0.97, 0.90, (1.0 - ph) * 0.35))

	# Two Arabic finjan coffee cups on table
	for cup_x in [cx + 22.0, cx + 52.0]:
		var cup := PackedVector2Array([
			Vector2(cup_x - 10.0, dy - 16.0),
			Vector2(cup_x + 10.0, dy - 16.0),
			Vector2(cup_x + 7.0, dy),
			Vector2(cup_x - 7.0, dy),
		])
		draw_colored_polygon(cup, cup_col)
		draw_line(Vector2(cup_x - 9.0, dy - 12.0), Vector2(cup_x + 9.0, dy - 12.0), trim_col, 2.5)
