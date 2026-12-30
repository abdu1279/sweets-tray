extends Node

signal theme_changed(theme_id: String)

# Core palette anchors from spec:
# Cream #F5E9D3, wood #6B4226, gold #C9973B, pistachio #8DA05A, date #7A3E2B, night blue #243A5E.
# Strictly no neon.

const PALETTES: Dictionary = {
	"morning_majlis": {
		"bg_top": Color("#F5E9D3"),
		"bg_bottom": Color("#E4CEAA"),
		"window_sky_top": Color("#D9C7A3"),
		"window_sky_bottom": Color("#F7E8C8"),
		"wall": Color("#EFE0C4"),
		"wall_arch": Color("#DFC8A2"),
		"wood": Color("#6B4226"),
		"wood_dark": Color("#4A2C18"),
		"wood_light": Color("#8B5A38"),
		"parchment": Color("#F7EEDB"),
		"parchment_dark": Color("#E8D6B5"),
		"gold": Color("#C9973B"),
		"gold_light": Color("#E7C36E"),
		"gold_dark": Color("#8C631E"),
		"brass_rim": Color("#C9973B"),
		"brass_inner": Color("#5C371E"),
		"cell_empty_a": Color("#4D2D19"),
		"cell_empty_b": Color("#452715"),
		"pistachio": Color("#8DA05A"),
		"date": Color("#7A3E2B"),
		"night_blue": Color("#243A5E"),
		"text_dark": Color("#3D2314"),
		"text_muted": Color("#76533A"),
		"text_light": Color("#FAF2E3"),
		"danger_pulse": Color("#B63B2E"),
		"lantern_glow": Color("#F3CA6B"),
		"is_night": false,
		"has_bunting": false,
	},
	"desert_sunset": {
		"bg_top": Color("#D68F5C"),
		"bg_bottom": Color("#7A3E2B"),
		"window_sky_top": Color("#B75B3A"),
		"window_sky_bottom": Color("#E6A868"),
		"wall": Color("#E4C19B"),
		"wall_arch": Color("#C9966B"),
		"wood": Color("#5C3220"),
		"wood_dark": Color("#3E2014"),
		"wood_light": Color("#7A462E"),
		"parchment": Color("#F5E4CA"),
		"parchment_dark": Color("#E2C59E"),
		"gold": Color("#D29D3E"),
		"gold_light": Color("#ECCA78"),
		"gold_dark": Color("#8E611B"),
		"brass_rim": Color("#D29D3E"),
		"brass_inner": Color("#522A1A"),
		"cell_empty_a": Color("#442215"),
		"cell_empty_b": Color("#3C1D11"),
		"pistachio": Color("#8DA05A"),
		"date": Color("#7A3E2B"),
		"night_blue": Color("#243A5E"),
		"text_dark": Color("#3A1F12"),
		"text_muted": Color("#744732"),
		"text_light": Color("#FAF0DF"),
		"danger_pulse": Color("#C23A2B"),
		"lantern_glow": Color("#F5BD62"),
		"is_night": false,
		"has_bunting": false,
	},
	"ramadan_night": {
		"bg_top": Color("#1B2D4A"),
		"bg_bottom": Color("#243A5E"),
		"window_sky_top": Color("#142238"),
		"window_sky_bottom": Color("#28426B"),
		"wall": Color("#203454"),
		"wall_arch": Color("#2C456D"),
		"wood": Color("#593722"),
		"wood_dark": Color("#3B2314"),
		"wood_light": Color("#7A4E33"),
		"parchment": Color("#F3E7CF"),
		"parchment_dark": Color("#DEC9A2"),
		"gold": Color("#D4A144"),
		"gold_light": Color("#F0CF7D"),
		"gold_dark": Color("#946920"),
		"brass_rim": Color("#D4A144"),
		"brass_inner": Color("#1A2942"),
		"cell_empty_a": Color("#233757"),
		"cell_empty_b": Color("#1D2E4B"),
		"pistachio": Color("#8DA05A"),
		"date": Color("#7A3E2B"),
		"night_blue": Color("#243A5E"),
		"text_dark": Color("#342014"),
		"text_muted": Color("#6A513E"),
		"text_light": Color("#F8EEDB"),
		"danger_pulse": Color("#C84638"),
		"lantern_glow": Color("#F7CE6E"),
		"is_night": true,
		"has_bunting": false,
	},
	"eid_feast": {
		"bg_top": Color("#F5E9D3"),
		"bg_bottom": Color("#DFC9A4"),
		"window_sky_top": Color("#C7D4B6"),
		"window_sky_bottom": Color("#F5E9D3"),
		"wall": Color("#F2E4C9"),
		"wall_arch": Color("#D8C29B"),
		"wood": Color("#6B4226"),
		"wood_dark": Color("#4A2B17"),
		"wood_light": Color("#8D5B38"),
		"parchment": Color("#FAF2E1"),
		"parchment_dark": Color("#E6D3B0"),
		"gold": Color("#CFA03F"),
		"gold_light": Color("#EED07E"),
		"gold_dark": Color("#8D661C"),
		"brass_rim": Color("#CFA03F"),
		"brass_inner": Color("#5B3820"),
		"cell_empty_a": Color("#4E301B"),
		"cell_empty_b": Color("#452916"),
		"pistachio": Color("#8DA05A"),
		"date": Color("#7A3E2B"),
		"night_blue": Color("#243A5E"),
		"text_dark": Color("#3B2314"),
		"text_muted": Color("#6D513B"),
		"text_light": Color("#FBF4E6"),
		"danger_pulse": Color("#B83E30"),
		"lantern_glow": Color("#F5D178"),
		"is_night": false,
		"has_bunting": true,
	},
}

var current_theme_id: String = "morning_majlis"

func set_theme(theme_id: String) -> void:
	if not PALETTES.has(theme_id):
		theme_id = "morning_majlis"
	if current_theme_id == theme_id:
		return
	current_theme_id = theme_id
	emit_signal("theme_changed", theme_id)

func get_palette() -> Dictionary:
	return PALETTES.get(current_theme_id, PALETTES["morning_majlis"])

func col(key: String) -> Color:
	var p := get_palette()
	return p.get(key, Color("#C9973B"))

func is_night() -> bool:
	return bool(get_palette().get("is_night", false))

func has_bunting() -> bool:
	return bool(get_palette().get("has_bunting", false))
