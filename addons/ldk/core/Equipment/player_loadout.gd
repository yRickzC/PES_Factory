class_name PlayerLoadout
extends RefCounted
## A armadura usa a coluna -1. Módulos usam células dentro da grade.

signal changed

const NO_ANCHOR := Vector2i(-1, -1)

var _grid_size: Vector2i
var _installed: Dictionary[Vector2i, InventoryItem] = {}


func _init(dimensions: Vector2i) -> void:
	_grid_size = dimensions.clamp(Vector2i.ONE, Vector2i.ONE * LoadoutEquipment.MAX_GRID_SIZE)


func grid_size() -> Vector2i:
	return _grid_size


static func armor_anchor(category: int) -> Vector2i:
	return Vector2i(-1, category)


func anchors() -> Array[Vector2i]:
	return _installed.keys()


func item_at(anchor: Vector2i) -> InventoryItem:
	return _installed.get(anchor)


func module_at(cell: Vector2i) -> Vector2i:
	for anchor in _installed:
		if anchor.x >= 0 and Rect2i(anchor, _installed[anchor].wearable.dimensions).has_point(cell):
			return anchor
	return NO_ANCHOR


func can_place(item: InventoryItem, target: Vector2i, moving_from := NO_ANCHOR, displaced := NO_ANCHOR) -> bool:
	if item == null or item.wearable == null:
		return false
	var definition := item.wearable
	if definition.category != LoadoutEquipment.Category.BUMBLES:
		return target == armor_anchor(definition.category) and (
			not _installed.has(target) or target == moving_from or target == displaced
		)
	var footprint := Rect2i(target, definition.dimensions)
	if not Rect2i(Vector2i.ZERO, _grid_size).encloses(footprint):
		return false
	for anchor in _installed:
		if (anchor.x >= 0 and anchor != moving_from and anchor != displaced
			and footprint.intersects(Rect2i(anchor, _installed[anchor].wearable.dimensions))):
			return false
	return true


func can_install_from(inventory: SlotInventory, slot: int, item: InventoryItem, target: Vector2i, displaced := NO_ANCHOR) -> bool:
	if item == null or inventory.item_at(slot) != item or inventory.count_at(slot) < 1:
		return false
	return can_place(item, target) or (
		inventory.can_replace_unit_at(slot, item, item_at(displaced)) and can_place(item, target, displaced)
	)


func install_from(inventory: SlotInventory, slot: int, item: InventoryItem, target: Vector2i, displaced := NO_ANCHOR) -> bool:
	if not can_install_from(inventory, slot, item, target, displaced):
		return false
	if can_place(item, target):
		_installed[target] = item
		inventory.remove(slot, 1)
	else:
		var other := item_at(displaced)
		_installed.erase(displaced)
		_installed[target] = item
		inventory.replace_unit_at(slot, item, other)
	changed.emit()
	return true


func can_move(source: Vector2i, target: Vector2i, item: InventoryItem, displaced := NO_ANCHOR) -> bool:
	if item == null or source == target or item_at(source) != item:
		return false
	if can_place(item, target, source):
		return true
	var other := item_at(displaced)
	if (displaced == source or not can_place(item, target, source, displaced)
		or not can_place(other, source, source, displaced)):
		return false
	if source.x < 0 or target.x < 0:
		return true
	return not Rect2i(target, item.wearable.dimensions).intersects(Rect2i(source, other.wearable.dimensions))


func move(source: Vector2i, target: Vector2i, item: InventoryItem, displaced := NO_ANCHOR) -> bool:
	if not can_move(source, target, item, displaced):
		return false
	var other := item_at(displaced) if not can_place(item, target, source) else null
	_installed.erase(source)
	if other != null:
		_installed.erase(displaced)
		_installed[source] = other
	_installed[target] = item
	changed.emit()
	return true


func can_remove_to(inventory: SlotInventory, slot: int, source: Vector2i, item: InventoryItem, swap := false) -> bool:
	if item == null or item_at(source) != item:
		return false
	if inventory.can_insert_at(slot, item):
		return true
	var other := inventory.item_at(slot)
	return swap and inventory.can_replace_unit_at(slot, other, item) and can_place(other, source, source)


func remove_to(inventory: SlotInventory, slot: int, source: Vector2i, item: InventoryItem, swap := false) -> bool:
	if not can_remove_to(inventory, slot, source, item, swap):
		return false
	if inventory.can_insert_at(slot, item):
		_installed.erase(source)
		inventory.insert_at(slot, item)
	else:
		var other := inventory.item_at(slot)
		_installed[source] = other
		inventory.replace_unit_at(slot, other, item)
	changed.emit()
	return true


func attribute_bonus() -> Vector2i:
	var bonus := Vector2i.ZERO
	for item: InventoryItem in _installed.values():
		bonus += item.wearable.attribute_bonus()
	return bonus


func export_state() -> Array:
	var records: Array = []
	for anchor in _installed:
		var id := ContentRegistry.normalize_id(_installed[anchor].id)
		if anchor.x < 0:
			records.append([anchor.y, id])
		else:
			records.append([anchor, id])
	return records


func restore_state(records: Array, items: ContentRegistry) -> bool:
	var candidate := PlayerLoadout.new(_grid_size)
	for record: Variant in records:
		if not record is Array or record.size() != 2:
			return false
		if not (record[1] is String or record[1] is StringName):
			return false
		var item := items.find(StringName(record[1])) as InventoryItem
		var anchor: Vector2i
		if (record[0] is int and record[0] >= LoadoutEquipment.Category.HELMET
			and record[0] <= LoadoutEquipment.Category.BOOTS):
			anchor = armor_anchor(record[0])
		elif record[0] is Vector2i and record[0].x >= 0:
			anchor = record[0]
		else:
			return false
		if not candidate.can_place(item, anchor):
			return false
		candidate._installed[anchor] = item
	_installed = candidate._installed
	changed.emit()
	return true
