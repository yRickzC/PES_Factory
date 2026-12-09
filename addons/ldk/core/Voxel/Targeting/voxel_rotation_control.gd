class_name VoxelRotationControl
extends RefCounted
## Resolves rotation from an equipped item and a current voxel target.

var preview_turns := 0
var _cooldown := 0.0


func advance(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


func rotate_preview(item: InventoryItem, catalog: VoxelCatalog) -> void:
	if item == null or item.rotatable == null:
		return
	var definition := catalog.definition(catalog.id_for(item.block_id))
	if definition != null and definition.rotatable != null:
		preview_turns = (preview_turns + 1) & 3


func interact(world: VoxelWorld, target: VoxelTargeting, item: InventoryItem) -> bool:
	if item == null or item.rotatable == null or not target.valid or target.prop_valid:
		return false
	var definition := world.block_definition_at(target.cell)
	if definition == null or definition.rotatable == null:
		return false
	var item_key := ContentRegistry.normalize_id(item.block_id)
	if world.get_block_key(target.cell) != item_key and item_key not in definition.legacy_keys:
		return false
	if _cooldown <= 0.0 and world.rotate_block(target.cell):
		_cooldown = maxf(definition.rotatable.repeat_interval, 0.05)
	return true
