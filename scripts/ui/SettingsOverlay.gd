class_name SettingsOverlay
extends Control

# Settings panel: Music, Sound, Vibration, Language (AR/EN), Reduced Motion,
# Colorblind Patterns, Replay Tutorial, and Reset Progress with 2-step confirmation.

signal closed()
signal tutorial_requested()

var _panel: PanelContainer
var _lbl_title: Label
var _rows: Dictionary = {}
var _btn_tutorial: Button
var _btn_reset: Button
var _btn_close: Button

# Confirmation dialog
var _confirm_modal: Control
var _confirm_panel: PanelContainer
var _lbl_confirm_title: Label
var _lbl_confirm_body: Label
var _btn_confirm_yes: Button
var _btn_confirm_no: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	L10n.language_changed.connect(func(_l): refresh())
	ThemePalette.theme_changed.connect(func(_t): _apply_styles())

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.10, 0.05, 0.02, 0.65)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(610, 0)
	center.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_panel.add_child(vbox)

	_lbl_title = Label.new()
	_lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_title.add_theme_font_override("font", UIStyle.font_display())
	_lbl_title.add_theme_font_size_override("font_size", 40)
	vbox.add_child(_lbl_title)

	_add_toggle_row(vbox, "music", func(): GameState.set_setting("music", not bool(GameState.get_setting("music", true))))
	_add_toggle_row(vbox, "sound", func(): GameState.set_setting("sound", not bool(GameState.get_setting("sound", true))))
	_add_toggle_row(vbox, "vibration", func(): GameState.set_setting("vibration", not bool(GameState.get_setting("vibration", true))))
	_add_toggle_row(vbox, "language", func():
		var next_l := "en" if L10n.lang == "ar" else "ar"
		GameState.set_setting("language", next_l)
	)
	_add_toggle_row(vbox, "reduced_motion", func(): GameState.set_setting("reduced_motion", not bool(GameState.get_setting("reduced_motion", false))))
	_add_toggle_row(vbox, "colorblind", func(): GameState.set_setting("colorblind", not bool(GameState.get_setting("colorblind", false))))

	var sep := Control.new()
	sep.custom_minimum_size.y = 6
	vbox.add_child(sep)

	_btn_tutorial = Button.new()
	_btn_tutorial.pressed.connect(func():
		visible = false
		emit_signal("tutorial_requested")
	)
	vbox.add_child(_btn_tutorial)

	_btn_reset = Button.new()
	_btn_reset.pressed.connect(func():
		_confirm_modal.visible = true
	)
	vbox.add_child(_btn_reset)

	_btn_close = Button.new()
	_btn_close.pressed.connect(func():
		visible = false
		emit_signal("closed")
	)
	vbox.add_child(_btn_close)

	# Confirmation modal for Reset Progress
	_confirm_modal = Control.new()
	_confirm_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_modal.visible = false
	_confirm_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_confirm_modal)

	var cdim := ColorRect.new()
	cdim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cdim.color = Color(0.08, 0.04, 0.01, 0.72)
	_confirm_modal.add_child(cdim)

	var ccenter := CenterContainer.new()
	ccenter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_modal.add_child(ccenter)

	_confirm_panel = PanelContainer.new()
	_confirm_panel.custom_minimum_size = Vector2(540, 0)
	ccenter.add_child(_confirm_panel)

	var cvbox := VBoxContainer.new()
	cvbox.add_theme_constant_override("separation", 14)
	_confirm_panel.add_child(cvbox)

	_lbl_confirm_title = Label.new()
	_lbl_confirm_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_confirm_title.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_confirm_title.add_theme_font_size_override("font_size", 30)
	cvbox.add_child(_lbl_confirm_title)

	_lbl_confirm_body = Label.new()
	_lbl_confirm_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_confirm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_confirm_body.add_theme_font_override("font", UIStyle.font_medium())
	_lbl_confirm_body.add_theme_font_size_override("font_size", 22)
	cvbox.add_child(_lbl_confirm_body)

	var chbox := HBoxContainer.new()
	chbox.add_theme_constant_override("separation", 14)
	cvbox.add_child(chbox)

	_btn_confirm_no = Button.new()
	_btn_confirm_no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_confirm_no.pressed.connect(func(): _confirm_modal.visible = false)
	chbox.add_child(_btn_confirm_no)

	_btn_confirm_yes = Button.new()
	_btn_confirm_yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_confirm_yes.pressed.connect(func():
		GameState.reset_all_progress()
		_confirm_modal.visible = false
		refresh()
	)
	chbox.add_child(_btn_confirm_yes)

	_apply_styles()
	refresh()

func _add_toggle_row(parent: VBoxContainer, key: String, on_pressed: Callable) -> void:
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	parent.add_child(hbox)

	var lbl := Label.new()
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", UIStyle.font_bold())
	lbl.add_theme_font_size_override("font_size", 23)
	hbox.add_child(lbl)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(168, 54)
	btn.pressed.connect(func():
		on_pressed.call()
		refresh()
	)
	hbox.add_child(btn)

	_rows[key] = {"label": lbl, "button": btn}

func _apply_styles() -> void:
	_panel.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(26, 4))
	_confirm_panel.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(24, 4))
	_lbl_title.add_theme_color_override("font_color", ThemePalette.col("wood_dark"))
	_lbl_confirm_title.add_theme_color_override("font_color", ThemePalette.col("danger_pulse"))
	_lbl_confirm_body.add_theme_color_override("font_color", ThemePalette.col("text_dark"))

	for k in _rows.keys():
		var lbl: Label = _rows[k]["label"]
		lbl.add_theme_color_override("font_color", ThemePalette.col("text_dark"))

	UIStyle.style_button(_btn_tutorial, "gold", 23, 58)
	UIStyle.style_button(_btn_reset, "danger", 23, 58)
	UIStyle.style_button(_btn_close, "wood", 26, 64)
	UIStyle.style_button(_btn_confirm_no, "parchment", 23, 58)
	UIStyle.style_button(_btn_confirm_yes, "danger", 23, 58)

func refresh() -> void:
	L10n.apply_layout_direction(_panel)
	L10n.apply_layout_direction(_confirm_panel)
	_lbl_title.text = L10n.tr_key("settings")
	_btn_tutorial.text = L10n.tr_key("replay_tutorial")
	_btn_reset.text = L10n.tr_key("reset_progress")
	_btn_close.text = L10n.tr_key("close")
	_lbl_confirm_title.text = L10n.tr_key("reset_confirm_title")
	_lbl_confirm_body.text = L10n.tr_key("reset_confirm_body")
	_btn_confirm_yes.text = L10n.tr_key("confirm")
	_btn_confirm_no.text = L10n.tr_key("cancel")

	for k in _rows.keys():
		var lbl: Label = _rows[k]["label"]
		var btn: Button = _rows[k]["button"]
		lbl.text = L10n.tr_key(k)
		if k == "language":
			btn.text = L10n.tr_key("lang_value")
			UIStyle.style_button(btn, "gold", 22, 54)
		else:
			var is_on := bool(GameState.get_setting(k, false))
			btn.text = L10n.tr_key("on") if is_on else L10n.tr_key("off")
			UIStyle.style_button(btn, "pistachio" if is_on else "parchment", 21, 54)
