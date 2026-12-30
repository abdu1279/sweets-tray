class_name GuestSystem
extends RefCounted

const SWEET_LINE_THRESHOLD := 5

const GUESTS: Array[Dictionary] = [
	{
		"id": "abu_faisal",
		"name_en": "Uncle Abu Faisal",
		"name_ar": "العم أبو فيصل",
		"skin": Color("#D8A67E"),
		"garb": Color("#F5EFE2"),
		"headwear": Color("#B83232"),
		"beard": true,
		"style": "ghutra",
	},
	{
		"id": "umm_noor",
		"name_en": "Auntie Umm Noor",
		"name_ar": "الخالة أم نور",
		"skin": Color("#DFB28E"),
		"garb": Color("#2E4A6E"),
		"headwear": Color("#C9973B"),
		"beard": false,
		"style": "shayla",
	},
	{
		"id": "tariq",
		"name_en": "Cousin Tariq",
		"name_ar": "طارق",
		"skin": Color("#CFA077"),
		"garb": Color("#EFE8D8"),
		"headwear": Color("#3A3028"),
		"beard": false,
		"style": "young",
	},
	{
		"id": "laila",
		"name_en": "Grandma Laila",
		"name_ar": "الجدة ليلى",
		"skin": Color("#D6A684"),
		"garb": Color("#6B3B4E"),
		"headwear": Color("#E8D6B9"),
		"beard": false,
		"style": "elder_shayla",
	},
	{
		"id": "salma",
		"name_en": "Salma",
		"name_ar": "سلمى",
		"skin": Color("#E3B896"),
		"garb": Color("#556E48"),
		"headwear": Color("#D9A441"),
		"beard": false,
		"style": "shayla",
	},
]

class GuestOrder extends RefCounted:
	var guest_index: int = 0
	var order_type: String = "sweet_lines" # "sweet_lines", "any_lines", "single_type"
	var sweet_type: int = SweetTypes.Type.KUNAFA
	var target: int = 2
	var progress: int = 0
	var coin_reward: int = 30

	func get_guest() -> Dictionary:
		return GUESTS[guest_index % GUESTS.size()]

	func is_completed() -> bool:
		return progress >= target

	func apply_lines(line_details: Array) -> int:
		var gained := 0
		for ld in line_details:
			match order_type:
				"sweet_lines":
					var counts: Dictionary = ld.get("counts", {})
					if int(counts.get(sweet_type, 0)) >= SWEET_LINE_THRESHOLD:
						gained += 1
				"any_lines":
					gained += 1
				"single_type":
					if bool(ld.get("single_type", false)):
						gained += 1
		if gained > 0:
			progress = mini(target, progress + gained)
		return gained

	func get_description(lang: String) -> String:
		match order_type:
			"sweet_lines":
				var sname := SweetTypes.get_localized_name(sweet_type, lang)
				if lang == "ar":
					if target == 1:
						return "سطر %s (5+ قطع)" % sname
					elif target == 2:
						return "سطران %s (5+ قطع)" % sname
					else:
						return "%d أسطر %s (5+ قطع)" % [target, sname]
				else:
					var noun := "line" if target == 1 else "lines"
					return "%d %s %s (5+)" % [target, sname, noun]
			"any_lines":
				if lang == "ar":
					if target == 2:
						return "قدّم سطرين من الحلا"
					return "قدّم %d أسطر من الحلا" % target
				else:
					return "Serve %d sweet lines" % target
			"single_type":
				if lang == "ar":
					return "سطر موحّد من نوع واحد" if target == 1 else "%d أسطر موحّدة" % target
				else:
					return "%d pure single-sweet line" % target if target == 1 else "%d pure single-sweet lines" % target
		return ""

	func to_dict() -> Dictionary:
		return {
			"guest_index": guest_index,
			"order_type": order_type,
			"sweet_type": sweet_type,
			"target": target,
			"progress": progress,
			"coin_reward": coin_reward,
		}

	static func from_dict(d: Dictionary) -> GuestOrder:
		var o := GuestOrder.new()
		o.guest_index = int(d.get("guest_index", 0))
		o.order_type = String(d.get("order_type", "sweet_lines"))
		o.sweet_type = int(d.get("sweet_type", SweetTypes.Type.KUNAFA))
		o.target = int(d.get("target", 2))
		o.progress = int(d.get("progress", 0))
		o.coin_reward = int(d.get("coin_reward", 30))
		return o

static func create_next_order(rng: RandomNumberGenerator, prev_guest_index: int, orders_completed: int) -> GuestOrder:
	var o := GuestOrder.new()
	# Pick a different guest from the previous one
	var g_idx := rng.randi_range(0, GUESTS.size() - 1)
	if g_idx == prev_guest_index:
		g_idx = (g_idx + 1) % GUESTS.size()
	o.guest_index = g_idx

	var roll := rng.randf()
	if orders_completed == 0 or roll < 0.72:
		o.order_type = "sweet_lines"
		var all_s := SweetTypes.ALL_TYPES
		o.sweet_type = all_s[rng.randi_range(0, all_s.size() - 1)]
		o.target = 1 if orders_completed == 0 else (2 if orders_completed < 4 else rng.randi_range(2, 3))
		o.coin_reward = 25 + o.target * 12
	elif roll < 0.9:
		o.order_type = "any_lines"
		o.sweet_type = SweetTypes.Type.NONE
		o.target = mini(5, 2 + int(orders_completed / 2))
		o.coin_reward = 20 + o.target * 8
	else:
		o.order_type = "single_type"
		o.sweet_type = SweetTypes.Type.NONE
		o.target = 1
		o.coin_reward = 45
	return o
