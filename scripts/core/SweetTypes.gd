class_name SweetTypes
extends RefCounted

enum Type {
	NONE = 0,
	BAKLAVA = 1,
	KUNAFA = 2,
	MAAMOUL = 3,
	LUQAIMAT = 4,
	ROSE_DELIGHT = 5,
}

const ALL_TYPES: Array[int] = [
	Type.BAKLAVA,
	Type.KUNAFA,
	Type.MAAMOUL,
	Type.LUQAIMAT,
	Type.ROSE_DELIGHT,
]

const DATA: Dictionary = {
	Type.BAKLAVA: {
		"id": "baklava",
		"color": Color("#D9A441"),
		"dark": Color("#9A6B1C"),
		"light": Color("#F4D484"),
		"accent": Color("#8DA05A"),
		"name_en": "Baklava",
		"name_ar": "بقلاوة",
		"pattern": "diamond",
	},
	Type.KUNAFA: {
		"id": "kunafa",
		"color": Color("#E07B2D"),
		"dark": Color("#9B4712"),
		"light": Color("#F6B16A"),
		"accent": Color("#F6DF9C"),
		"name_en": "Kunafa",
		"name_ar": "كنافة",
		"pattern": "waves",
	},
	Type.MAAMOUL: {
		"id": "maamoul",
		"color": Color("#C8955A"),
		"dark": Color("#7F5428"),
		"light": Color("#E6C291"),
		"accent": Color("#F5E9D3"),
		"name_en": "Date Maamoul",
		"name_ar": "معمول بالتمر",
		"pattern": "ring",
	},
	Type.LUQAIMAT: {
		"id": "luqaimat",
		"color": Color("#A9551F"),
		"dark": Color("#662D0C"),
		"light": Color("#DB8B4D"),
		"accent": Color("#F5E9D3"),
		"name_en": "Luqaimat",
		"name_ar": "لقيمات",
		"pattern": "dots",
	},
	Type.ROSE_DELIGHT: {
		"id": "rose_delight",
		"color": Color("#D9738B"),
		"dark": Color("#933A50"),
		"light": Color("#F2AEBE"),
		"accent": Color("#FFF6F0"),
		"name_en": "Rose Delight",
		"name_ar": "حلقوم بالورد",
		"pattern": "cross",
	},
}

static func get_color(sweet_type: int) -> Color:
	if DATA.has(sweet_type):
		return DATA[sweet_type]["color"]
	return Color.TRANSPARENT

static func get_dark_color(sweet_type: int) -> Color:
	if DATA.has(sweet_type):
		return DATA[sweet_type]["dark"]
	return Color.TRANSPARENT

static func get_light_color(sweet_type: int) -> Color:
	if DATA.has(sweet_type):
		return DATA[sweet_type]["light"]
	return Color.TRANSPARENT

static func get_accent_color(sweet_type: int) -> Color:
	if DATA.has(sweet_type):
		return DATA[sweet_type]["accent"]
	return Color.TRANSPARENT

static func get_localized_name(sweet_type: int, lang: String) -> String:
	if not DATA.has(sweet_type):
		return ""
	return DATA[sweet_type]["name_ar"] if lang == "ar" else DATA[sweet_type]["name_en"]

static func get_pattern(sweet_type: int) -> String:
	if DATA.has(sweet_type):
		return DATA[sweet_type]["pattern"]
	return ""
