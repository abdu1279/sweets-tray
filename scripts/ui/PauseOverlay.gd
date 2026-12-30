class_name PauseOverlay
extends Control

signal resumed()
signal restarted()
signal settings_requested()
signal home_requested()

var _panel: PanelContainer
var _lbl_title: Label
var _btn_resume: Button
var _btn_restart: Button
var _btn_settings: Button
var _btn_home: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	L10n.language_changed.connect(func(_l): refresh())
	ThemePalette.theme_changed.connect(func(_t): _apply_styles())

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.10, 0.05, 0.02, 0.62)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	_panel.add_child(vbox)

	_lbl_title = Label.new()
	_lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_title.add_theme_font_override("font", UIStyle.font_display())
	_lbl_title.add_theme_font_size_override("font_size", 42)
	vbox.add_child(_lbl_title)

	_btn_resume = Button.new()
	_btn_resume.pressed.connect(func(): emit_signal("resumed"))
	vbox.add_child(_btn_resume)

	_btn_restart = Button.new()
	_btn_restart.pressed.connect(func(): emit_signal("restarted"))
	vbox.add_child(_btn_restart)

	_btn_settings = Button.new()
	_btn_settings.pressed.connect(func(): emit_signal("settings_requested"))
	vbox.add_child(_btn_settings)

	_btn_home = Button.new()
	_btn_home.pressed.connect(func(): emit_signal("home_requested"))
	vbox.add_child(_btn_home)

	_apply_styles()
	refresh()

func _apply_styles() -> void:
	_panel.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(26, 4))
	_lbl_title.add_theme_color_override("font_color", ThemePalette.col("wood_dark"))
	UIStyle.style_button(_btn_resume, "pistachio", 28, 70)
	UIStyle.style_button(_btn_restart, "gold", 26, 66)
	UIStyle.style_button(_btn_settings, "wood", 26, 66)
	UIStyle.style_button(_btn_home, "parchment", 26, 66)

func refresh() -> void:
	L10n.apply_layout_direction(_panel)
	_lbl_title.text = L10n.tr_key("pause")
	_btn_resume.text = L10n.tr_key("resume")
	_btn_restart.text = L10n.tr_key("restart")
	_btn_settings.text = L10n.tr_key("settings")
	_btn_home.text = L10n.tr_key("home")
