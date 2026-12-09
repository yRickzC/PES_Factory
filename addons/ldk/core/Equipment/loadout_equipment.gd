@tool
class_name LoadoutEquipment
extends Resource
## Definição compartilhada de uma peça de armadura ou de um módulo Bumbles.

enum Category { BUMBLES, HELMET, CHEST, LEGS, BOOTS }

const MAX_GRID_SIZE := 24

@export var category := Category.BUMBLES
@export var dimensions := Vector2i.ONE
@export_multiline var description: String
@export var effects: Array[EquipmentAttributeBonus] = []


func is_valid() -> bool:
	if category < Category.BUMBLES or category > Category.BOOTS:
		return false
	if dimensions.x < 1 or dimensions.y < 1 or dimensions.x > MAX_GRID_SIZE or dimensions.y > MAX_GRID_SIZE:
		return false
	if category != Category.BUMBLES and dimensions != Vector2i.ONE:
		return false
	for effect in effects:
		if effect == null or effect.max_hp < 0 or effect.max_mana < 0:
			return false
	return true


func attribute_bonus() -> Vector2i:
	var bonus := Vector2i.ZERO
	for effect in effects:
		bonus += effect.attribute_bonus()
	return bonus
