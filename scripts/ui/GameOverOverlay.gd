class_name GameOverOverlay
extends Control

signal play_again_requested()
signal next_level_requested()
signal home_requested()

var _panel: PanelContainer
var _lbl_title: Label
var _lbl_score_caption: Label
var _lbl_score_big: Label
var _lbl_best_row: Label
var _lbl_lines_row: Label
var _lbl_coins_row: Label
var _btn_next: Button
var _btn_again: Button
var _btn_home: Button

var _target_score: int = 0
var _shown_score: float = 0.0
var _counting: bool = false
var _result_kind: String = "lose"
var _best_val: int = 0
var _lines_val: int = 0
var _coins_val: int = 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	L10n.language_changed.connect(func(_l): _refresh_labels())
	ThemePalette.theme_changed.connect(func(_t): _apply_styles())

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.10, 0.05, 0.02, 0.68)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	_panel.add_child(vbox)

	_lbl_title = Label.new()
	_lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_title.add_theme_font_override("font", UIStyle.font_display())
	_lbl_title.add_theme_font_size_override("font_size", 44)
	vbox.add_child(_lbl_title)

	# Big counting score plaque
	var score_box := PanelContainer.new()
	score_box.add_theme_stylebox_override("panel", UIStyle.make_wood_panel(20, 3))
	vbox.add_child(score_box)
	var sv := VBoxContainer.new()
	sv.alignment = BoxContainer.ALIGNMENT_CENTER
	sv.add_theme_constant_override("separation", 2)
	score_box.add_child(sv)

	_lbl_score_caption = Label.new()
	_lbl_score_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_score_caption.add_theme_font_override("font", UIStyle.font_medium())
	_lbl_score_caption.add_theme_font_size_override("font_size", 20)
	_lbl_score_caption.add_theme_color_override("font_color", ThemePalette.col("gold_light"))
	sv.add_child(_lbl_score_caption)

	_lbl_score_big = Label.new()
	_lbl_score_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_score_big.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_score_big.add_theme_font_size_override("font_size", 54)
	_lbl_score_big.add_theme_color_override("font_color", ThemePalette.col("text_light"))
	sv.add_child(_lbl_score_big)

	# Stats lines (Best, Lines Cleared, Coins)
	var stats_box := VBoxContainer.new()
	stats_box.add_theme_constant_override("separation", 8)
	vbox.add_child(stats_box)

	_lbl_best_row = _make_stat_label()
	stats_box.add_child(_lbl_best_row)
	_lbl_lines_row = _make_stat_label()
	stats_box.add_child(_lbl_lines_row)
	_lbl_coins_row = _make_stat_label()
	stats_box.add_child(_lbl_coins_row)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 6
	vbox.add_child(spacer)

	_btn_next = Button.new()
	_btn_next.visible = false
	_btn_next.pressed.connect(func(): emit_signal("next_level_requested"))
	vbox.add_child(_btn_next)

	_btn_again = Button.new()
	_btn_again.pressed.connect(func(): emit_signal("play_again_requested"))
	vbox.add_child(_btn_again)

	_btn_home = Button.new()
	_btn_home.pressed.connect(func(): emit_signal("home_requested"))
	vbox.add_child(_btn_home)

	_apply_styles()

func _make_stat_label() -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", UIStyle.font_bold())
	l.add_theme_font_size_override("font_size", 24)
	return l

func show_result(
	kind: String,
	final_score: int,
	best_score: int,
	lines_cleared: int,
	coins_earned: int,
	_is_new_best: bool,
	has_next_level: bool
) -> void:
	_result_kind = kind
	_target_score = final_score
	_best_val = best_score
	_lines_val = lines_cleared
	_coins_val = coins_earned
	_btn_next.visible = has_next_level

	if GameState.is_reduced_motion():
		_shown_score = float(final_score)
		_counting = false
	else:
		_shown_score = 0.0
		_counting = true

	_lbl_score_big.text = str(int(round(_shown_score)))
	_refresh_labels()
	visible = true

func _process(delta: float) -> void:
	if not visible or not _counting:
		return
	var step := maxf(float(_target_score) * 1.45, 220.0) * delta
	_shown_score = minf(float(_target_score), _shown_score + step)
	_lbl_score_big.text = str(int(round(_shown_score)))
	if _shown_score >= float(_target_score):
		_counting = false

func _apply_styles() -> void:
	_panel.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(26, 4))
	_lbl_title.add_theme_color_override("font_color", ThemePalette.col("wood_dark"))
	_lbl_best_row.add_theme_color_override("font_color", ThemePalette.col("text_dark"))
	_lbl_lines_row.add_theme_color_override("font_color", ThemePalette.col("text_dark"))
	_lbl_coins_row.add_theme_color_override("font_color", ThemePalette.col("gold_dark"))
	UIStyle.style_button(_btn_next, "pistachio", 28, 70)
	UIStyle.style_button(_btn_again, "gold", 28, 70)
	UIStyle.style_button(_btn_home, "wood", 26, 66)

func _refresh_labels() -> void:
	L10n.apply_layout_direction(_panel)
	if _result_kind == "journey_win":
		_lbl_title.text = L10n.tr_key("level_complete")
	elif _result_kind == "daily_win":
		_lbl_title.text = L10n.tr_key("daily_complete")
	else:
		_lbl_title.text = L10n.tr_key("game_over")

	_lbl_score_caption.text = L10n.tr_key("final_score")
	_lbl_best_row.text = "%s: %d" % [L10n.tr_key("best_score"), _best_val]
	_lbl_lines_row.text = "%s: %d" % [L10n.tr_key("lines"), _lines_val]
	_lbl_coins_row.text = "%s: +%d" % [L10n.tr_key("coins_earned"), _coins_val]
	_btn_next.text = L10n.tr_key("next_level")
	_btn_again.text = L10n.tr_key("play_again")
	_btn_home.text = L10n.tr_key("home")
