class_name MainMenu
extends Control

# Main Menu sitting gracefully over the live decorated Majlis room!
# Features: Best Score & Coins header, large Play, Continue (when autosaved round exists),
# Guest Journey (60 levels), Daily Tray, Majlis decorator, and Settings.

signal play_pressed()
signal continue_pressed()
signal journey_pressed()
signal daily_pressed()
signal majlis_pressed()
signal settings_pressed()

var _majlis_bg: MajlisScene
var _title_panel: PanelContainer
var _lbl_title_main: Label
var _lbl_title_sub: Label
var _lbl_best: Label
var _lbl_coins: Label
var _btn_play: Button
var _btn_continue: Button
var _btn_journey: Button
var _btn_daily: Button
var _btn_majlis: Button
var _btn_settings: Button
var _menu_card: PanelContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	L10n.language_changed.connect(func(_l): refresh())
	ThemePalette.theme_changed.connect(func(_t): _apply_styles())
	GameState.coins_changed.connect(func(_c): refresh())
	GameState.best_score_changed.connect(func(_b): refresh())

func _build_ui() -> void:
	# Decorated Majlis room appears LIVE behind the Main Menu!
	_majlis_bg = MajlisScene.new()
	_majlis_bg.show_floor_furniture = true
	add_child(_majlis_bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 34)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 18)
	margin.add_child(root_v)

	# Top bar: Best Score & Coins pills
	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 14)
	root_v.add_child(top_h)

	var best_p := PanelContainer.new()
	best_p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	best_p.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(18, 3))
	top_h.add_child(best_p)
	_lbl_best = Label.new()
	_lbl_best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_best.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_best.add_theme_font_size_override("font_size", 22)
	best_p.add_child(_lbl_best)

	var coin_p := PanelContainer.new()
	coin_p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coin_p.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(18, 3))
	top_h.add_child(coin_p)
	_lbl_coins = Label.new()
	_lbl_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_coins.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_coins.add_theme_font_size_override("font_size", 22)
	coin_p.add_child(_lbl_coins)

	# Ornate wooden & gold Title Plaque
	_title_panel = PanelContainer.new()
	root_v.add_child(_title_panel)
	var tv := VBoxContainer.new()
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 2)
	_title_panel.add_child(tv)

	_lbl_title_main = Label.new()
	_lbl_title_main.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_title_main.add_theme_font_override("font", UIStyle.font_display())
	_lbl_title_main.add_theme_font_size_override("font_size", 60)
	tv.add_child(_lbl_title_main)

	_lbl_title_sub = Label.new()
	_lbl_title_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_title_sub.add_theme_font_override("font", UIStyle.font_medium())
	_lbl_title_sub.add_theme_font_size_override("font_size", 21)
	tv.add_child(_lbl_title_sub)

	# Open breathing spacer so the arched Majlis window, lanterns, and dunes shine through!
	var window_spacer := Control.new()
	window_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	window_spacer.custom_minimum_size.y = 140
	root_v.add_child(window_spacer)

	# Action Card (semi-translucent parchment framing over lower Majlis carpet/table)
	_menu_card = PanelContainer.new()
	root_v.add_child(_menu_card)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 12)
	_menu_card.add_child(mv)

	# Continue button (visible whenever an autosaved Classic round exists!)
	_btn_continue = Button.new()
	_btn_continue.pressed.connect(func(): emit_signal("continue_pressed"))
	mv.add_child(_btn_continue)

	# Large Primary Play button
	_btn_play = Button.new()
	_btn_play.pressed.connect(func(): emit_signal("play_pressed"))
	mv.add_child(_btn_play)

	# 2-column grid for Guest Journey & Daily Tray
	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 12)
	mv.add_child(row1)

	_btn_journey = Button.new()
	_btn_journey.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_journey.pressed.connect(func(): emit_signal("journey_pressed"))
	row1.add_child(_btn_journey)

	_btn_daily = Button.new()
	_btn_daily.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_daily.pressed.connect(func(): emit_signal("daily_pressed"))
	row1.add_child(_btn_daily)

	# 2-column grid for Majlis & Settings
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 12)
	mv.add_child(row2)

	_btn_majlis = Button.new()
	_btn_majlis.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_majlis.pressed.connect(func(): emit_signal("majlis_pressed"))
	row2.add_child(_btn_majlis)

	_btn_settings = Button.new()
	_btn_settings.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_settings.pressed.connect(func(): emit_signal("settings_pressed"))
	row2.add_child(_btn_settings)

	_apply_styles()
	refresh()

func _apply_styles() -> void:
	_title_panel.add_theme_stylebox_override("panel", UIStyle.make_wood_panel(24, 3))
	var mc_sb := UIStyle.make_parchment_panel(26, 3)
	mc_sb.bg_color = Color(mc_sb.bg_color.r, mc_sb.bg_color.g, mc_sb.bg_color.b, 0.90)
	_menu_card.add_theme_stylebox_override("panel", mc_sb)

	_lbl_title_main.add_theme_color_override("font_color", ThemePalette.col("gold_light"))
	_lbl_title_sub.add_theme_color_override("font_color", ThemePalette.col("text_light"))
	_lbl_best.add_theme_color_override("font_color", ThemePalette.col("text_dark"))
	_lbl_coins.add_theme_color_override("font_color", ThemePalette.col("gold_dark"))

	UIStyle.style_button(_btn_continue, "pistachio", 30, 74)
	UIStyle.style_button(_btn_play, "gold", 32, 78)
	UIStyle.style_button(_btn_journey, "wood", 24, 68)
	UIStyle.style_button(_btn_daily, "wood", 24, 68)
	UIStyle.style_button(_btn_majlis, "parchment", 24, 66)
	UIStyle.style_button(_btn_settings, "parchment", 24, 66)

func refresh() -> void:
	L10n.apply_layout_direction(self)
	_lbl_title_main.text = L10n.tr_key("app_title")
	_lbl_title_sub.text = L10n.tr_key("app_subtitle")
	_lbl_best.text = "%s: %d" % [L10n.tr_key("best"), GameState.get_best_score()]
	_lbl_coins.text = "%s: %d" % [L10n.tr_key("coins"), GameState.get_coins()]

	_btn_continue.visible = GameState.save.has_active_classic_round()
	_btn_continue.text = L10n.tr_key("continue_game")
	_btn_play.text = L10n.tr_key("play")
	_btn_journey.text = L10n.tr_key("guest_journey")
	_btn_daily.text = L10n.tr_key("daily_tray")
	_btn_majlis.text = L10n.tr_key("majlis")
	_btn_settings.text = L10n.tr_key("settings")
	_majlis_bg.queue_redraw()
