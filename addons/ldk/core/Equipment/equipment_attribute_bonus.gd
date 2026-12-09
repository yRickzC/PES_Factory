@tool
class_name EquipmentAttributeBonus
extends Resource
## Bônus aditivo enquanto a peça está instalada.

@export_range(0, 10000) var max_hp := 0
@export_range(0, 10000) var max_mana := 0


func attribute_bonus() -> Vector2i:
	return Vector2i(max_hp, max_mana)
