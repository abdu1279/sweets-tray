class_name GameScreen
extends Control

# Complete live gameplay screen supporting Classic, Guest Journey (60 levels), Daily Tray, and Interactive Tutorial.

signal request_home()
signal request_open_settings()
signal request_next_journey_level(level_num: int)

var mode: String = "classic" # "classic", "journey", "daily", "tutorial"
var journey_level_num: int = 1
var journey_data: Dictionary = {}
var daily_date_key: String = ""
var daily_data: Dictionary = {}

var board: BoardModel
var generator: PieceGenerator
var tray_pieces: Array[PieceData] = []
var guest_order: GuestSystem.GuestOrder

var score: int = 0
var display_score: float = 0.0
var combo: int = 0
var lines_cleared_round: int = 0
var coins_earned_round: int = 0
var moves_played: int = 0
var orders_completed: int = 0
var goal_progress: int = 0
var round_ended: bool = false

# Tutorial state
var _tutorial_step: int = 0
var _tutorial_overlay: TutorialOverlay = null

# Drag state
var _dragging_slot: int = -1
var _dragging_piece: PieceData = null

# Gentle screen shake state
var _shake_amp: float = 0.0
var _shake_time: float = 0.0

# UI references
var _bg_majlis: MajlisScene
var _root_shake_container: Control
var _lbl_score_title: Label
var _lbl_score_val: Label
var _lbl_best_title: Label
var _lbl_best_val: Label
var _lbl_mode_badge: Label
var _lbl_coins_val: Label
var _btn_pause: Button
var _dallah_banner: PanelContainer
var _lbl_dallah_banner: Label
var _guest_view: GuestView
var _dallah_view: DallahView
var _board_view: BoardView
var _tray_slots: Array[TraySlotView] = []
var _floating_drag: FloatingDragPiece
var _effects: EffectsOverlay

var _pause_overlay: PauseOverlay
var _gameover_overlay: GameOverOverlay
var _prev_theme_before_mode: String = ""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	L10n.language_changed.connect(func(_l): _refresh_localized_ui())
	ThemePalette.theme_changed.connect(func(_t): _refresh_theme_styles())
	GameState.coins_changed.connect(func(c): _lbl_coins_val.text = str(c))

func start_session(p_mode: String, journey_lvl: int = 1, daily_date: String = "") -> void:
	_prev_theme_before_mode = String(GameState.save.data.get("theme", "morning_majlis"))
	round_ended = false
	_pause_overlay.visible = false
	_gameover_overlay.visible = false
	_dallah_view.set_pouring_mode(false)
	_dallah_view.set_rescue_needed(false)
	_board_view.set_dallah_mode(false)
	_board_view.tutorial_highlight_cells.clear()
	_dallah_banner.visible = false
	if _tutorial_overlay != null:
		_tutorial_overlay.queue_free()
		_tutorial_overlay = null

	board = BoardModel.new()
	score = 0
	display_score = 0.0
	combo = 0
	lines_cleared_round = 0
	coins_earned_round = 0
	moves_played = 0
	orders_completed = 0
	goal_progress = 0
	_dallah_view.set_charge(0.0)
	_dallah_view.display_charge = 0.0

	if p_mode == "continue" and GameState.save.has_active_classic_round():
		mode = "classic"
		_restore_classic_round(GameState.save.data["active_classic_round"])
	elif p_mode == "tutorial":
		mode = "tutorial"
		_start_tutorial()
	elif p_mode == "journey":
		mode = "journey"
		journey_level_num = clampi(journey_lvl, 1, JourneyLevels.TOTAL_LEVELS)
		journey_data = JourneyLevels.get_level(journey_level_num)
		ThemePalette.set_theme(String(journey_data["theme_id"]))
		generator = PieceGenerator.new(int(journey_data["seed"]))
		for c in journey_data["prefill"]:
			board.set_cell(int(c["x"]), int(c["y"]), int(c["sweet"]), bool(c.get("golden", false)))
		_board_view.board = board
		_update_journey_guest_header()
		_deal_new_tray_set(false)
	elif p_mode == "daily":
		mode = "daily"
		daily_date_key = daily_date if not daily_date.is_empty() else DailyTray.get_today_key()
		daily_data = DailyTray.build_daily_challenge(daily_date_key)
		ThemePalette.set_theme(String(daily_data["theme_id"]))
		generator = PieceGenerator.new(int(daily_data["seed"]))
		for c in daily_data["prefill"]:
			board.set_cell(int(c["x"]), int(c["y"]), int(c["sweet"]), bool(c.get("golden", false)))
		_board_view.board = board
		_update_daily_guest_header()
		_deal_new_tray_set(false)
	else:
		# Fresh Classic game
		mode = "classic"
		ThemePalette.set_theme(_prev_theme_before_mode)
		generator = PieceGenerator.new()
		_board_view.board = board
		guest_order = GuestSystem.create_next_order(generator.rng, -1, 0)
		_guest_view.set_guest_order(guest_order)
		_deal_new_tray_set(false)
		_autosave_if_classic()

	_refresh_localized_ui()
	_refresh_theme_styles()
	_refresh_slot_fit_indicators()
	_board_view.queue_redraw()

func _restore_classic_round(saved: Dictionary) -> void:
	ThemePalette.set_theme(_prev_theme_before_mode)
	generator = PieceGenerator.new()
	board.from_dict(saved.get("board", {}))
	_board_view.board = board
	score = int(saved.get("score", 0))
	display_score = float(score)
	combo = int(saved.get("combo", 0))
	lines_cleared_round = int(saved.get("lines_cleared", 0))
	coins_earned_round = int(saved.get("coins_earned", 0))
	moves_played = int(saved.get("moves_played", 0))
	orders_completed = int(saved.get("orders_completed", 0))
	_dallah_view.set_charge(float(saved.get("dallah_charge", 0.0)))
	_dallah_view.display_charge = _dallah_view.charge

	if saved.has("guest_order") and typeof(saved["guest_order"]) == TYPE_DICTIONARY:
		guest_order = GuestSystem.GuestOrder.from_dict(saved["guest_order"])
	else:
		guest_order = GuestSystem.create_next_order(generator.rng, -1, orders_completed)
	_guest_view.set_guest_order(guest_order)

	tray_pieces.clear()
	var sp: Array = saved.get("tray_pieces", [])
	for pd in sp:
		if typeof(pd) == TYPE_DICTIONARY:
			tray_pieces.append(PieceData.from_dict(pd))
	if tray_pieces.size() != 3 or _all_pieces_placed():
		_deal_new_tray_set(false)
	else:
		for i in range(3):
			_tray_slots[i].set_piece(tray_pieces[i], false)

func _build_ui() -> void:
	# Subtle warm Majlis wall backdrop (no floor furniture to keep board crystal clear)
	_bg_majlis = MajlisScene.new()
	_bg_majlis.show_floor_furniture = false
	add_child(_bg_majlis)

	_root_shake_container = Control.new()
	_root_shake_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_root_shake_container)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 20)
	_root_shake_container.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# --- TOP HUD BAR (Score, Best, Mode/Coins, Pause) ---
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	top_bar.custom_minimum_size.y = 80
	vbox.add_child(top_bar)

	# Score pill
	var score_panel := PanelContainer.new()
	score_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_panel.add_theme_stylebox_override("panel", UIStyle.make_wood_panel(16, 2))
	top_bar.add_child(score_panel)
	var sv := VBoxContainer.new()
	sv.alignment = BoxContainer.ALIGNMENT_CENTER
	sv.add_theme_constant_override("separation", 0)
	score_panel.add_child(sv)
	_lbl_score_title = Label.new()
	_lbl_score_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_score_title.add_theme_font_override("font", UIStyle.font_medium())
	_lbl_score_title.add_theme_font_size_override("font_size", 15)
	_lbl_score_title.add_theme_color_override("font_color", ThemePalette.col("gold_light"))
	sv.add_child(_lbl_score_title)
	_lbl_score_val = Label.new()
	_lbl_score_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_score_val.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_score_val.add_theme_font_size_override("font_size", 28)
	_lbl_score_val.add_theme_color_override("font_color", ThemePalette.col("text_light"))
	_lbl_score_val.text = "0"
	sv.add_child(_lbl_score_val)

	# Best / Mode pill
	var best_panel := PanelContainer.new()
	best_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	best_panel.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(16, 2))
	top_bar.add_child(best_panel)
	var bv := VBoxContainer.new()
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	bv.add_theme_constant_override("separation", 0)
	best_panel.add_child(bv)
	_lbl_best_title = Label.new()
	_lbl_best_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_best_title.add_theme_font_override("font", UIStyle.font_medium())
	_lbl_best_title.add_theme_font_size_override("font_size", 15)
	_lbl_best_title.add_theme_color_override("font_color", ThemePalette.col("text_muted"))
	bv.add_child(_lbl_best_title)
	_lbl_best_val = Label.new()
	_lbl_best_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_best_val.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_best_val.add_theme_font_size_override("font_size", 26)
	_lbl_best_val.add_theme_color_override("font_color", ThemePalette.col("text_dark"))
	bv.add_child(_lbl_best_val)

	# Coins & mode mini stack
	var coin_panel := PanelContainer.new()
	coin_panel.custom_minimum_size.x = 126
	coin_panel.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(16, 2))
	top_bar.add_child(coin_panel)
	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 0)
	coin_panel.add_child(cv)
	_lbl_mode_badge = Label.new()
	_lbl_mode_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_mode_badge.add_theme_font_override("font", UIStyle.font_medium())
	_lbl_mode_badge.add_theme_font_size_override("font_size", 14)
	_lbl_mode_badge.add_theme_color_override("font_color", ThemePalette.col("date"))
	cv.add_child(_lbl_mode_badge)
	_lbl_coins_val = Label.new()
	_lbl_coins_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_coins_val.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_coins_val.add_theme_font_size_override("font_size", 24)
	_lbl_coins_val.add_theme_color_override("font_color", ThemePalette.col("gold_dark"))
	cv.add_child(_lbl_coins_val)

	# Pause Button (large touch target)
	_btn_pause = Button.new()
	_btn_pause.text = "||"
	_btn_pause.custom_minimum_size = Vector2(68, 68)
	UIStyle.style_button(_btn_pause, "wood", 24, 68)
	_btn_pause.pressed.connect(_on_pause_pressed)
	top_bar.add_child(_btn_pause)

	# --- GUEST + DALLAH ROW ---
	var mid_hud := HBoxContainer.new()
	mid_hud.add_theme_constant_override("separation", 10)
	mid_hud.custom_minimum_size.y = 126
	vbox.add_child(mid_hud)

	_guest_view = GuestView.new()
	_guest_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_hud.add_child(_guest_view)

	_dallah_view = DallahView.new()
	_dallah_view.dallah_tapped.connect(_on_dallah_tapped)
	mid_hud.add_child(_dallah_view)

	# Dallah pour instruction banner (shown only when pouring or rescue needed)
	_dallah_banner = PanelContainer.new()
	_dallah_banner.visible = false
	_dallah_banner.add_theme_stylebox_override("panel", UIStyle.make_wood_panel(14, 2))
	vbox.add_child(_dallah_banner)
	_lbl_dallah_banner = Label.new()
	_lbl_dallah_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_dallah_banner.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_dallah_banner.add_theme_font_size_override("font_size", 20)
	_lbl_dallah_banner.add_theme_color_override("font_color", ThemePalette.col("gold_light"))
	_dallah_banner.add_child(_lbl_dallah_banner)

	# --- 8x8 BRASS SWEETS TRAY ---
	var board_center := CenterContainer.new()
	board_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(board_center)

	_board_view = BoardView.new()
	_board_view.custom_minimum_size = Vector2(648, 648)
	_board_view.dallah_target_clicked.connect(_on_dallah_target_clicked)
	board_center.add_child(_board_view)

	# --- LOWER 3-PIECE SERVING TRAY ---
	var tray_panel := PanelContainer.new()
	tray_panel.custom_minimum_size.y = 198
	tray_panel.add_theme_stylebox_override("panel", UIStyle.make_wood_panel(22, 3))
	vbox.add_child(tray_panel)

	var tray_hbox := HBoxContainer.new()
	tray_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	tray_hbox.add_theme_constant_override("separation", 12)
	tray_panel.add_child(tray_hbox)

	for i in range(3):
		var slot := TraySlotView.new()
		slot.slot_index = i
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot.drag_started.connect(_on_slot_drag_started)
		slot.drag_moved.connect(_on_slot_drag_moved)
		slot.drag_ended.connect(_on_slot_drag_ended)
		tray_hbox.add_child(slot)
		_tray_slots.append(slot)

	# --- FLOATING DRAG PIECE & NON-BLOCKING FX OVERLAY ---
	_floating_drag = FloatingDragPiece.new()
	add_child(_floating_drag)

	_effects = EffectsOverlay.new()
	add_child(_effects)

	# --- PAUSE & GAME OVER OVERLAYS ---
	_pause_overlay = PauseOverlay.new()
	_pause_overlay.visible = false
	_pause_overlay.resumed.connect(func(): _pause_overlay.visible = false)
	_pause_overlay.restarted.connect(_on_restart_requested)
	_pause_overlay.settings_requested.connect(func(): emit_signal("request_open_settings"))
	_pause_overlay.home_requested.connect(_on_home_requested)
	add_child(_pause_overlay)

	_gameover_overlay = GameOverOverlay.new()
	_gameover_overlay.visible = false
	_gameover_overlay.play_again_requested.connect(_on_restart_requested)
	_gameover_overlay.next_level_requested.connect(func(): emit_signal("request_next_journey_level", journey_level_num + 1))
	_gameover_overlay.home_requested.connect(_on_home_requested)
	add_child(_gameover_overlay)

func _process(delta: float) -> void:
	if absf(display_score - float(score)) > 0.5:
		display_score = lerpf(display_score, float(score), minf(1.0, delta * 12.0))
		_lbl_score_val.text = str(int(round(display_score)))
	else:
		_lbl_score_val.text = str(score)

	# Gentle damped screen shake on big combos
	if _shake_time > 0.0 and not GameState.is_reduced_motion():
		_shake_time = maxf(0.0, _shake_time - delta)
		var mag := _shake_amp * (_shake_time / 0.28)
		_root_shake_container.position = Vector2(randf_range(-mag, mag), randf_range(-mag, mag))
	else:
		_root_shake_container.position = Vector2.ZERO

func _trigger_gentle_shake(amp: float = 6.0) -> void:
	if GameState.is_reduced_motion():
		return
	_shake_amp = maxf(_shake_amp, amp)
	_shake_time = 0.28

func _on_slot_drag_started(slot_idx: int, p: PieceData, gpos: Vector2) -> void:
	if round_ended:
		return
	if _board_view.dallah_mode:
		_board_view.set_dallah_mode(false)
		_dallah_view.set_pouring_mode(false)
		_update_dallah_banner()
	_dragging_slot = slot_idx
	_dragging_piece = p
	_floating_drag.start_drag(p, _board_view.get_cell_size(), gpos)
	_update_drag_preview()

func _on_slot_drag_moved(_slot_idx: int, _p: PieceData, gpos: Vector2) -> void:
	if _dragging_piece == null:
		return
	_floating_drag.update_drag(gpos)
	_update_drag_preview()

func _update_drag_preview() -> void:
	if _dragging_piece == null:
		_board_view.clear_ghost()
		return
	var origin := _board_view.global_to_grid_origin(_floating_drag.get_floating_center_global(), _dragging_piece)
	_board_view.set_ghost(_dragging_piece, origin)

func _on_slot_drag_ended(slot_idx: int, p: PieceData, _gpos: Vector2) -> void:
	if _dragging_piece == null:
		return
	var float_center := _floating_drag.get_floating_center_global()
	var origin := _board_view.global_to_grid_origin(float_center, p)
	_floating_drag.stop_drag()
	_board_view.clear_ghost()
	_dragging_slot = -1
	_dragging_piece = null

	if board.can_place_piece(p, origin):
		_execute_placement(slot_idx, p, origin)
	else:
		AudioManager.play_invalid()
		_tray_slots[slot_idx].play_invalid_return(float_center)

func _execute_placement(slot_idx: int, p: PieceData, origin: Vector2i) -> void:
	var res := board.place_piece(p, origin, combo)
	if not bool(res.get("ok", false)):
		return

	moves_played += 1
	combo = int(res["next_combo"])
	var sc_info: Dictionary = res["score_info"]
	var pts_gained := int(sc_info["total_points"])
	score += pts_gained

	# Squash-bounce & sugar dust on placed cells
	var placed_pos: Array[Vector2i] = res["placed_positions"]
	_board_view.trigger_drop_bounce(placed_pos)
	var dust_globals: Array[Vector2] = []
	for pp in placed_pos:
		dust_globals.append(_board_view.get_cell_global_center(pp.x, pp.y))
	_effects.spawn_sugar_dust(dust_globals)
	AudioManager.play_place()

	var board_mid_global := _board_view.global_position + _board_view.size * 0.5
	var lines_n := int(sc_info["lines_count"])

	if lines_n > 0:
		lines_cleared_round += lines_n
		GameState.record_lines_cleared(lines_n)
		AudioManager.play_clear_combo(combo, lines_n)

		# Charge Dallah with combos & line clears
		if mode != "tutorial":
			var charge_gain := ScoreEngine.calculate_dallah_charge(lines_n, combo)
			_dallah_view.set_charge(_dallah_view.charge + charge_gain)

		# Wave-hopping sweets flying to Guest's plate (non-blocking!)
		var wave_entries: Array = []
		for ce in res["cleared_cells"]:
			var cp: Vector2i = ce["pos"]
			wave_entries.append({
				"global_pos": _board_view.get_cell_global_center(cp.x, cp.y),
				"sweet_type": int(ce["sweet_type"]),
			})
		_effects.spawn_clear_wave_to_guest(
			wave_entries,
			_board_view,
			_board_view.get_cell_size(),
			_guest_view.get_plate_global_center(),
			func(st: int): _guest_view.receive_sweet_on_plate(st)
		)

		# Combo & bonus Arabic callouts + gentle screen shake
		var sub := "+%d" % pts_gained
		if combo >= 2:
			sub += "  (x%.1f)" % float(sc_info["combo_multiplier"])
		var callout_text := ""
		var is_big := (combo >= 2 or lines_n >= 2)
		if combo >= 4:
			callout_text = L10n.tr_key("combo_4")
		elif combo == 3:
			callout_text = L10n.tr_key("combo_3")
		elif combo == 2:
			callout_text = L10n.tr_key("combo_2")
		elif lines_n >= 2:
			callout_text = L10n.tr_key("combo_1")

		if int(sc_info["single_type_count"]) > 0:
			var pure := L10n.tr_key("pure_line")
			callout_text = pure if callout_text.is_empty() else (callout_text + "  " + pure)
			is_big = true

		if not callout_text.is_empty():
			_effects.spawn_callout(callout_text, sub, board_mid_global + Vector2(0, -30), ThemePalette.col("gold_light"), is_big)
			_trigger_gentle_shake(4.5 + minf(6.0, float(combo + lines_n) * 1.4))
		else:
			_effects.spawn_callout("+%d" % pts_gained, "", board_mid_global, ThemePalette.col("gold_light"), false)

		# Process Guest Order / Journey Goal / Daily Goal
		_process_mode_goals(res["line_details"])

	# Golden Date Cascade!
	if bool(res["golden_triggered"]):
		AudioManager.play_golden_date()
		var origins: Array[Vector2i] = res["golden_origins"]
		var origin_g := _board_view.get_cell_global_center(origins[0].x, origins[0].y) if not origins.is_empty() else board_mid_global
		var extra_globals: Array[Vector2] = []
		var extra_wave: Array = []
		for ge in res["golden_extra_cells"]:
			var gp: Vector2i = ge["pos"]
			var gpos := _board_view.get_cell_global_center(gp.x, gp.y)
			extra_globals.append(gpos)
			extra_wave.append({"global_pos": gpos, "sweet_type": int(ge["sweet_type"])})
		_effects.spawn_golden_date_burst(origin_g, extra_globals)
		if not extra_wave.is_empty():
			_effects.spawn_clear_wave_to_guest(
				extra_wave,
				_board_view,
				_board_view.get_cell_size(),
				_guest_view.get_plate_global_center(),
				func(st: int): _guest_view.receive_sweet_on_plate(st)
			)
		_effects.spawn_callout(L10n.tr_key("golden_date_burst"), "", board_mid_global + Vector2(0, -90), Color("#FFE580"), true)
		_trigger_gentle_shake(7.5)

	# Perfect Clear Fireworks of Rose Petals!
	if bool(res["is_perfect_clear"]):
		AudioManager.play_perfect_clear()
		coins_earned_round += 30
		GameState.add_coins(30)
		_effects.spawn_rose_petal_fireworks(board_mid_global)
		_effects.spawn_callout(L10n.tr_key("perfect_clear"), "+30 " + L10n.tr_key("coins"), board_mid_global + Vector2(0, 45), Color("#F6B8C8"), true)
		_trigger_gentle_shake(8.5)

	# Update best score in Classic
	if mode == "classic":
		GameState.update_best_score(score)
		_lbl_best_val.text = str(GameState.get_best_score())

	# Tutorial step advancement
	if mode == "tutorial":
		_advance_tutorial_after_place()
		return

	# Check Journey / Daily score goals even on non-line moves
	if mode == "journey" or mode == "daily":
		_check_score_goal_completion()
		if round_ended:
			return

	# Deal new 3 pieces if all 3 placed
	if _all_pieces_placed():
		_deal_new_tray_set(true)

	_refresh_slot_fit_indicators()
	_check_rescue_or_game_over()
	_autosave_if_classic()
	_board_view.queue_redraw()

func _process_mode_goals(line_details: Array) -> void:
	if mode == "classic":
		if guest_order != null:
			var gained := guest_order.apply_lines(line_details)
			if gained > 0:
				_guest_view.queue_redraw()
			if guest_order.is_completed():
				var reward := guest_order.coin_reward
				coins_earned_round += reward
				orders_completed += 1
				GameState.add_coins(reward)
				AudioManager.play_guest_happy()
				_guest_view.trigger_happy_reaction(reward)
				# Spawn next guest smoothly after happy beat (non-blocking!)
				var prev_idx := guest_order.guest_index
				var next_o := GuestSystem.create_next_order(generator.rng, prev_idx, orders_completed)
				guest_order = next_o
				get_tree().create_timer(1.4).timeout.connect(func():
					if is_instance_valid(self) and mode == "classic" and not round_ended:
						_guest_view.set_guest_order(guest_order)
				)
	elif mode == "journey":
		var gtype := String(journey_data["goal_type"])
		var gsweet := int(journey_data["goal_sweet"])
		for ld in line_details:
			if gtype == "any_lines":
				goal_progress += 1
			elif gtype == "sweet_lines":
				if int(ld["counts"].get(gsweet, 0)) >= GuestSystem.SWEET_LINE_THRESHOLD:
					goal_progress += 1
			elif gtype == "single_type" and bool(ld["single_type"]):
				goal_progress += 1
		_update_journey_guest_header()
		if goal_progress >= int(journey_data["goal_target"]):
			_finish_journey_win()
	elif mode == "daily":
		var gtype := String(daily_data["goal_type"])
		var gsweet := int(daily_data["goal_sweet"])
		for ld in line_details:
			if gtype == "any_lines":
				goal_progress += 1
			elif gtype == "sweet_lines":
				if int(ld["counts"].get(gsweet, 0)) >= GuestSystem.SWEET_LINE_THRESHOLD:
					goal_progress += 1
		_update_daily_guest_header()
		if goal_progress >= int(daily_data["goal_target"]):
			_finish_daily_win()

func _check_score_goal_completion() -> void:
	if mode == "journey" and String(journey_data["goal_type"]) == "score":
		goal_progress = score
		_update_journey_guest_header()
		if score >= int(journey_data["goal_target"]):
			_finish_journey_win()
	elif mode == "daily" and String(daily_data["goal_type"]) == "score":
		goal_progress = score
		_update_daily_guest_header()
		if score >= int(daily_data["goal_target"]):
			_finish_daily_win()

func _on_dallah_tapped() -> void:
	if round_ended:
		return
	if not _dallah_view.is_full():
		return
	var next_mode := not _board_view.dallah_mode
	_board_view.set_dallah_mode(next_mode)
	_dallah_view.set_pouring_mode(next_mode)
	_update_dallah_banner()

func _on_dallah_target_clicked(center_cell: Vector2i) -> void:
	if round_ended or not _dallah_view.is_full():
		return
	var pour_res := board.pour_dallah_3x3(center_cell)
	_dallah_view.set_charge(0.0)
	_dallah_view.set_pouring_mode(false)
	_dallah_view.set_rescue_needed(false)
	_board_view.set_dallah_mode(false)
	_update_dallah_banner()

	var center_global := _board_view.get_cell_global_center(pour_res["center"].x, pour_res["center"].y)
	AudioManager.play_coffee_pour()
	_effects.spawn_coffee_pour(center_global)
	_trigger_gentle_shake(5.0)

	var pts := int(pour_res["points"])
	score += pts
	if pts > 0:
		_effects.spawn_callout("+%d" % pts, "", center_global, ThemePalette.col("gold_light"), false)

	if bool(pour_res["golden_triggered"]):
		AudioManager.play_golden_date()
		var extra_globals: Array[Vector2] = []
		for ge in pour_res["golden_extra_cells"]:
			var gp: Vector2i = ge["pos"]
			extra_globals.append(_board_view.get_cell_global_center(gp.x, gp.y))
		_effects.spawn_golden_date_burst(center_global, extra_globals)

	if bool(pour_res["is_perfect_clear"]):
		AudioManager.play_perfect_clear()
		coins_earned_round += 30
		GameState.add_coins(30)
		_effects.spawn_rose_petal_fireworks(center_global)
		_effects.spawn_callout(L10n.tr_key("perfect_clear"), "+30 " + L10n.tr_key("coins"), center_global, Color("#F6B8C8"), true)

	if mode == "tutorial" and _tutorial_step == 3:
		_tutorial_step = 4
		_board_view.tutorial_highlight_cells.clear()
		_tutorial_overlay.set_step(4)
		AudioManager.play_guest_happy()
		_guest_view.trigger_happy_reaction(25)
		_effects.spawn_rose_petal_fireworks(_board_view.global_position + _board_view.size * 0.5)
		_board_view.queue_redraw()
		return

	if mode == "classic":
		GameState.update_best_score(score)
		_lbl_best_val.text = str(GameState.get_best_score())
	elif mode == "journey" or mode == "daily":
		_check_score_goal_completion()
		if round_ended:
			return

	_refresh_slot_fit_indicators()
	_check_rescue_or_game_over()
	_autosave_if_classic()
	_board_view.queue_redraw()

func _deal_new_tray_set(animate: bool) -> void:
	var diff_score := score
	var pref_sweet := SweetTypes.Type.NONE
	if mode == "classic" and guest_order != null and guest_order.order_type == "sweet_lines":
		pref_sweet = guest_order.sweet_type
	elif mode == "journey":
		diff_score = int(journey_data.get("difficulty_score", 0)) + score
		pref_sweet = int(journey_data.get("goal_sweet", SweetTypes.Type.NONE))
	elif mode == "daily":
		diff_score = 900 + score
		pref_sweet = int(daily_data.get("goal_sweet", SweetTypes.Type.NONE))

	tray_pieces = generator.generate_set(board, diff_score, true, pref_sweet, moves_played)
	for i in range(3):
		_tray_slots[i].set_piece(tray_pieces[i], animate)

func _all_pieces_placed() -> bool:
	for p in tray_pieces:
		if p != null and not p.placed:
			return false
	return true

func _refresh_slot_fit_indicators() -> void:
	for i in range(mini(3, tray_pieces.size())):
		var p := tray_pieces[i]
		var fits := p != null and not p.placed and board.has_any_valid_placement_for_piece(p)
		_tray_slots[i].set_fitting(fits)

func _check_rescue_or_game_over() -> void:
	var any_move := board.has_any_legal_move(tray_pieces)
	var dallah_full := _dallah_view.is_full()
	if not any_move and dallah_full:
		_dallah_view.set_rescue_needed(true)
		_update_dallah_banner()
		return
	_dallah_view.set_rescue_needed(false)
	_update_dallah_banner()

	if board.is_game_over(tray_pieces, dallah_full):
		round_ended = true
		if mode == "classic":
			GameState.save.clear_active_classic_round()
			var bonus_coins := maxi(5, int(score / 120))
			coins_earned_round += bonus_coins
			GameState.add_coins(bonus_coins)
		AudioManager.play_sfx("game_over", 1.0, -2.0)
		_gameover_overlay.show_result(
			"lose",
			score,
			GameState.get_best_score(),
			lines_cleared_round,
			coins_earned_round,
			false,
			false
		)

func _finish_journey_win() -> void:
	round_ended = true
	var earned := GameState.save.record_journey_win(journey_level_num, score, int(journey_data["coin_reward"]))
	coins_earned_round += earned
	GameState.emit_signal("coins_changed", GameState.get_coins())
	AudioManager.play_perfect_clear()
	_guest_view.trigger_happy_reaction(earned)
	_effects.spawn_rose_petal_fireworks(_board_view.global_position + _board_view.size * 0.5)
	_gameover_overlay.show_result(
		"journey_win",
		score,
		int(GameState.save.data["journey_completed"].get(str(journey_level_num), score)),
		lines_cleared_round,
		coins_earned_round,
		false,
		journey_level_num < JourneyLevels.TOTAL_LEVELS
	)

func _finish_daily_win() -> void:
	round_ended = true
	var earned := GameState.save.record_daily_win(daily_date_key, score, int(daily_data["coin_reward"]))
	coins_earned_round += earned
	GameState.emit_signal("coins_changed", GameState.get_coins())
	AudioManager.play_perfect_clear()
	_guest_view.trigger_happy_reaction(earned)
	_effects.spawn_rose_petal_fireworks(_board_view.global_position + _board_view.size * 0.5)
	_gameover_overlay.show_result(
		"daily_win",
		score,
		score,
		lines_cleared_round,
		coins_earned_round,
		false,
		false
	)

func _autosave_if_classic() -> void:
	if mode != "classic" or round_ended:
		return
	var pieces_arr: Array = []
	for p in tray_pieces:
		pieces_arr.append(p.to_dict())
	GameState.save.save_classic_round({
		"board": board.to_dict(),
		"tray_pieces": pieces_arr,
		"guest_order": guest_order.to_dict() if guest_order != null else {},
		"score": score,
		"combo": combo,
		"lines_cleared": lines_cleared_round,
		"coins_earned": coins_earned_round,
		"moves_played": moves_played,
		"orders_completed": orders_completed,
		"dallah_charge": _dallah_view.charge,
	})

# --- INTERACTIVE TUTORIAL (< 1 MINUTE) ---
func _start_tutorial() -> void:
	ThemePalette.set_theme("morning_majlis")
	generator = PieceGenerator.new(101)
	_tutorial_step = 1
	board.clear_board()
	# Row 4 has 5 Baklava cells with a 3-cell gap at x=3,4,5
	for x in [0, 1, 2, 6, 7]:
		board.set_cell(x, 4, SweetTypes.Type.BAKLAVA)
	_board_view.board = board
	_board_view.tutorial_highlight_cells = [Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4)]

	guest_order = GuestSystem.GuestOrder.new()
	guest_order.guest_index = 0
	guest_order.order_type = "sweet_lines"
	guest_order.sweet_type = SweetTypes.Type.KUNAFA
	guest_order.target = 1
	guest_order.coin_reward = 25
	_guest_view.set_guest_order(guest_order)

	tray_pieces = [
		PieceData.new("line_3h", SweetTypes.Type.BAKLAVA, -1, false),
		PieceData.new("dot_1", SweetTypes.Type.BAKLAVA, -1, true),
		PieceData.new("dot_1", SweetTypes.Type.BAKLAVA, -1, true),
	]
	for i in range(3):
		_tray_slots[i].set_piece(tray_pieces[i], i == 0)

	_tutorial_overlay = TutorialOverlay.new()
	_tutorial_overlay.tutorial_finished.connect(func(): start_session("classic"))
	_tutorial_overlay.tutorial_skipped.connect(func(): start_session("classic"))
	add_child(_tutorial_overlay)
	_tutorial_overlay.set_step(1)

func _advance_tutorial_after_place() -> void:
	if _tutorial_step == 1:
		_tutorial_step = 2
		board.clear_board()
		# Row 3 filled with 6 Kunafa cells, gap at x=3,4
		for x in [0, 1, 2, 5, 6, 7]:
			board.set_cell(x, 3, SweetTypes.Type.KUNAFA)
		_board_view.tutorial_highlight_cells = [Vector2i(3, 3), Vector2i(4, 3)]
		tray_pieces = [
			PieceData.new("dot_1", SweetTypes.Type.KUNAFA, -1, true),
			PieceData.new("line_2h", SweetTypes.Type.KUNAFA, -1, false),
			PieceData.new("dot_1", SweetTypes.Type.KUNAFA, -1, true),
		]
		for i in range(3):
			_tray_slots[i].set_piece(tray_pieces[i], i == 1)
		_dallah_view.set_charge(60.0)
		_tutorial_overlay.set_step(2)
	elif _tutorial_step == 2:
		_tutorial_step = 3
		guest_order.progress = 1
		AudioManager.play_guest_happy()
		_guest_view.trigger_happy_reaction(25)
		board.clear_board()
		# 3x3 cluster in center ready for Dallah pour!
		for y in range(2, 5):
			for x in range(2, 5):
				board.set_cell(x, y, SweetTypes.Type.MAAMOUL if (x + y) % 2 == 0 else SweetTypes.Type.LUQAIMAT)
		_board_view.tutorial_highlight_cells = [Vector2i(3, 3)]
		tray_pieces = [
			PieceData.new("dot_1", SweetTypes.Type.MAAMOUL, -1, true),
			PieceData.new("dot_1", SweetTypes.Type.MAAMOUL, -1, true),
			PieceData.new("dot_1", SweetTypes.Type.MAAMOUL, -1, true),
		]
		for i in range(3):
			_tray_slots[i].set_piece(tray_pieces[i], false)
		_dallah_view.set_charge(100.0)
		_dallah_view.set_rescue_needed(true)
		_tutorial_overlay.set_step(3)
	_board_view.queue_redraw()

func _update_journey_guest_header() -> void:
	var txt := JourneyLevels.get_goal_text(journey_data, goal_progress, L10n.lang)
	_guest_view.set_custom_goal(
		int(journey_data["guest_index"]),
		txt,
		int(journey_data["goal_sweet"]),
		int(journey_data["coin_reward"])
	)

func _update_daily_guest_header() -> void:
	var txt := JourneyLevels.get_goal_text(daily_data, goal_progress, L10n.lang)
	_guest_view.set_custom_goal(
		int(daily_data["guest_index"]),
		txt,
		int(daily_data["goal_sweet"]),
		int(daily_data["coin_reward"])
	)

func _update_dallah_banner() -> void:
	if _board_view.dallah_mode:
		_dallah_banner.visible = true
		_lbl_dallah_banner.text = L10n.tr_key("dallah_pick_cell")
	elif _dallah_view.rescue_needed and _dallah_view.is_full():
		_dallah_banner.visible = true
		_lbl_dallah_banner.text = L10n.tr_key("dallah_rescue")
	else:
		_dallah_banner.visible = false

func _on_pause_pressed() -> void:
	_pause_overlay.refresh()
	_pause_overlay.visible = true

func _on_restart_requested() -> void:
	_pause_overlay.visible = false
	_gameover_overlay.visible = false
	if mode == "classic":
		GameState.save.clear_active_classic_round()
		start_session("classic")
	elif mode == "journey":
		start_session("journey", journey_level_num)
	elif mode == "daily":
		start_session("daily", 1, daily_date_key)
	else:
		start_session("tutorial")

func _on_home_requested() -> void:
	_pause_overlay.visible = false
	_gameover_overlay.visible = false
	# Restore user's equipped Majlis theme when leaving Journey/Daily
	ThemePalette.set_theme(String(GameState.save.data.get("theme", "morning_majlis")))
	emit_signal("request_home")

func _refresh_localized_ui() -> void:
	L10n.apply_layout_direction(self)
	_lbl_score_title.text = L10n.tr_key("score")
	_lbl_best_title.text = L10n.tr_key("best")
	_lbl_best_val.text = str(GameState.get_best_score())
	_lbl_coins_val.text = str(GameState.get_coins())
	if mode == "journey":
		_lbl_mode_badge.text = L10n.tr_key("level_n") % journey_level_num
		_update_journey_guest_header()
	elif mode == "daily":
		_lbl_mode_badge.text = L10n.tr_key("daily_tray")
		_update_daily_guest_header()
	else:
		_lbl_mode_badge.text = L10n.tr_key("classic_mode")
	_update_dallah_banner()

func _refresh_theme_styles() -> void:
	UIStyle.style_button(_btn_pause, "wood", 24, 68)
	_dallah_banner.add_theme_stylebox_override("panel", UIStyle.make_wood_panel(14, 2))
