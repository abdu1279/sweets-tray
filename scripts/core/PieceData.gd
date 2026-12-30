class_name PieceData
extends RefCounted

var shape_id: String = "dot_1"
var sweet_type: int = SweetTypes.Type.BAKLAVA
var golden_date_index: int = -1
var placed: bool = false

func _init(p_shape_id: String = "dot_1", p_sweet_type: int = SweetTypes.Type.BAKLAVA, p_golden_idx: int = -1, p_placed: bool = false) -> void:
	shape_id = p_shape_id
	sweet_type = p_sweet_type
	golden_date_index = p_golden_idx
	placed = p_placed

func get_shape() -> ShapeCatalog.ShapeDef:
	return ShapeCatalog.get_by_id(shape_id)

func get_cells() -> Array[Vector2i]:
	var sd := get_shape()
	if sd == null:
		return [Vector2i.ZERO]
	return sd.cells

func has_golden_date() -> bool:
	return golden_date_index >= 0 and golden_date_index < get_cells().size()

func to_dict() -> Dictionary:
	return {
		"shape_id": shape_id,
		"sweet_type": sweet_type,
		"golden_date_index": golden_date_index,
		"placed": placed,
	}

static func from_dict(d: Dictionary) -> PieceData:
	return PieceData.new(
		String(d.get("shape_id", "dot_1")),
		int(d.get("sweet_type", SweetTypes.Type.BAKLAVA)),
		int(d.get("golden_date_index", -1)),
		bool(d.get("placed", false))
	)
