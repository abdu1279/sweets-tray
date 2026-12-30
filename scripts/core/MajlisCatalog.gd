class_name MajlisCatalog
extends RefCounted

const THEMES: Array[Dictionary] = [
	{
		"id": "morning_majlis",
		"name_en": "Morning Majlis",
		"name_ar": "مجلس الصباح",
		"cost": 0,
	},
	{
		"id": "desert_sunset",
		"name_en": "Desert Sunset",
		"name_ar": "غروب الصحراء",
		"cost": 120,
	},
	{
		"id": "ramadan_night",
		"name_en": "Ramadan Night",
		"name_ar": "ليلة رمضان",
		"cost": 180,
	},
	{
		"id": "eid_feast",
		"name_en": "Eid Celebration",
		"name_ar": "بهجة العيد",
		"cost": 250,
	},
]

const DECOR: Dictionary = {
	"carpets": [
		{"id": "kilim_warm", "name_en": "Warm Kilim", "name_ar": "سجاد كليم دافئ", "cost": 0, "primary": Color("#8B3E2F"), "accent": Color("#D9A441")},
		{"id": "sadu_crimson", "name_en": "Crimson Sadu", "name_ar": "سدو قرمزي", "cost": 80, "primary": Color("#7A2525"), "accent": Color("#F5E9D3")},
		{"id": "oasis_pistachio", "name_en": "Oasis Pistachio", "name_ar": "سجاد الواحة", "cost": 140, "primary": Color("#566C3E"), "accent": Color("#E0B85A")},
		{"id": "royal_midnight", "name_en": "Royal Night", "name_ar": "سجاد ملكي", "cost": 220, "primary": Color("#243A5E"), "accent": Color("#D9A441")},
	],
	"lanterns": [
		{"id": "brass_simple", "name_en": "Brass Fanous", "name_ar": "فانوس نحاسي", "cost": 0, "glow": Color("#F3CA6B"), "body": Color("#A97828")},
		{"id": "starlight_pierced", "name_en": "Starlight Lantern", "name_ar": "فانوس النجوم", "cost": 90, "glow": Color("#FFD97D"), "body": Color("#C9973B")},
		{"id": "crescent_ramadan", "name_en": "Crescent Chandelier", "name_ar": "ثريا الهلال", "cost": 160, "glow": Color("#FFE49A"), "body": Color("#D9A441")},
		{"id": "eid_jeweled", "name_en": "Jeweled Eid Pair", "name_ar": "فوانيس العيد", "cost": 240, "glow": Color("#FFE8B0"), "body": Color("#8DA05A")},
	],
	"cups": [
		{"id": "clay_finjan", "name_en": "Classic Finjan", "name_ar": "فناجين تراثية", "cost": 0, "color": Color("#F5E9D3"), "trim": Color("#C9973B")},
		{"id": "gilded_set", "name_en": "Gilded Brass Set", "name_ar": "طقم نحاس مذهّب", "cost": 75, "color": Color("#E8C46D"), "trim": Color("#7A3E2B")},
		{"id": "pistachio_porcelain", "name_en": "Pistachio Porcelain", "name_ar": "خزف فستقي", "cost": 135, "color": Color("#8DA05A"), "trim": Color("#F5E9D3")},
		{"id": "royal_dallah_set", "name_en": "Royal Hospitality", "name_ar": "ضيافة ملكية", "cost": 210, "color": Color("#243A5E"), "trim": Color("#E6BE64")},
	],
	"cushions": [
		{"id": "cream_linen", "name_en": "Cream Linen", "name_ar": "وسائد كتان", "cost": 0, "color": Color("#E8D6B7"), "stripe": Color("#A96B3D")},
		{"id": "sadu_red", "name_en": "Sadu Weave", "name_ar": "مساند سدو", "cost": 70, "color": Color("#8E352B"), "stripe": Color("#E6C274")},
		{"id": "pistachio_silk", "name_en": "Pistachio Silk", "name_ar": "حرير فستقي", "cost": 130, "color": Color("#8DA05A"), "stripe": Color("#F5E9D3")},
		{"id": "midnight_velvet", "name_en": "Midnight Velvet", "name_ar": "مخمل ليلي", "cost": 200, "color": Color("#243A5E"), "stripe": Color("#D9A441")},
	],
}

static func get_item(category: String, item_id: String) -> Dictionary:
	var arr: Array = DECOR.get(category, [])
	for it in arr:
		if it["id"] == item_id:
			return it
	return arr[0] if not arr.is_empty() else {}

static func get_theme(theme_id: String) -> Dictionary:
	for th in THEMES:
		if th["id"] == theme_id:
			return th
	return THEMES[0]
