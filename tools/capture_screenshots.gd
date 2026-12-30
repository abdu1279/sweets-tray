extends Control

# Runs inside a real OpenGL viewport (via xvfb-run) to render and save screenshots
# of every major screen in Sweets Tray for visual QA review.

const OUT_DIR := "res://screenshots"

var _app: AppRoot

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_app = AppRoot.new()
	add_child(_app)
	call_deferred("_run_capture_sequence")

func _wait_frames(n: int = 4) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _snap(filename: String) -> void:
	await _wait_frames(5)
	var img := get_viewport().get_texture().get_image()
	var full_path := ProjectSettings.globalize_path(OUT_DIR + "/" + filename)
	img.save_png(full_path)
	print("Saved screenshot: ", full_path, " (", img.get_width(), "x", img.get_height(), ")")

func _run_capture_sequence() -> void:
	# 1. Splash screen mid-lift
	GameState.set_setting("language", "ar")
	ThemePalette.set_theme("morning_majlis")
	_app._splash._t = 0.85
	_app._splash._lid_lift = 0.55
	_app._splash.queue_redraw()
	await _snap("01_splash.png")
	_app._splash._done_emitted = true

	# 2. Main menu in Arabic RTL (with live Morning Majlis + Continue button visible)
	GameState.save.data["best_score"] = 4850
	GameState.save.data["coins"] = 320
	GameState.save.save_classic_round({"score": 1240, "board": BoardModel.new().to_dict()})
	_app._splash.visible = false
	_app._show_screen(_app._main_menu)
	await _snap("02_main_menu_ar.png")

	# 3. Main menu in English LTR with Ramadan Night theme & decorated Majlis
	GameState.set_setting("language", "en")
	ThemePalette.set_theme("ramadan_night")
	GameState.save.data["majlis_equipped"]["lanterns"] = "crescent_ramadan"
	GameState.save.data["majlis_equipped"]["carpets"] = "royal_midnight"
	GameState.save.data["majlis_equipped"]["cushions"] = "midnight_velvet"
	GameState.emit_signal("majlis_changed")
	_app._main_menu.refresh()
	await _snap("03_main_menu_en_ramadan.png")

	# 4. Active Gameplay in Arabic RTL (Morning Majlis) showing all 5 sweets, Golden Date, Ghost preview + glowing clear row!
	GameState.set_setting("language", "ar")
	GameState.set_setting("colorblind", false)
	ThemePalette.set_theme("morning_majlis")
	_app._start_game("classic")
	var gs := _app._game_screen
	gs.score = 1680
	gs.display_score = 1680.0
	gs._dallah_view.set_charge(68.0)
	gs._dallah_view.display_charge = 68.0
	gs.board.clear_board()
	# Arrange all 5 sweets + a Golden Date cleanly + a row about to clear
	var layout := [
		[0, 1, SweetTypes.Type.BAKLAVA, false], [1, 1, SweetTypes.Type.BAKLAVA, false], [2, 1, SweetTypes.Type.BAKLAVA, true],
		[0, 2, SweetTypes.Type.KUNAFA, false], [1, 2, SweetTypes.Type.KUNAFA, false], [2, 2, SweetTypes.Type.KUNAFA, false],
		[3, 2, SweetTypes.Type.KUNAFA, false], [4, 2, SweetTypes.Type.KUNAFA, false], [7, 2, SweetTypes.Type.MAAMOUL, false],
		[5, 4, SweetTypes.Type.MAAMOUL, false], [6, 4, SweetTypes.Type.MAAMOUL, false], [7, 4, SweetTypes.Type.MAAMOUL, false],
		[1, 5, SweetTypes.Type.LUQAIMAT, false], [2, 5, SweetTypes.Type.LUQAIMAT, false], [2, 6, SweetTypes.Type.LUQAIMAT, false],
		[5, 6, SweetTypes.Type.ROSE_DELIGHT, false], [6, 6, SweetTypes.Type.ROSE_DELIGHT, false], [5, 7, SweetTypes.Type.ROSE_DELIGHT, false], [6, 7, SweetTypes.Type.ROSE_DELIGHT, false],
	]
	for item in layout:
		gs.board.set_cell(item[0], item[1], item[2], item[3])
	gs.guest_order.order_type = "sweet_lines"
	gs.guest_order.sweet_type = SweetTypes.Type.KUNAFA
	gs.guest_order.target = 2
	gs.guest_order.progress = 1
	gs._guest_view.set_guest_order(gs.guest_order)
	gs.tray_pieces = [
		PieceData.new("line_2h", SweetTypes.Type.KUNAFA, -1, false),
		PieceData.new("t4_0", SweetTypes.Type.ROSE_DELIGHT, 1, false),
		PieceData.new("sq_2x2", SweetTypes.Type.BAKLAVA, -1, false),
	]
	for i in range(3):
		gs._tray_slots[i].set_piece(gs.tray_pieces[i], false)
	# Show ghost preview completing row 2!
	gs._board_view.set_ghost(gs.tray_pieces[0], Vector2i(5, 2))
	gs._board_view.queue_redraw()
	await _snap("04_gameplay_ar.png")

	# 5. Gameplay in Ramadan Night + Colorblind patterns + Dallah FULL + Combo Callout & Rose Petals!
	GameState.set_setting("colorblind", true)
	ThemePalette.set_theme("ramadan_night")
	gs._board_view.clear_ghost()
	gs._dallah_view.set_charge(100.0)
	gs._dallah_view.display_charge = 100.0
	gs._effects.spawn_callout("ما شاء الله!", "+600  (x1.5)", gs._board_view.global_position + gs._board_view.size * 0.5, ThemePalette.col("gold_light"), true)
	gs._effects.spawn_rose_petal_fireworks(gs._board_view.global_position + gs._board_view.size * 0.5)
	await _snap("05_gameplay_ramadan_combo.png")

	# 6. Majlis Decorator screen (Desert Sunset)
	GameState.set_setting("colorblind", false)
	ThemePalette.set_theme("desert_sunset")
	_app._show_screen(_app._majlis_screen)
	await _snap("06_majlis_decorator.png")

	# 7. Guest Journey 60-Level Map (English)
	GameState.set_setting("language", "en")
	ThemePalette.set_theme("morning_majlis")
	GameState.save.data["journey_highest_unlocked"] = 6
	GameState.save.data["journey_completed"] = {"1": 940, "2": 1120, "3": 1480, "4": 1200, "5": 1650}
	_app._show_screen(_app._journey_screen)
	await _snap("07_journey_levels.png")

	# 8. Daily Tray Calendar with Gold Stamps (Arabic)
	GameState.set_setting("language", "ar")
	var dt := Time.get_date_dict_from_system()
	var y := int(dt["year"])
	var m := int(dt["month"])
	GameState.save.data["daily_stamps"] = {
		"%04d-%02d-03" % [y, m]: 1800,
		"%04d-%02d-11" % [y, m]: 2150,
		"%04d-%02d-18" % [y, m]: 1640,
		"%04d-%02d-24" % [y, m]: 2400,
	}
	_app._show_screen(_app._daily_screen)
	await _snap("08_daily_calendar.png")

	# 9. Settings Overlay (Arabic)
	_app._open_settings()
	await _snap("09_settings.png")

	print("All screenshots captured successfully!")
	get_tree().quit(0)
