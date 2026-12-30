extends SceneTree

var _passed := 0
var _failed := 0

func _initialize() -> void:
	print("=== Sweets Tray Automated Core Test Suite ===")
	_test_shapes_catalog()
	_test_placement_and_bounds()
	_test_line_clearing_and_scoring()
	_test_single_type_and_combo_scoring()
	_test_perfect_clear()
	_test_golden_date_cascade()
	_test_dallah_pour_and_rescue()
	_test_piece_generator_guarantees()
	_test_game_over_conditions()
	_test_guest_orders()
	_test_journey_60_levels()
	_test_daily_tray_determinism()
	_test_save_and_load()

	print("\n=== Summary: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("FAIL: ", msg)

func _assert_eq(actual, expected, msg: String) -> void:
	if actual == expected:
		_passed += 1
	else:
		_failed += 1
		printerr("FAIL: %s (expected=%s, actual=%s)" % [msg, str(expected), str(actual)])

func _test_shapes_catalog() -> void:
	var all := ShapeCatalog.get_all()
	_assert_eq(all.size(), 42, "ShapeCatalog should have all 42 required shapes & orientations")
	var required_ids := [
		"dot_1", "line_2h", "line_2v", "line_3h", "line_3v", "line_4h", "line_4v",
		"line_5h", "line_5v", "sq_2x2", "sq_3x3", "rect_2x3", "rect_3x2",
		"small_l_0", "small_l_1", "small_l_2", "small_l_3",
		"big_l_0", "big_l_1", "big_l_2", "big_l_3",
		"l4_0", "l4_1", "l4_2", "l4_3", "j4_0", "j4_1", "j4_2", "j4_3",
		"t4_0", "t4_1", "t4_2", "t4_3",
		"s4_h", "s4_v", "z4_h", "z4_v",
		"diag_2a", "diag_2b", "diag_3a", "diag_3b", "plus_5",
	]
	for sid in required_ids:
		_assert(ShapeCatalog.get_by_id(sid) != null, "Missing required shape: " + sid)

	# Large/awkward pieces must be rarer at score 0 than at score 4000
	var sq3 := ShapeCatalog.get_by_id("sq_3x3")
	var w0 := ShapeCatalog.get_weight_for_score(sq3, 0)
	var w4000 := ShapeCatalog.get_weight_for_score(sq3, 4000)
	_assert(w0 < w4000 * 0.2, "3x3 should be rare at start and rise with score")

func _test_placement_and_bounds() -> void:
	var b := BoardModel.new()
	var p := PieceData.new("sq_2x2", SweetTypes.Type.BAKLAVA)
	_assert(b.can_place_piece(p, Vector2i(0, 0)), "2x2 fits at (0,0)")
	_assert(b.can_place_piece(p, Vector2i(6, 6)), "2x2 fits at (6,6)")
	_assert(not b.can_place_piece(p, Vector2i(7, 6)), "2x2 out of bounds at (7,6)")
	_assert(not b.can_place_piece(p, Vector2i(-1, 0)), "2x2 out of bounds at (-1,0)")

	var res := b.place_piece(p, Vector2i(2, 2), 0)
	_assert(res["ok"], "Placement should succeed")
	_assert(p.placed, "Piece should be marked placed")
	_assert_eq(b.get_cell(2, 2), SweetTypes.Type.BAKLAVA, "Cell (2,2) set to Baklava")
	_assert_eq(b.get_cell(3, 3), SweetTypes.Type.BAKLAVA, "Cell (3,3) set to Baklava")
	_assert_eq(res["score_info"]["placement_points"], 40, "4 cells placed = 40 points")

	# Overlapping placement fails
	var p2 := PieceData.new("dot_1", SweetTypes.Type.KUNAFA)
	_assert(not b.can_place_piece(p2, Vector2i(3, 3)), "Cannot place on occupied cell")
	var res2 := b.place_piece(p2, Vector2i(3, 3), 0)
	_assert(not res2["ok"], "Invalid place_piece returns ok=false")

func _test_line_clearing_and_scoring() -> void:
	var b := BoardModel.new()
	# Fill row 0 columns 0..5 with mixed sweets
	for x in range(6):
		b.set_cell(x, 0, SweetTypes.Type.BAKLAVA if x % 2 == 0 else SweetTypes.Type.KUNAFA)
	var p := PieceData.new("line_2h", SweetTypes.Type.MAAMOUL)
	var preview := b.preview_clear_lines(p, Vector2i(6, 0))
	_assert_eq(preview["rows"].size(), 1, "Preview detects 1 row about to clear")

	var res := b.place_piece(p, Vector2i(6, 0), 0)
	_assert_eq(res["full_rows"].size(), 1, "1 row cleared")
	_assert_eq(b.get_occupied_count(), 0, "Row cleared leaving empty board")
	# 2 cells placed (20) + 1 mixed line (100 * 1 * 1.0 = 100) + perfect clear (1000)
	_assert_eq(res["score_info"]["placement_points"], 20, "2 cells = 20")
	_assert_eq(res["score_info"]["line_points"], 100, "1 mixed line = 100")
	_assert_eq(res["score_info"]["perfect_points"], 1000, "Perfect clear = 1000")

	# Multi-line clear: row 0 + col 0 simultaneously (with extra cell on board so not perfect clear)
	b.clear_board()
	b.set_cell(7, 7, SweetTypes.Type.ROSE_DELIGHT)
	for x in range(1, 8):
		b.set_cell(x, 0, SweetTypes.Type.BAKLAVA if x % 2 == 0 else SweetTypes.Type.KUNAFA)
	for y in range(1, 8):
		b.set_cell(0, y, SweetTypes.Type.MAAMOUL if y % 2 == 0 else SweetTypes.Type.LUQAIMAT)
	var corner := PieceData.new("dot_1", SweetTypes.Type.KUNAFA)
	var res_multi := b.place_piece(corner, Vector2i(0, 0), 0)
	_assert_eq(res_multi["full_rows"].size(), 1, "Row 0 cleared")
	_assert_eq(res_multi["full_cols"].size(), 1, "Col 0 cleared")
	# 2 mixed lines: (100 + 100) * 2 = 400
	_assert_eq(res_multi["score_info"]["line_points"], 400, "2 mixed lines simultaneously = 400")
	_assert_eq(res_multi["next_combo"], 1, "Combo becomes 1")

func _test_single_type_and_combo_scoring() -> void:
	var b := BoardModel.new()
	b.set_cell(7, 7, SweetTypes.Type.LUQAIMAT)
	# Row 0 all Kunafa except x=7
	for x in range(7):
		b.set_cell(x, 0, SweetTypes.Type.KUNAFA)
	var p1 := PieceData.new("dot_1", SweetTypes.Type.KUNAFA)
	# Place with current_combo = 1 -> next_combo = 2 -> 1.5x multiplier!
	# Single-type line: 100 * 2 = 200. 1 line * 1.5x = 300.
	var res := b.place_piece(p1, Vector2i(7, 0), 1)
	_assert_eq(res["score_info"]["single_type_count"], 1, "Detected 1 single-type line")
	_assert_eq(res["score_info"]["combo"], 2, "Combo incremented to 2")
	_assert_eq(res["score_info"]["combo_multiplier"], 1.5, "Combo 2 gives 1.5x multiplier")
	_assert_eq(res["score_info"]["line_points"], 300, "Single-type line at combo 2 = 300")

	# Non-clearing move resets combo to 0
	var p2 := PieceData.new("dot_1", SweetTypes.Type.BAKLAVA)
	var res2 := b.place_piece(p2, Vector2i(3, 3), 2)
	_assert_eq(res2["next_combo"], 0, "Non-clearing move resets combo to 0")

func _test_perfect_clear() -> void:
	var b := BoardModel.new()
	for x in range(7):
		b.set_cell(x, 3, SweetTypes.Type.ROSE_DELIGHT)
	var p := PieceData.new("dot_1", SweetTypes.Type.ROSE_DELIGHT)
	var res := b.place_piece(p, Vector2i(7, 3), 0)
	_assert(res["is_perfect_clear"], "Clearing last cells on board triggers perfect clear")
	_assert(b.is_empty(), "Board is completely empty")

func _test_golden_date_cascade() -> void:
	var b := BoardModel.new()
	# Scatter extra Baklava on the board
	b.set_cell(1, 5, SweetTypes.Type.BAKLAVA)
	b.set_cell(4, 6, SweetTypes.Type.BAKLAVA)
	b.set_cell(7, 7, SweetTypes.Type.KUNAFA)
	# Nearly full row 0 with Baklava + a Golden Date on cell (0,0)
	for x in range(7):
		b.set_cell(x, 0, SweetTypes.Type.BAKLAVA, x == 0)
	var p := PieceData.new("dot_1", SweetTypes.Type.KUNAFA)
	var res := b.place_piece(p, Vector2i(7, 0), 0)
	_assert(res["golden_triggered"], "Golden Date should trigger when its row clears")
	_assert_eq(res["golden_extra_cells"].size(), 2, "Golden Date should clear both remaining Baklava cells")
	_assert_eq(b.get_cell(1, 5), SweetTypes.Type.NONE, "Baklava at (1,5) cleared by Golden Date")
	_assert_eq(b.get_cell(4, 6), SweetTypes.Type.NONE, "Baklava at (4,6) cleared by Golden Date")
	_assert_eq(b.get_cell(7, 7), SweetTypes.Type.KUNAFA, "Kunafa at (7,7) untouched by Baklava Golden Date")

func _test_dallah_pour_and_rescue() -> void:
	var b := BoardModel.new()
	# Fill entire board except one cell (0,0)
	for y in range(8):
		for x in range(8):
			if not (x == 0 and y == 0):
				b.set_cell(x, y, SweetTypes.Type.MAAMOUL)
	var big_piece := PieceData.new("sq_3x3", SweetTypes.Type.BAKLAVA)
	_assert(b.is_game_over([big_piece], false), "Game over when piece does not fit and Dallah not full")
	_assert(not b.is_game_over([big_piece], true), "NOT game over when Dallah is full (rescue available!)")

	# Pour Dallah at (4,4) -> clears 3x3 -> now 3x3 piece fits!
	var pour_res := b.pour_dallah_3x3(Vector2i(4, 4))
	_assert_eq(pour_res["cleared_cells"].size(), 9, "Dallah clears 9 cells in 3x3 area")
	_assert(b.can_place_piece(big_piece, Vector2i(3, 3)), "3x3 piece now fits after Dallah rescue")
	_assert(not b.is_game_over([big_piece], false), "Game continues after Dallah rescue")

func _test_piece_generator_guarantees() -> void:
	var gen := PieceGenerator.new(12345)
	# Tight board where ONLY a single 1x1 cell at (3,3) is empty
	var b := BoardModel.new()
	for y in range(8):
		for x in range(8):
			if not (x == 3 and y == 3):
				b.set_cell(x, y, SweetTypes.Type.KUNAFA)
	for trial in range(25):
		var set3 := gen.generate_set(b, 500, true, SweetTypes.Type.KUNAFA, 10)
		_assert_eq(set3.size(), 3, "Generator always produces 3 pieces")
		_assert(b.has_any_legal_move(set3), "Generator MUST guarantee >=1 legal move on tight board (trial %d)" % trial)

	# Difficulty curve check: at score 0, tier-3 shapes are much rarer than at score 4000
	var empty := BoardModel.new()
	var t3_low := 0
	var t3_high := 0
	var gen_low := PieceGenerator.new(777)
	var gen_high := PieceGenerator.new(777)
	for _i in range(200):
		for p in gen_low.generate_set(empty, 0, false):
			if p.get_shape().tier == 3:
				t3_low += 1
		for p in gen_high.generate_set(empty, 4500, false):
			if p.get_shape().tier == 3:
				t3_high += 1
	_assert(t3_low < t3_high, "Large/awkward tier-3 pieces appear less often at score 0 (%d) than 4500 (%d)" % [t3_low, t3_high])

func _test_game_over_conditions() -> void:
	var b := BoardModel.new()
	var p1 := PieceData.new("line_5h", SweetTypes.Type.BAKLAVA)
	var p2 := PieceData.new("sq_3x3", SweetTypes.Type.KUNAFA)
	# Checkerboard pattern: no 2 adjacent cells in a row or 3x3
	for y in range(8):
		for x in range(8):
			if (x + y) % 2 == 0:
				b.set_cell(x, y, SweetTypes.Type.MAAMOUL)
	_assert(b.is_game_over([p1, p2], false), "Checkerboard cannot fit 5-line or 3x3 -> game over")
	var p3 := PieceData.new("dot_1", SweetTypes.Type.ROSE_DELIGHT)
	_assert(not b.is_game_over([p1, p2, p3], false), "1x1 fits on checkerboard -> not game over")

func _test_guest_orders() -> void:
	var order := GuestSystem.GuestOrder.new()
	order.order_type = "sweet_lines"
	order.sweet_type = SweetTypes.Type.KUNAFA
	order.target = 2

	# Line with only 4 Kunafa should NOT count
	var gained0 := order.apply_lines([{"counts": {SweetTypes.Type.KUNAFA: 4, SweetTypes.Type.BAKLAVA: 4}, "single_type": false}])
	_assert_eq(gained0, 0, "4 Kunafa cells in a line does not count (needs 5+)")
	_assert(not order.is_completed(), "Order not completed yet")

	# Line with 5 Kunafa SHOULD count
	var gained1 := order.apply_lines([{"counts": {SweetTypes.Type.KUNAFA: 5, SweetTypes.Type.BAKLAVA: 3}, "single_type": false}])
	_assert_eq(gained1, 1, "5 Kunafa cells in a line counts for guest order")
	var gained2 := order.apply_lines([{"counts": {SweetTypes.Type.KUNAFA: 8}, "single_type": true}])
	_assert_eq(gained2, 1, "8 Kunafa cells counts for guest order")
	_assert(order.is_completed(), "Guest order completed after 2 Kunafa lines")

func _test_journey_60_levels() -> void:
	_assert_eq(JourneyLevels.TOTAL_LEVELS, 60, "Journey must have 60 levels")
	for lvl in range(1, 61):
		var d := JourneyLevels.get_level(lvl)
		_assert_eq(int(d["level"]), lvl, "Level index matches")
		# Verify no prefill starts with an already-full row or column
		var b := BoardModel.new()
		for c in d["prefill"]:
			b.set_cell(int(c["x"]), int(c["y"]), int(c["sweet"]), bool(c.get("golden", false)))
		var full_any := false
		for i in range(8):
			var rc := 0
			var cc := 0
			for j in range(8):
				if b.get_cell(j, i) != SweetTypes.Type.NONE:
					rc += 1
				if b.get_cell(i, j) != SweetTypes.Type.NONE:
					cc += 1
			if rc == 8 or cc == 8:
				full_any = true
		_assert(not full_any, "Journey level %d prefill has no pre-completed row/col" % lvl)

func _test_daily_tray_determinism() -> void:
	var d1 := DailyTray.build_daily_challenge("2026-12-30")
	var d2 := DailyTray.build_daily_challenge("2026-12-30")
	var d3 := DailyTray.build_daily_challenge("2026-12-31")
	_assert_eq(d1["seed"], d2["seed"], "Same date produces identical daily seed")
	_assert_eq(d1["prefill"].size(), d2["prefill"].size(), "Same date produces identical daily prefill")
	_assert(d1["seed"] != d3["seed"], "Different dates produce different daily seeds")

func _test_save_and_load() -> void:
	var tmp_path := "/tmp/sweets_tray_test_save.json"
	if FileAccess.file_exists(tmp_path):
		DirAccess.remove_absolute(tmp_path)

	var sm := SaveManager.new(tmp_path)
	sm.data["coins"] = 345
	sm.data["best_score"] = 9870
	sm.data["settings"]["language"] = "en"
	sm.data["settings"]["colorblind"] = true
	var unlocked_ok := sm.unlock_and_equip_theme("ramadan_night")
	_assert(unlocked_ok, "Unlocking Ramadan Night with 345 coins succeeds")
	_assert_eq(int(sm.data["coins"]), 165, "Coins deducted correctly (345 - 180 = 165)")

	var b := BoardModel.new()
	b.set_cell(2, 3, SweetTypes.Type.ROSE_DELIGHT, true)
	sm.save_classic_round({"score": 420, "board": b.to_dict()})

	var sm2 := SaveManager.new(tmp_path)
	var loaded := sm2.load_save()
	_assert(loaded, "Save file loaded cleanly")
	_assert_eq(int(sm2.data["coins"]), 165, "Loaded coins match")
	_assert_eq(int(sm2.data["best_score"]), 9870, "Loaded best score matches")
	_assert_eq(String(sm2.data["theme"]), "ramadan_night", "Loaded theme matches")
	_assert(sm2.has_active_classic_round(), "Loaded active classic round exists")
	var b2 := BoardModel.new()
	b2.from_dict(sm2.data["active_classic_round"]["board"])
	_assert_eq(b2.get_cell(2, 3), SweetTypes.Type.ROSE_DELIGHT, "Board cell restored from autosave")
	_assert(b2.is_golden(2, 3), "Golden Date restored from autosave")

	DirAccess.remove_absolute(tmp_path)
