class_name JourneyScreen
extends Control

# 60-level Guest Journey map across 4 themed chapters (15 levels per chapter).

signal back_pressed()
signal level_selected(level_num: int)

var _majlis_bg: MajlisScene
var _lbl_title: Label
var _btn_back: Button
var _chapter_tabs: Array[Button] = []
var _grid: GridContainer
var _lbl_chapter_info: Label
var _active_chapter: int = 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	L10n.language_changed.connect(func(_l): refresh())
	ThemePalette.theme_changed.connect(func(_t): refresh())

func _build_ui() -> void:
	_majlis_bg = MajlisScene.new()
	_majlis_bg.show_floor_furniture = false
	add_child(_majlis_bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	# Header bar
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(120, 60)
	_btn_back.pressed.connect(func(): emit_signal("back_pressed"))
	header.add_child(_btn_back)

	_lbl_title = Label.new()
	_lbl_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_title.add_theme_font_override("font", UIStyle.font_display())
	_lbl_title.add_theme_font_size_override("font_size", 42)
	header.add_child(_lbl_title)

	var spacer_r := Control.new()
	spacer_r.custom_minimum_size.x = 120
	header.add_child(spacer_r)

	# 4 Chapter selector buttons (2x2 clean grid for generous touch targets)
	var chap_grid := GridContainer.new()
	chap_grid.columns = 2
	chap_grid.add_theme_constant_override("h_separation", 10)
	chap_grid.add_theme_constant_override("v_separation", 10)
	vbox.add_child(chap_grid)

	for i in range(JourneyLevels.CHAPTERS.size()):
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx := i
		b.pressed.connect(func():
			_active_chapter = idx
			refresh()
		)
		chap_grid.add_child(b)
		_chapter_tabs.append(b)

	# Parchment panel holding the 15 levels of the selected chapter
	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(24, 3))
	vbox.add_child(card)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 14)
	card.add_child(cv)

	_lbl_chapter_info = Label.new()
	_lbl_chapter_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_chapter_info.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_chapter_info.add_theme_font_size_override("font_size", 24)
	cv.add_child(_lbl_chapter_info)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cv.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(_grid)

	refresh()

func refresh() -> void:
	L10n.apply_layout_direction(self)
	var lang := L10n.lang
	_lbl_title.text = L10n.tr_key("journey_title")
	_lbl_title.add_theme_color_override("font_color", ThemePalette.col("text_light") if ThemePalette.is_night() else ThemePalette.col("wood_dark"))
	_btn_back.text = L10n.tr_key("back")
	UIStyle.style_button(_btn_back, "wood", 22, 58)

	for i in range(JourneyLevels.CHAPTERS.size()):
		var ch := JourneyLevels.CHAPTERS[i]
		var cname: String = ch["name_ar"] if lang == "ar" else ch["name_en"]
		var r: Array = ch["range"]
		_chapter_tabs[i].text = "%s (%d-%d)" % [cname, int(r[0]), int(r[1])]
		UIStyle.style_button(_chapter_tabs[i], "gold" if i == _active_chapter else "parchment", 20, 56)

	var ch_cur := JourneyLevels.CHAPTERS[_active_chapter]
	var c_title: String = ch_cur["name_ar"] if lang == "ar" else ch_cur["name_en"]
	var completed: Dictionary = GameState.save.data["journey_completed"]
	var highest_unlocked := int(GameState.save.data["journey_highest_unlocked"])

	var start_lvl := int(ch_cur["range"][0])
	var end_lvl := int(ch_cur["range"][1])
	var done_in_chapter := 0
	for lv in range(start_lvl, end_lvl + 1):
		if completed.has(str(lv)):
			done_in_chapter += 1
	_lbl_chapter_info.text = "%s  •  %d / 15" % [c_title, done_in_chapter]
	_lbl_chapter_info.add_theme_color_override("font_color", ThemePalette.col("wood_dark"))

	# Rebuild level buttons
	for child in _grid.get_children():
		child.queue_free()

	for lv in range(start_lvl, end_lvl + 1):
		var is_done := completed.has(str(lv))
		var is_unlocked := lv <= highest_unlocked
		var lv_data := JourneyLevels.get_level(lv)
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(170, 108)
		btn.disabled = not is_unlocked

		var badge := "★ " if is_done else ("" if is_unlocked else "🔒 ")
		var goal_short := _short_goal_badge(lv_data, lang)
		btn.text = "%s%d\n%s" % [badge, lv, goal_short]

		var variant := "pistachio" if is_done else ("gold" if lv == highest_unlocked else "parchment")
		UIStyle.style_button(btn, variant, 22, 104)
		var lv_capture := lv
		btn.pressed.connect(func(): emit_signal("level_selected", lv_capture))
		_grid.add_child(btn)

func _short_goal_badge(d: Dictionary, lang: String) -> String:
	match String(d["goal_type"]):
		"sweet_lines":
			var sn := SweetTypes.get_localized_name(int(d["goal_sweet"]), lang)
			return "%d× %s" % [int(d["goal_target"]), sn]
		"any_lines":
			return ("%d أسطر" if lang == "ar" else "%d lines") % int(d["goal_target"])
		"score":
			return ("%d نقطة" if lang == "ar" else "%d pts") % int(d["goal_target"])
		"single_type":
			return ("%d صافي" if lang == "ar" else "%d pure") % int(d["goal_target"])
	return ""
