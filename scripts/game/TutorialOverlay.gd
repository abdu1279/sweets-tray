class_name TutorialOverlay
extends Control

# Interactive <1 minute 4-step hospitality tutorial:
# Step 1: Drag Baklava 3-line onto the highlighted gap to complete a row
# Step 2: Drag Kunafa piece to complete a Kunafa line for the Guest's order
# Step 3: Tap the full Dallah and tap the board to pour coffee & clear a 3x3 area
# Step 4: Quick celebration card -> Start Hosting!

signal tutorial_finished()
signal tutorial_skipped()

var _card: PanelContainer
var _lbl: Label
var _btn_skip: Button
var _btn_done: Button
var _step: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	L10n.language_changed.connect(func(_l): _refresh_text())

func _build_ui() -> void:
	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(20, 3))
	_card.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_card.offset_left = 24
	_card.offset_right = -24
	_card.offset_top = 152
	_card.offset_bottom = 264
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_card)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	_card.add_child(hbox)

	_lbl = Label.new()
	_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lbl.add_theme_font_override("font", UIStyle.font_bold())
	_lbl.add_theme_font_size_override("font_size", 22)
	_lbl.add_theme_color_override("font_color", ThemePalette.col("text_dark"))
	hbox.add_child(_lbl)

	var vbtns := VBoxContainer.new()
	vbtns.alignment = BoxContainer.ALIGNMENT_CENTER
	vbtns.add_theme_constant_override("separation", 8)
	hbox.add_child(vbtns)

	_btn_done = Button.new()
	UIStyle.style_button(_btn_done, "pistachio", 20, 48)
	_btn_done.visible = false
	_btn_done.pressed.connect(func():
		GameState.mark_tutorial_done()
		emit_signal("tutorial_finished")
	)
	vbtns.add_child(_btn_done)

	_btn_skip = Button.new()
	UIStyle.style_button(_btn_skip, "parchment", 18, 44)
	_btn_skip.pressed.connect(func():
		GameState.mark_tutorial_done()
		emit_signal("tutorial_skipped")
	)
	vbtns.add_child(_btn_skip)

	_refresh_text()

func set_step(step_idx: int) -> void:
	_step = step_idx
	_btn_done.visible = (_step == 4)
	_btn_skip.visible = (_step < 4)
	# Position card cleanly so it never covers the interactive target
	if _step == 3:
		_card.offset_top = 860
		_card.offset_bottom = 995
	else:
		_card.offset_top = 860
		_card.offset_bottom = 985
	_refresh_text()

func _refresh_text() -> void:
	L10n.apply_layout_direction(_card)
	_btn_skip.text = L10n.tr_key("skip")
	_btn_done.text = L10n.tr_key("start_playing")
	var key := "tut_step_%d" % clampi(_step, 1, 4)
	_lbl.text = L10n.tr_key(key)
