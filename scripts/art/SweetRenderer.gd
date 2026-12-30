class_name SweetRenderer
extends RefCounted

# Handcrafted vector rendering of all 5 iconic Arabic sweets + Golden Date + Colorblind overlays.
# Every sweet has an unmistakable silhouette, internal pastry texture, shading, and optional colorblind glyph.

static func draw_sweet(
	canvas: CanvasItem,
	sweet_type: int,
	rect: Rect2,
	alpha: float = 1.0,
	is_golden_date: bool = false,
	colorblind: bool = false,
	time_sec: float = 0.0
) -> void:
	if sweet_type == SweetTypes.Type.NONE:
		return

	var center := rect.get_center()
	var s := minf(rect.size.x, rect.size.y)
	var pad := s * 0.07
	var inner := Rect2(rect.position + Vector2(pad, pad), rect.size - Vector2(pad * 2.0, pad * 2.0))

	# Grounded contact shadow inside tray cell
	var shadow_col := Color(0.14, 0.07, 0.02, 0.34 * alpha)
	match sweet_type:
		SweetTypes.Type.BAKLAVA:
			_draw_baklava(canvas, center, s, alpha, shadow_col)
		SweetTypes.Type.KUNAFA:
			_draw_kunafa(canvas, inner, center, s, alpha, shadow_col)
		SweetTypes.Type.MAAMOUL:
			_draw_maamoul(canvas, center, s, alpha, shadow_col)
		SweetTypes.Type.LUQAIMAT:
			_draw_luqaimat(canvas, center, s, alpha, shadow_col)
		SweetTypes.Type.ROSE_DELIGHT:
			_draw_rose_delight(canvas, inner, center, s, alpha, shadow_col)

	if colorblind:
		_draw_colorblind_glyph(canvas, sweet_type, center, s, alpha)

	if is_golden_date:
		_draw_golden_date_badge(canvas, center, s, alpha, time_sec)

static func _draw_baklava(c: CanvasItem, center: Vector2, s: float, a: float, shadow_col: Color) -> void:
	# Golden diamond (rhombus) layered pastry with pistachio topping
	var rx := s * 0.44
	var ry := s * 0.44
	var base := SweetTypes.get_color(SweetTypes.Type.BAKLAVA)
	var dark := SweetTypes.get_dark_color(SweetTypes.Type.BAKLAVA)
	var light := SweetTypes.get_light_color(SweetTypes.Type.BAKLAVA)
	var pist := SweetTypes.get_accent_color(SweetTypes.Type.BAKLAVA)

	# Shadow + flaky bottom phyllo layers (stacked diamonds slightly below)
	var sh := PackedVector2Array([
		center + Vector2(0, -ry + s * 0.06),
		center + Vector2(rx, s * 0.06),
		center + Vector2(0, ry + s * 0.06),
		center + Vector2(-rx, s * 0.06),
	])
	c.draw_colored_polygon(sh, shadow_col)

	# Lower phyllo crust layer
	var layer_bot := PackedVector2Array([
		center + Vector2(0, -ry * 0.90 + s * 0.045),
		center + Vector2(rx * 0.98, s * 0.045),
		center + Vector2(0, ry * 0.98 + s * 0.045),
		center + Vector2(-rx * 0.98, s * 0.045),
	])
	c.draw_colored_polygon(layer_bot, dark * Color(1, 1, 1, a))

	# Mid golden phyllo layer
	var layer_mid := PackedVector2Array([
		center + Vector2(0, -ry * 0.95 + s * 0.015),
		center + Vector2(rx * 0.98, s * 0.015),
		center + Vector2(0, ry * 0.95 + s * 0.015),
		center + Vector2(-rx * 0.98, s * 0.015),
	])
	c.draw_colored_polygon(layer_mid, base.darkened(0.12) * Color(1, 1, 1, a))

	# Crisp top diamond face
	var top := PackedVector2Array([
		center + Vector2(0, -ry * 0.96 - s * 0.015),
		center + Vector2(rx * 0.94, -s * 0.015),
		center + Vector2(0, ry * 0.88 - s * 0.015),
		center + Vector2(-rx * 0.94, -s * 0.015),
	])
	c.draw_colored_polygon(top, base * Color(1, 1, 1, a))

	# Upper-left honey sheen facet
	var sheen := PackedVector2Array([
		top[0],
		center + Vector2(rx * 0.35, -ry * 0.36),
		center + Vector2(-rx * 0.25, -ry * 0.02),
		top[3],
	])
	c.draw_colored_polygon(sheen, light * Color(1, 1, 1, 0.55 * a))

	# Flaky outline
	var outline := PackedVector2Array([top[0], top[1], top[2], top[3], top[0]])
	c.draw_polyline(outline, dark * Color(1, 1, 1, 0.85 * a), maxf(1.5, s * 0.028), true)

	# Flaky diagonal score lines
	c.draw_line(center + Vector2(-rx * 0.45, -ry * 0.18), center + Vector2(rx * 0.18, -ry * 0.52), dark * Color(1, 1, 1, 0.25 * a), maxf(1.0, s * 0.018), true)
	c.draw_line(center + Vector2(-rx * 0.18, ry * 0.42), center + Vector2(rx * 0.45, ry * 0.08), dark * Color(1, 1, 1, 0.25 * a), maxf(1.0, s * 0.018), true)

	# Crushed pistachio topping mound on center!
	var pc := center + Vector2(0, -s * 0.02)
	c.draw_circle(pc, s * 0.145, pist.darkened(0.22) * Color(1, 1, 1, a))
	var crumbs := [
		Vector2(-0.06, -0.05), Vector2(0.05, -0.06), Vector2(0.0, 0.0),
		Vector2(-0.07, 0.04), Vector2(0.06, 0.04), Vector2(0.01, -0.09), Vector2(-0.01, 0.08),
	]
	for idx in range(crumbs.size()):
		var off: Vector2 = crumbs[idx] * s
		var col := pist.lightened(0.18) if idx % 2 == 0 else pist
		c.draw_circle(pc + off, s * 0.046, col * Color(1, 1, 1, a))

static func _draw_kunafa(c: CanvasItem, inner: Rect2, center: Vector2, s: float, a: float, shadow_col: Color) -> void:
	# Orange shredded square (kataifi vermicelli strands)
	var base := SweetTypes.get_color(SweetTypes.Type.KUNAFA)
	var dark := SweetTypes.get_dark_color(SweetTypes.Type.KUNAFA)
	var light := SweetTypes.get_light_color(SweetTypes.Type.KUNAFA)
	var accent := SweetTypes.get_accent_color(SweetTypes.Type.KUNAFA)

	var sq := Rect2(center - Vector2(s * 0.40, s * 0.40), Vector2(s * 0.80, s * 0.80))
	# Drop shadow
	_draw_rounded_rect(c, Rect2(sq.position + Vector2(0, s * 0.05), sq.size), s * 0.11, shadow_col)
	# Crispy crust base
	_draw_rounded_rect(c, sq, s * 0.11, dark * Color(1, 1, 1, a))
	# Warm orange body
	var body := sq.grow(-s * 0.035)
	_draw_rounded_rect(c, body, s * 0.09, base * Color(1, 1, 1, a))

	# Woven shredded kataifi threads (crisp golden-orange horizontal & slightly diagonal nests)
	var strand_w := maxf(1.4, s * 0.028)
	for i in range(6):
		var fy := body.position.y + body.size.y * (0.13 + float(i) * 0.145)
		var x0 := body.position.x + s * 0.05
		var x1 := body.end.x - s * 0.05
		var wave := (1.0 if i % 2 == 0 else -1.0) * s * 0.03
		var pts := PackedVector2Array([
			Vector2(x0, fy + wave * 0.5),
			Vector2(lerpf(x0, x1, 0.33), fy - wave),
			Vector2(lerpf(x0, x1, 0.66), fy + wave),
			Vector2(x1, fy - wave * 0.4),
		])
		c.draw_polyline(pts, (light if i % 2 == 0 else accent) * Color(1, 1, 1, 0.82 * a), strand_w, true)
		var pts_sh := PackedVector2Array([
			pts[0] + Vector2(0, strand_w * 0.7),
			pts[1] + Vector2(0, strand_w * 0.7),
			pts[2] + Vector2(0, strand_w * 0.7),
			pts[3] + Vector2(0, strand_w * 0.7),
		])
		c.draw_polyline(pts_sh, dark * Color(1, 1, 1, 0.42 * a), maxf(1.0, strand_w * 0.65), true)

	# Cross-hatch crispy top strands for authentic shredded pastry look
	for j in range(3):
		var fx := body.position.x + body.size.x * (0.24 + float(j) * 0.26)
		c.draw_line(
			Vector2(fx - s * 0.05, body.position.y + s * 0.07),
			Vector2(fx + s * 0.06, body.end.y - s * 0.07),
			light * Color(1, 1, 1, 0.45 * a),
			maxf(1.1, s * 0.02),
			true
		)

	# Small pistachio garnish pinch in center
	c.draw_circle(center, s * 0.068, Color("#8DA05A") * Color(1, 1, 1, 0.92 * a))
	c.draw_circle(center + Vector2(-s * 0.04, s * 0.02), s * 0.036, Color("#A4B86E") * Color(1, 1, 1, 0.9 * a))
	c.draw_circle(center + Vector2(s * 0.045, -s * 0.015), s * 0.032, Color("#738744") * Color(1, 1, 1, 0.9 * a))

static func _draw_maamoul(c: CanvasItem, center: Vector2, s: float, a: float, shadow_col: Color) -> void:
	# Round semolina cookie with pressed radial traditional stamp pattern
	var r := s * 0.415
	var base := SweetTypes.get_color(SweetTypes.Type.MAAMOUL)
	var dark := SweetTypes.get_dark_color(SweetTypes.Type.MAAMOUL)
	var light := SweetTypes.get_light_color(SweetTypes.Type.MAAMOUL)
	var sugar := SweetTypes.get_accent_color(SweetTypes.Type.MAAMOUL)

	# Shadow
	c.draw_circle(center + Vector2(0, s * 0.055), r, shadow_col)
	# Outer baked crust
	c.draw_circle(center, r, dark * Color(1, 1, 1, a))
	# Main dome
	c.draw_circle(center + Vector2(0, -s * 0.01), r * 0.92, base * Color(1, 1, 1, a))
	# Upper dome highlight
	c.draw_circle(center + Vector2(-s * 0.07, -s * 0.08), r * 0.56, light * Color(1, 1, 1, 0.42 * a))

	# Pressed wooden-mold radial flutes (12 crisp spokes around the cookie!)
	var num_spokes := 12
	for i in range(num_spokes):
		var ang := TAU * float(i) / float(num_spokes)
		var dir := Vector2(cos(ang), sin(ang))
		var p_in := center + dir * (r * 0.34)
		var p_out := center + dir * (r * 0.84)
		c.draw_line(p_in, p_out, dark * Color(1, 1, 1, 0.58 * a), maxf(1.4, s * 0.026), true)
		c.draw_line(p_in + Vector2(-1, -1), p_out + Vector2(-1, -1), sugar * Color(1, 1, 1, 0.48 * a), maxf(1.0, s * 0.016), true)

	# Inner pressed ring & dark date center hint
	c.draw_arc(center, r * 0.34, 0.0, TAU, 24, dark * Color(1, 1, 1, 0.62 * a), maxf(1.4, s * 0.024), true)
	c.draw_circle(center, r * 0.20, Color("#7A3E2B") * Color(1, 1, 1, 0.45 * a))
	c.draw_arc(center, r * 0.26, 0.0, TAU, 20, sugar * Color(1, 1, 1, 0.65 * a), maxf(1.1, s * 0.018), true)

static func _draw_luqaimat(c: CanvasItem, center: Vector2, s: float, a: float, shadow_col: Color) -> void:
	# Glossy syrup-glazed dough balls (distinct trefoil cluster of 3 plump balls!) with sesame seeds
	var base := SweetTypes.get_color(SweetTypes.Type.LUQAIMAT)
	var dark := SweetTypes.get_dark_color(SweetTypes.Type.LUQAIMAT)
	var light := SweetTypes.get_light_color(SweetTypes.Type.LUQAIMAT)
	var sesame := SweetTypes.get_accent_color(SweetTypes.Type.LUQAIMAT)

	var ball_r := s * 0.235
	var centers := [
		center + Vector2(-s * 0.16, s * 0.12),
		center + Vector2(s * 0.16, s * 0.12),
		center + Vector2(0.0, -s * 0.14),
	]

	# Shadows
	for bc in centers:
		c.draw_circle(bc + Vector2(0, s * 0.05), ball_r * 1.02, shadow_col)

	# Draw each glossy syrup ball
	for bc in centers:
		c.draw_circle(bc, ball_r, dark * Color(1, 1, 1, a))
		c.draw_circle(bc + Vector2(0, -s * 0.01), ball_r * 0.89, base * Color(1, 1, 1, a))
		# Rich warm caramel mid-glow
		c.draw_circle(bc + Vector2(-ball_r * 0.18, -ball_r * 0.20), ball_r * 0.52, light * Color(1, 1, 1, 0.45 * a))
		# Sharp glossy date-syrup specular highlight!
		c.draw_circle(bc + Vector2(-ball_r * 0.30, -ball_r * 0.34), ball_r * 0.22, Color(1.0, 0.94, 0.82, 0.80 * a))
		c.draw_circle(bc + Vector2(-ball_r * 0.10, -ball_r * 0.46), ball_r * 0.09, Color(1.0, 0.96, 0.88, 0.85 * a))

	# Crisp sesame seeds scattered across the cluster
	var seeds := [
		[centers[2] + Vector2(s * 0.06, -s * 0.03), 0.5],
		[centers[2] + Vector2(-s * 0.04, s * 0.05), -0.4],
		[centers[0] + Vector2(-s * 0.05, -s * 0.01), 0.8],
		[centers[0] + Vector2(s * 0.04, s * 0.06), -0.3],
		[centers[1] + Vector2(s * 0.05, -s * 0.02), -0.7],
		[centers[1] + Vector2(-s * 0.03, s * 0.06), 0.4],
	]
	for sd in seeds:
		var pos: Vector2 = sd[0]
		var ang: float = sd[1]
		var v := Vector2(cos(ang), sin(ang)) * (s * 0.032)
		c.draw_line(pos - v, pos + v, sesame * Color(1, 1, 1, 0.95 * a), maxf(1.8, s * 0.03), true)

static func _draw_rose_delight(c: CanvasItem, inner: Rect2, center: Vector2, s: float, a: float, shadow_col: Color) -> void:
	# Pillowy powdered cube with dusted white sugar corners & delicate rose emblem
	var base := SweetTypes.get_color(SweetTypes.Type.ROSE_DELIGHT)
	var dark := SweetTypes.get_dark_color(SweetTypes.Type.ROSE_DELIGHT)
	var light := SweetTypes.get_light_color(SweetTypes.Type.ROSE_DELIGHT)
	var powder := SweetTypes.get_accent_color(SweetTypes.Type.ROSE_DELIGHT)

	var cube := Rect2(center - Vector2(s * 0.37, s * 0.37), Vector2(s * 0.74, s * 0.74))
	# Shadow
	_draw_rounded_rect(c, Rect2(cube.position + Vector2(0, s * 0.055), cube.size), s * 0.19, shadow_col)
	# Soft outer powdered rim
	_draw_rounded_rect(c, cube, s * 0.19, powder * Color(1, 1, 1, 0.92 * a))
	# Deep rose side bevel
	var bevel := cube.grow(-s * 0.035)
	_draw_rounded_rect(c, bevel, s * 0.16, dark * Color(1, 1, 1, a))
	# Pillowy rose jelly top
	var top := Rect2(bevel.position + Vector2(s * 0.02, s * 0.015), bevel.size - Vector2(s * 0.04, s * 0.06))
	_draw_rounded_rect(c, top, s * 0.14, base * Color(1, 1, 1, a))
	# Translucent inner rose cushion highlight
	var cushion := top.grow(-s * 0.07)
	_draw_rounded_rect(c, cushion, s * 0.10, light * Color(1, 1, 1, 0.55 * a))

	# Powdered sugar dusting dots on corners
	var dust_pts := [
		Vector2(-0.24, -0.24), Vector2(0.24, -0.23), Vector2(-0.23, 0.23), Vector2(0.24, 0.22),
		Vector2(-0.18, -0.26), Vector2(0.19, 0.25), Vector2(0.0, -0.25),
	]
	for dp in dust_pts:
		c.draw_circle(center + dp * s, s * 0.032, powder * Color(1, 1, 1, 0.85 * a))

	# Delicate stylized rose swirl at center
	c.draw_arc(center + Vector2(0, -s * 0.01), s * 0.11, 0.2, TAU - 0.3, 18, dark * Color(1, 1, 1, 0.55 * a), maxf(1.5, s * 0.024), true)
	c.draw_arc(center + Vector2(0, -s * 0.01), s * 0.055, 1.0, TAU + 0.4, 14, powder * Color(1, 1, 1, 0.82 * a), maxf(1.3, s * 0.022), true)

static func _draw_colorblind_glyph(c: CanvasItem, sweet_type: int, center: Vector2, s: float, a: float) -> void:
	# High-contrast subtle embossed symbol so sweets are 100% distinguishable in grayscale
	var dark_bg := Color(0.16, 0.09, 0.04, 0.72 * a)
	var fg := Color(0.99, 0.96, 0.90, 0.96 * a)
	var r := s * 0.16
	var pos := center + Vector2(s * 0.21, s * 0.21)
	c.draw_circle(pos, r, dark_bg)
	var w := maxf(1.6, s * 0.026)
	match sweet_type:
		SweetTypes.Type.BAKLAVA:
			# Hollow diamond
			var d := r * 0.58
			var pts := PackedVector2Array([
				pos + Vector2(0, -d), pos + Vector2(d, 0), pos + Vector2(0, d), pos + Vector2(-d, 0), pos + Vector2(0, -d)
			])
			c.draw_polyline(pts, fg, w, true)
		SweetTypes.Type.KUNAFA:
			# Three horizontal bars
			for dy in [-0.38, 0.0, 0.38]:
				c.draw_line(pos + Vector2(-r * 0.5, dy * r), pos + Vector2(r * 0.5, dy * r), fg, w, true)
		SweetTypes.Type.MAAMOUL:
			# Ring + center dot
			c.draw_arc(pos, r * 0.52, 0.0, TAU, 16, fg, w, true)
			c.draw_circle(pos, r * 0.18, fg)
		SweetTypes.Type.LUQAIMAT:
			# Triangle of 3 dots
			c.draw_circle(pos + Vector2(0, -r * 0.36), r * 0.20, fg)
			c.draw_circle(pos + Vector2(-r * 0.34, r * 0.28), r * 0.20, fg)
			c.draw_circle(pos + Vector2(r * 0.34, r * 0.28), r * 0.20, fg)
		SweetTypes.Type.ROSE_DELIGHT:
			# Plus / cross
			c.draw_line(pos + Vector2(-r * 0.5, 0), pos + Vector2(r * 0.5, 0), fg, w, true)
			c.draw_line(pos + Vector2(0, -r * 0.5), pos + Vector2(0, r * 0.5), fg, w, true)

static func _draw_golden_date_badge(c: CanvasItem, center: Vector2, s: float, a: float, time_sec: float) -> void:
	var pulse := 0.88 + 0.12 * sin(time_sec * 4.5)
	# Soft warm golden halo
	c.draw_circle(center, s * 0.43 * pulse, Color(0.97, 0.82, 0.34, 0.26 * a))
	c.draw_arc(center, s * 0.38, 0.0, TAU, 24, Color(0.98, 0.85, 0.42, 0.88 * a), maxf(2.0, s * 0.036), true)

	# Plump metallic golden date oval tilted slightly
	var d_pts := PackedVector2Array()
	var steps := 18
	var rx := s * 0.22
	var ry := s * 0.145
	var tilt := -0.45
	var ct := cos(tilt)
	var st := sin(tilt)
	for i in range(steps):
		var ang := TAU * float(i) / float(steps)
		var lx := cos(ang) * rx
		var ly := sin(ang) * ry
		d_pts.append(center + Vector2(lx * ct - ly * st, lx * st + ly * ct))
	c.draw_colored_polygon(d_pts, Color("#9E6814") * Color(1, 1, 1, a))

	var d_in := PackedVector2Array()
	for i in range(steps):
		var ang := TAU * float(i) / float(steps)
		var lx := cos(ang) * rx * 0.84
		var ly := sin(ang) * ry * 0.80
		d_in.append(center + Vector2(lx * ct - ly * st, lx * st + ly * ct))
	c.draw_colored_polygon(d_in, Color("#F3C44E") * Color(1, 1, 1, a))

	# Glossy highlight along date
	var p1 := center + Vector2(-s * 0.09, -s * 0.01)
	var p2 := center + Vector2(s * 0.07, -s * 0.07)
	c.draw_line(p1, p2, Color(1.0, 0.97, 0.84, 0.92 * a), maxf(2.0, s * 0.04), true)

	# Orbiting 4-point golden star sparkles
	var star_ang := time_sec * 1.8
	for k in range(2):
		var ang := star_ang + float(k) * PI
		var sp := center + Vector2(cos(ang), sin(ang)) * (s * 0.34)
		var sr := s * (0.09 if k == 0 else 0.065) * pulse
		_draw_star4(c, sp, sr, Color(1.0, 0.95, 0.72, 0.95 * a))

static func _draw_star4(c: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array([
		p + Vector2(0, -r),
		p + Vector2(r * 0.28, -r * 0.28),
		p + Vector2(r, 0),
		p + Vector2(r * 0.28, r * 0.28),
		p + Vector2(0, r),
		p + Vector2(-r * 0.28, r * 0.28),
		p + Vector2(-r, 0),
		p + Vector2(-r * 0.28, -r * 0.28),
	])
	c.draw_colored_polygon(pts, col)

static func _draw_rounded_rect(c: CanvasItem, rect: Rect2, radius: float, col: Color) -> void:
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.49)
	var pts := PackedVector2Array()
	var seg := 5
	var corners := [
		[Vector2(rect.end.x - r, rect.position.y + r), -PI * 0.5, 0.0],
		[Vector2(rect.end.x - r, rect.end.y - r), 0.0, PI * 0.5],
		[Vector2(rect.position.x + r, rect.end.y - r), PI * 0.5, PI],
		[Vector2(rect.position.x + r, rect.position.y + r), PI, PI * 1.5],
	]
	for cn in corners:
		var cc: Vector2 = cn[0]
		var a0: float = cn[1]
		var a1: float = cn[2]
		for i in range(seg + 1):
			var ang := lerpf(a0, a1, float(i) / float(seg))
			pts.append(cc + Vector2(cos(ang), sin(ang)) * r)
	c.draw_colored_polygon(pts, col)
