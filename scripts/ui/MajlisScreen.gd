class_name MajlisScreen
extends Control

# Interactive Majlis Decorator & Theme Shop:
# Live animated Majlis room shown at the top so players watch carpets, lanterns, cups, cushions,
# and room themes transform in real time as they spend coins!

signal back_pressed()

var _majlis_preview: MajlisScene
var _btn_back: Button
var _lbl_title: Label
var _lbl_coins: Label
var _cat_buttons: Dictionary = {}
var _items_box: VBoxContainer
var _active_cat: String = "themes"

const CATEGORIES := ["themes", "carpets", "lanterns", "cups", "cushions"]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	L10n.language_changed.connect(func(_l): refresh())
	ThemePalette.theme_changed.connect(func(_t): refresh())
	GameState.coins_changed.connect(func(_c): refresh())
	GameState.majlis_changed.connect(func(): refresh())

func _build_ui() -> void:
	# Full live Majlis backdrop so decorating transforms the entire room live!
	_majlis_preview = MajlisScene.new()
	_majlis_preview.show_floor_furniture = true
	add_child(_majlis_preview)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	# Header bar
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	vbox.add_child(header)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(115, 58)
	_btn_back.pressed.connect(func(): emit_signal("back_pressed"))
	header.add_child(_btn_back)

	var title_p := PanelContainer.new()
	title_p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_p.add_theme_stylebox_override("panel", UIStyle.make_wood_panel(16, 2))
	header.add_child(title_p)
	_lbl_title = Label.new()
	_lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_title.add_theme_font_override("font", UIStyle.font_display())
	_lbl_title.add_theme_font_size_override("font_size", 32)
	_lbl_title.add_theme_color_override("font_color", ThemePalette.col("gold_light"))
	title_p.add_child(_lbl_title)

	var coin_p := PanelContainer.new()
	coin_p.custom_minimum_size = Vector2(138, 58)
	coin_p.add_theme_stylebox_override("panel", UIStyle.make_parchment_panel(16, 2))
	header.add_child(coin_p)
	_lbl_coins = Label.new()
	_lbl_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_coins.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lbl_coins.add_theme_font_override("font", UIStyle.font_bold())
	_lbl_coins.add_theme_font_size_override("font_size", 22)
	coin_p.add_child(_lbl_coins)

	# Open transparent viewing stage so the live Majlis window, lanterns, carpet, cushions, and cups are clearly visible!
	var stage_spacer := Control.new()
	stage_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_spacer.custom_minimum_size.y = 390
	vbox.add_child(stage_spacer)

	# Bottom decorator drawer
	var drawer := PanelContainer.new()
	drawer.custom_minimum_size.y = 540
	var sb := UIStyle.make_parchment_panel(24, 3)
	sb.bg_color = Color(sb.bg_color.r, sb.bg_color.g, sb.bg_color.b, 0.94)
	drawer.add_theme_stylebox_override("panel", sb)
	vbox.add_child(drawer)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 12)
	drawer.add_child(dv)

	# Category tabs
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	dv.add_child(tabs)

	for cat: String in CATEGORIES:
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c_cap: String = cat
		b.pressed.connect(func():
			_active_cat = c_cap
			refresh()
		)
		tabs.add_child(b)
		_cat_buttons[cat] = b

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.add_child(scroll)

	_items_box = VBoxContainer.new()
	_items_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_items_box)

	refresh()

func refresh() -> void:
	L10n.apply_layout_direction(self)
	var lang := L10n.lang
	_lbl_title.text = L10n.tr_key("majlis_title")
	_lbl_coins.text = "%s: %d" % [L10n.tr_key("coins"), GameState.get_coins()]
	_lbl_coins.add_theme_color_override("font_color", ThemePalette.col("gold_dark"))
	_btn_back.text = L10n.tr_key("back")
	UIStyle.style_button(_btn_back, "wood", 22, 56)

	for cat in CATEGORIES:
		var b: Button = _cat_buttons[cat]
		b.text = L10n.tr_key("cat_" + cat)
		UIStyle.style_button(b, "gold" if cat == _active_cat else "parchment", 18, 52)

	for child in _items_box.get_children():
		child.queue_free()

	var coins := GameState.get_coins()
	if _active_cat == "themes":
		for th in MajlisCatalog.THEMES:
			var tid := String(th["id"])
			var unlocked := GameState.is_theme_unlocked(tid)
			var equipped := (ThemePalette.current_theme_id == tid)
			var cost := int(th["cost"])
			var label_name := String(th["name_ar"] if lang == "ar" else th["name_en"])
			_add_item_row(label_name, cost, unlocked, equipped, coins >= cost, func():
				if GameState.unlock_or_equip_theme(tid):
					AudioManager.play_guest_happy()
					refresh()
				else:
					AudioManager.play_invalid()
			)
	else:
		var arr: Array = MajlisCatalog.DECOR.get(_active_cat, [])
		var eq_id := GameState.get_equipped_decor(_active_cat)
		for it in arr:
			var iid := String(it["id"])
			var unlocked := GameState.is_decor_unlocked(_active_cat, iid)
			var equipped := (eq_id == iid)
			var cost := int(it["cost"])
			var label_name := String(it["name_ar"] if lang == "ar" else it["name_en"])
			var cat_cap := _active_cat
			_add_item_row(label_name, cost, unlocked, equipped, coins >= cost, func():
				if GameState.unlock_or_equip_decor(cat_cap, iid):
					AudioManager.play_guest_happy()
					refresh()
				else:
					AudioManager.play_invalid()
			)

	_majlis_preview.queue_redraw()

func _add_item_row(item_name: String, cost: int, unlocked: bool, equipped: bool, can_afford: bool, on_action: Callable) -> void:
	var row_p := PanelContainer.new()
	var bg := ThemePalette.col("parchment_dark") if equipped else ThemePalette.col("parchment")
	row_p.add_theme_stylebox_override("panel", UIStyle.make_pill_panel(bg, ThemePalette.col("gold"), 16))
	_items_box.add_child(row_p)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	row_p.add_child(h)

	var lbl := Label.new()
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.text = item_name
	lbl.add_theme_font_override("font", UIStyle.font_bold())
	lbl.add_theme_font_size_override("font_size", 24)
	lbl.add_theme_color_override("font_color", ThemePalette.col("text_dark"))
	h.add_child(lbl)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(180, 56)
	if equipped:
		btn.text = L10n.tr_key("equipped")
		btn.disabled = true
		UIStyle.style_button(btn, "pistachio", 20, 54)
	elif unlocked:
		btn.text = L10n.tr_key("equip")
		UIStyle.style_button(btn, "wood", 20, 54)
	else:
		btn.text = "%s (%d)" % [L10n.tr_key("unlock"), cost]
		btn.disabled = not can_afford
		UIStyle.style_button(btn, "gold" if can_afford else "parchment", 20, 54)
	btn.pressed.connect(on_action)
	h.add_child(btn)
