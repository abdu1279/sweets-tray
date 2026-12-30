class_name DailyScreen
extends Control

# Daily Tray screen:
# - Shows today's offline date-seeded puzzle details
# - Interactive monthly Calendar of embossed golden stamps!

signal back_pressed()
signal play_daily_pressed(date_key: String)

var _majlis_bg: MajlisScene
var _btn_back: Button
var _lbl_title: Label
var _lbl_today_info: Label
var _lbl_goal: Label
var _lbl_stamps_summary: Label
var _btn_play_daily: Button
var _calendar_grid: GridContainer
var _lbl_month_title: Label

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
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 26)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	margin.add_child(vbox)

	# Header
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

	var sp := Control.new()
	sp.custom_minimum_size.x = 120
	header.add_child(sp)

	# Today's Daily Tray info card
	var today_card := PanelContainer.new()
	today_card.add_theme_stylebox_override("panel", UIStyle.make_wood_panel(24, 3))
	vbox.add_child(today_card)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 8)
	today_card.add_child(tv)

	_lbl_today_info = Label.new()
	_lbl_today_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_today_info.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_today_info.add_theme_font_size_override("font_size", 28)
	_lbl_today_info.add_theme_color_override("font_color", ThemePalette.col("gold_light"))
	tv.add_child(_lbl_today_info)

	_lbl_goal = Label.new()
	_lbl_goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_goal.add_theme_font_override("font", UIStyle.font_medium())
	_lbl_goal.add_theme_font_size_override("font_size", 22)
	_lbl_goal.add_theme_color_override("font_color", ThemePalette.col("text_light"))
	tv.add_child(_lbl_goal)

	_btn_play_daily = Button.new()
	_btn_play_daily.pressed.connect(func(): emit_signal("play_daily_pressed", DailyTray.get_today_key()))
	tv.add_child(_btn_play_daily)

	# Monthly Calendar of Gold Stamps
	var cal_card := PanelContainer.new()
	cal_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cal_card.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(24, 3))
	vbox.add_child(cal_card)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 12)
	cal_card.add_child(cv)

	var cal_head := HBoxContainer.new()
	cv.add_child(cal_head)

	_lbl_month_title = Label.new()
	_lbl_month_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_month_title.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_month_title.add_theme_font_size_override("font_size", 26)
	cal_head.add_child(_lbl_month_title)

	_lbl_stamps_summary = Label.new()
	_lbl_stamps_summary.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_stamps_summary.add_theme_font_size_override("font_size", 22)
	cal_head.add_child(_lbl_stamps_summary)

	_calendar_grid = GridContainer.new()
	_calendar_grid.columns = 7
	_calendar_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_calendar_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_calendar_grid.add_theme_constant_override("h_separation", 8)
	_calendar_grid.add_theme_constant_override("v_separation", 8)
	cv.add_child(_calendar_grid)

	refresh()

func refresh() -> void:
	L10n.apply_layout_direction(self)
	var lang := L10n.lang
	_lbl_title.text = L10n.tr_key("daily_title")
	_lbl_title.add_theme_color_override("font_color", ThemePalette.col("text_light") if ThemePalette.is_night() else ThemePalette.col("wood_dark"))
	_btn_back.text = L10n.tr_key("back")
	UIStyle.style_button(_btn_back, "wood", 22, 58)

	var dt := Time.get_date_dict_from_system()
	var year := int(dt["year"])
	var month := int(dt["month"])
	var day := int(dt["day"])
	var today_key := "%04d-%02d-%02d" % [year, month, day]
	var daily := DailyTray.build_daily_challenge(today_key)
	var stamps: Dictionary = GameState.save.data["daily_stamps"]
	var done_today := stamps.has(today_key)

	_lbl_today_info.text = today_key
	_lbl_goal.text = JourneyLevels.get_goal_text(daily, 0, lang) + "  •  +%d %s" % [int(daily["coin_reward"]), L10n.tr_key("coins")]
	_btn_play_daily.text = L10n.tr_key("daily_done_today") if done_today else L10n.tr_key("daily_play")
	UIStyle.style_button(_btn_play_daily, "pistachio" if done_today else "gold", 26, 68)

	var month_names_en := ["", "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
	var month_names_ar := ["", "يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو", "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر"]
	var mname: String = month_names_ar[month] if lang == "ar" else month_names_en[month]
	_lbl_month_title.text = "%s %d" % [mname, year]
	_lbl_month_title.add_theme_color_override("font_color", ThemePalette.col("wood_dark"))
	_lbl_stamps_summary.text = L10n.tr_key("daily_stamps_count") % stamps.size()
	_lbl_stamps_summary.add_theme_color_override("font_color", ThemePalette.col("gold_dark"))

	for child in _calendar_grid.get_children():
		child.queue_free()

	# Weekday header row
	var wd_en := ["S", "M", "T", "W", "T", "F", "S"]
	var wd_ar := ["أح", "إث", "ثل", "أر", "خم", "جم", "سب"]
	for i in range(7):
		var wl := Label.new()
		wl.text = wd_ar[i] if lang == "ar" else wd_en[i]
		wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wl.add_theme_font_override("font", UIStyle.font_bold())
		wl.add_theme_font_size_override("font_size", 18)
		wl.add_theme_color_override("font_color", ThemePalette.col("text_muted"))
		_calendar_grid.add_child(wl)

	var first_wd := DailyTray.first_weekday_of_month(year, month)
	for _e in range(first_wd):
		var empty := Control.new()
		_calendar_grid.add_child(empty)

	var total_days := DailyTray.days_in_month(year, month)
	for d in range(1, total_days + 1):
		var dk := "%04d-%02d-%02d" % [year, month, d]
		var stamped := stamps.has(dk)
		var is_today := (d == day)
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.custom_minimum_size = Vector2(0, 68)
		var bg := ThemePalette.col("gold") if stamped else (ThemePalette.col("parchment_dark") if is_today else ThemePalette.col("parchment"))
		var bd := ThemePalette.col("wood_dark") if is_today else ThemePalette.col("gold")
		cell.add_theme_stylebox_override("panel", UIStyle.make_pill_panel(bg, bd, 14))

		var dl := Label.new()
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dl.add_theme_font_override("font", UIStyle.font_bold())
		dl.add_theme_font_size_override("font_size", 20)
		if stamped:
			dl.text = "%d\n★" % d
			dl.add_theme_color_override("font_color", ThemePalette.col("wood_dark"))
		else:
			dl.text = str(d)
			dl.add_theme_color_override("font_color", ThemePalette.col("text_dark") if d <= day else ThemePalette.col("text_muted"))
		cell.add_child(dl)
		_calendar_grid.add_child(cell)
