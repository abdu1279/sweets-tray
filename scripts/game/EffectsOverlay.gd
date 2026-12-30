class_name EffectsOverlay
extends Control

# Non-blocking visual effects layer (MOUSE_FILTER_IGNORE):
# - Sugar dust on piece drop
# - Wave-hopping cleared sweets flying smoothly to the Guest's serving plate
# - Large ornate Arabic combo callouts ("يا سلام!", "ما شاء الله!") & floating score popups
# - Coffee pour stream + steam clouds for Dallah 3x3 rescue
# - Golden Date sparkle beams & burst
# - Perfect Clear rose petal fireworks!

var _flying_sweets: Array[Dictionary] = []
var _particles: Array[Dictionary] = []
var _callouts: Array[Dictionary] = []
var _coffee_pours: Array[Dictionary] = []
var _golden_beams: Array[Dictionary] = []
var _t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta: float) -> void:
	_t += delta
	var active := false

	# Update flying sweets
	for i in range(_flying_sweets.size() - 1, -1, -1):
		var fs: Dictionary = _flying_sweets[i]
		fs["elapsed"] = float(fs["elapsed"]) + delta
		if fs["elapsed"] >= float(fs["delay"]) + float(fs["duration"]):
			var cb: Callable = fs.get("on_arrive", Callable())
			if cb.is_valid():
				cb.call(int(fs["sweet_type"]))
			_flying_sweets.remove_at(i)
		else:
			active = true

	# Update particles (sugar dust, rose petals, steam, gold sparkles)
	for i in range(_particles.size() - 1, -1, -1):
		var pt: Dictionary = _particles[i]
		pt["age"] = float(pt["age"]) + delta
		if pt["age"] >= float(pt["life"]):
			_particles.remove_at(i)
		else:
			var vel: Vector2 = pt["vel"]
			vel.y += float(pt["gravity"]) * delta
			vel *= pow(float(pt.get("drag", 0.98)), delta * 60.0)
			pt["vel"] = vel
			pt["pos"] = Vector2(pt["pos"]) + vel * delta
			pt["rot"] = float(pt["rot"]) + float(pt["rot_vel"]) * delta
			active = true

	# Update floating callouts
	for i in range(_callouts.size() - 1, -1, -1):
		var co: Dictionary = _callouts[i]
		co["age"] = float(co["age"]) + delta
		if co["age"] >= float(co["life"]):
			_callouts.remove_at(i)
		else:
			active = true

	# Update coffee pour effects
	for i in range(_coffee_pours.size() - 1, -1, -1):
		var cp: Dictionary = _coffee_pours[i]
		cp["age"] = float(cp["age"]) + delta
		if cp["age"] >= float(cp["life"]):
			_coffee_pours.remove_at(i)
		else:
			active = true

	# Update golden date beams
	for i in range(_golden_beams.size() - 1, -1, -1):
		var gb: Dictionary = _golden_beams[i]
		gb["age"] = float(gb["age"]) + delta
		if gb["age"] >= float(gb["life"]):
			_golden_beams.remove_at(i)
		else:
			active = true

	if active or not _flying_sweets.is_empty() or not _particles.is_empty() or not _callouts.is_empty():
		queue_redraw()
	else:
		# Clear residual frame once
		queue_redraw()

func spawn_sugar_dust(global_positions: Array[Vector2]) -> void:
	var reduced := GameState.is_reduced_motion()
	var per_cell := 2 if reduced else 6
	for gp in global_positions:
		var lp := gp - global_position
		for _i in range(per_cell):
			var ang := randf_range(0.0, TAU)
			var spd := randf_range(22.0, 75.0)
			_particles.append({
				"kind": "dust",
				"pos": lp + Vector2(randf_range(-16, 16), randf_range(-16, 16)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 24.0),
				"gravity": 35.0,
				"drag": 0.94,
				"size": randf_range(2.2, 4.6),
				"color": Color("#FFF5E4"),
				"age": 0.0,
				"life": randf_range(0.32, 0.55),
				"rot": 0.0,
				"rot_vel": 0.0,
			})
	queue_redraw()

func spawn_clear_wave_to_guest(
	cleared_entries: Array,
	board_view: Control,
	cell_size: float,
	guest_plate_global: Vector2,
	on_arrive: Callable
) -> void:
	var reduced := GameState.is_reduced_motion()
	var target := guest_plate_global - global_position
	var count := cleared_entries.size()
	for idx in range(count):
		var entry: Dictionary = cleared_entries[idx]
		var gpos: Vector2 = entry["global_pos"] - global_position
		var st: int = int(entry["sweet_type"])
		var delay := 0.0 if reduced else float(idx) * 0.032
		var dur := 0.22 if reduced else 0.52
		var ctrl := gpos.lerp(target, 0.5) + Vector2(randf_range(-70.0, 70.0), -95.0)
		_flying_sweets.append({
			"start": gpos,
			"ctrl": ctrl,
			"target": target,
			"sweet_type": st,
			"size": cell_size,
			"delay": delay,
			"duration": dur,
			"elapsed": 0.0,
			"on_arrive": on_arrive if (idx % maxi(1, int(count / 4)) == 0) else Callable(),
		})
		# Warm golden crumb burst at cleared cell
		if not reduced:
			for _k in range(3):
				var ang := randf_range(0.0, TAU)
				_particles.append({
					"kind": "sparkle",
					"pos": gpos,
					"vel": Vector2(cos(ang), sin(ang)) * randf_range(40.0, 110.0),
					"gravity": 40.0,
					"drag": 0.94,
					"size": randf_range(4.0, 7.0),
					"color": ThemePalette.col("gold_light"),
					"age": 0.0,
					"life": randf_range(0.35, 0.6),
					"rot": randf_range(0, TAU),
					"rot_vel": randf_range(-4, 4),
				})
	queue_redraw()

func spawn_callout(text: String, subtext: String, global_pos: Vector2, color: Color, big: bool = false) -> void:
	_callouts.append({
		"text": text,
		"subtext": subtext,
		"pos": global_pos - global_position,
		"color": color,
		"big": big,
		"age": 0.0,
		"life": 1.35 if big else 0.95,
	})
	queue_redraw()

func spawn_coffee_pour(target_global: Vector2) -> void:
	var lp := target_global - global_position
	_coffee_pours.append({
		"pos": lp,
		"age": 0.0,
		"life": 0.95,
	})
	# Steam clouds & warm coffee droplets
	var reduced := GameState.is_reduced_motion()
	var n_steam := 6 if reduced else 18
	for _i in range(n_steam):
		_particles.append({
			"kind": "steam",
			"pos": lp + Vector2(randf_range(-48, 48), randf_range(-36, 36)),
			"vel": Vector2(randf_range(-20, 20), randf_range(-95, -40)),
			"gravity": -12.0,
			"drag": 0.97,
			"size": randf_range(12.0, 26.0),
			"color": Color(0.98, 0.94, 0.86, 0.55),
			"age": 0.0,
			"life": randf_range(0.65, 1.15),
			"rot": 0.0,
			"rot_vel": 0.0,
		})
	queue_redraw()

func spawn_golden_date_burst(origin_global: Vector2, target_globals: Array[Vector2]) -> void:
	var op := origin_global - global_position
	for tg in target_globals:
		var tp := tg - global_position
		_golden_beams.append({
			"from": op,
			"to": tp,
			"age": 0.0,
			"life": 0.65,
		})
		for _i in range(5):
			var ang := randf_range(0.0, TAU)
			_particles.append({
				"kind": "sparkle",
				"pos": tp,
				"vel": Vector2(cos(ang), sin(ang)) * randf_range(55.0, 155.0),
				"gravity": 20.0,
				"drag": 0.93,
				"size": randf_range(6.0, 11.0),
				"color": Color("#FFE484"),
				"age": 0.0,
				"life": randf_range(0.5, 0.85),
				"rot": randf_range(0, TAU),
				"rot_vel": randf_range(-5, 5),
			})
	queue_redraw()

func spawn_rose_petal_fireworks(center_global: Vector2) -> void:
	var reduced := GameState.is_reduced_motion()
	var cp := center_global - global_position
	var count := 16 if reduced else 56
	var petal_colors := [Color("#D9738B"), Color("#F2A8BA"), Color("#E6BE64"), Color("#FAF0E0"), Color("#8DA05A")]
	for i in range(count):
		var ang := randf_range(0.0, TAU)
		var spd := randf_range(120.0, 360.0)
		_particles.append({
			"kind": "petal",
			"pos": cp + Vector2(randf_range(-30, 30), randf_range(-30, 30)),
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 120.0),
			"gravity": 240.0,
			"drag": 0.975,
			"size": randf_range(8.0, 14.0),
			"color": petal_colors[i % petal_colors.size()],
			"age": 0.0,
			"life": randf_range(1.2, 2.2),
			"rot": randf_range(0, TAU),
			"rot_vel": randf_range(-6.0, 6.0),
		})
	queue_redraw()

func _draw() -> void:
	var reduced := GameState.is_reduced_motion()

	# 1. Golden Date beams
	for gb in _golden_beams:
		var t := clampf(float(gb["age"]) / float(gb["life"]), 0.0, 1.0)
		var a := (1.0 - t) * 0.9
		var p0: Vector2 = gb["from"]
		var p1: Vector2 = gb["to"]
		draw_line(p0, p1, Color(1.0, 0.87, 0.42, a * 0.45), 10.0 * (1.0 - t * 0.5), true)
		draw_line(p0, p1, Color(1.0, 0.96, 0.78, a), 3.5, true)
		draw_circle(p1, 22.0 * (0.4 + t * 0.9), Color(1.0, 0.86, 0.42, a * 0.4))

	# 2. Coffee Pour Animation
	for cp in _coffee_pours:
		var t := clampf(float(cp["age"]) / float(cp["life"]), 0.0, 1.0)
		var pos: Vector2 = cp["pos"]
		var a := sin(t * PI)
		# Expanding warm coffee ripple across the 3x3 area
		draw_circle(pos, 30.0 + t * 88.0, Color("#5E2D12", a * 0.35))
		draw_arc(pos, 34.0 + t * 82.0, 0.0, TAU, 32, Color("#E7C36E", a * 0.75), 4.0, true)
		# Tilted pouring spout & curved coffee stream from above-right
		var pot_pos := pos + Vector2(92.0, -118.0)
		var stream_end := pos + Vector2(0, 6.0)
		var mid := pot_pos.lerp(stream_end, 0.5) + Vector2(-24.0, -18.0)
		var stream_pts := PackedVector2Array()
		for k in range(11):
			var u := float(k) / 10.0
			var q := (1.0 - u) * (1.0 - u) * pot_pos + 2.0 * (1.0 - u) * u * mid + u * u * stream_end
			stream_pts.append(q)
		draw_polyline(stream_pts, Color("#4D230E", a * 0.92), 9.0, true)
		draw_polyline(stream_pts, Color("#C98A42", a * 0.75), 3.0, true)
		# Tilted brass Dallah silhouette above the pour
		draw_circle(pot_pos + Vector2(22, -10), 22.0, Color("#C9973B", a))
		draw_line(pot_pos + Vector2(8, -6), pot_pos, Color("#E7C36E", a), 6.0, true)

	# 3. Flying cleared sweets hopping in a wave toward guest's plate
	for fs in _flying_sweets:
		var elapsed := float(fs["elapsed"])
		var delay := float(fs["delay"])
		var dur := float(fs["duration"])
		var st := int(fs["sweet_type"])
		var base_sz := float(fs["size"])
		var p0: Vector2 = fs["start"]
		var ctrl: Vector2 = fs["ctrl"]
		var p2: Vector2 = fs["target"]

		if elapsed < delay:
			# Waiting for wave turn — tiny anticipation pulse at cell
			var rect := Rect2(p0 - Vector2(base_sz, base_sz) * 0.5, Vector2(base_sz, base_sz))
			SweetRenderer.draw_sweet(self, st, rect, 0.95, false, false, _t)
			continue

		var u := clampf((elapsed - delay) / dur, 0.0, 1.0)
		var ease_u := u * u * (3.0 - 2.0 * u)
		var pos := p0.lerp(p2, ease_u) if reduced else (
			(1.0 - ease_u) * (1.0 - ease_u) * p0 + 2.0 * (1.0 - ease_u) * ease_u * ctrl + ease_u * ease_u * p2
		)
		var hop_scale := 1.0 + sin(u * PI) * 0.25 - u * 0.48
		var sz := base_sz * maxf(0.32, hop_scale)
		var alpha := 1.0 - maxf(0.0, (u - 0.78) / 0.22)
		var rect := Rect2(pos - Vector2(sz, sz) * 0.5, Vector2(sz, sz))
		SweetRenderer.draw_sweet(self, st, rect, alpha, false, false, _t)

	# 4. Particles (dust, steam, sparkles, rose petals)
	for pt in _particles:
		var t := clampf(float(pt["age"]) / float(pt["life"]), 0.0, 1.0)
		var pos: Vector2 = pt["pos"]
		var sz: float = float(pt["size"])
		var col: Color = pt["color"]
		var a := (1.0 - t) * col.a
		match String(pt["kind"]):
			"dust":
				draw_circle(pos, sz * (1.0 - t * 0.4), Color(col.r, col.g, col.b, a))
			"steam":
				draw_circle(pos, sz * (0.7 + t * 0.9), Color(col.r, col.g, col.b, a * 0.65))
			"sparkle":
				SweetRenderer._draw_star4(self, pos, sz * (1.0 - t * 0.5), Color(col.r, col.g, col.b, a))
			"petal":
				var rot := float(pt["rot"])
				var dir := Vector2(cos(rot), sin(rot))
				var perp := Vector2(-dir.y, dir.x)
				var pts := PackedVector2Array([
					pos + dir * sz,
					pos + perp * (sz * 0.52),
					pos - dir * (sz * 0.8),
					pos - perp * (sz * 0.52),
				])
				draw_colored_polygon(pts, Color(col.r, col.g, col.b, a))

	# 5. Ornate Arabic / English Combo & Bonus Callouts
	var font_disp := UIStyle.font_display()
	var font_b := UIStyle.font_bold()
	for co in _callouts:
		var t := clampf(float(co["age"]) / float(co["life"]), 0.0, 1.0)
		var pos: Vector2 = co["pos"] + Vector2(0, -t * 58.0)
		var alpha := 1.0 if t < 0.65 else clampf(1.0 - (t - 0.65) / 0.35, 0.0, 1.0)
		var pop := 1.0 if reduced else (minf(1.15, 0.65 + t * 3.5) if t < 0.16 else lerpf(1.15, 1.0, minf(1.0, (t - 0.16) * 5.0)))
		var big := bool(co["big"])
		var fsize := int(round((46.0 if big else 28.0) * pop))
		var txt := String(co["text"])
		var sub := String(co["subtext"])
		var col: Color = co["color"]
		var w := 520.0
		var x := pos.x - w * 0.5
		# Rich dark wood outline for crisp legibility on any theme
		var outline_col := Color(0.20, 0.10, 0.04, 0.92 * alpha)
		draw_string_outline(font_disp if big else font_b, Vector2(x, pos.y), txt, HORIZONTAL_ALIGNMENT_CENTER, w, fsize, 10 if big else 6, outline_col)
		draw_string(font_disp if big else font_b, Vector2(x, pos.y), txt, HORIZONTAL_ALIGNMENT_CENTER, w, fsize, Color(col.r, col.g, col.b, alpha))
		if not sub.is_empty():
			draw_string_outline(font_b, Vector2(x, pos.y + 32.0), sub, HORIZONTAL_ALIGNMENT_CENTER, w, 24, 6, outline_col)
			draw_string(font_b, Vector2(x, pos.y + 32.0), sub, HORIZONTAL_ALIGNMENT_CENTER, w, 24, Color(1.0, 0.95, 0.84, alpha))
