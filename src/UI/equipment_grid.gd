extends Control
## Desenha a grade Bumbles ou um único slot de armadura a partir do estado instalado.

const CELL_SIZE := 24
const CELL_COLOR := Color("#ecd9ad")
const BORDER_COLOR := Color("#8b7459")
const INSTALLED_COLOR := Color("#f8c671")
const VALID_COLOR := Color("#2a7658")
const INVALID_COLOR := Color("#a83c36")
const BUMBLES := LoadoutEquipment.Category.BUMBLES
const Drag = preload("res://src/UI/inventory_drag.gd")

var empty_icon: Texture2D
var _loadout: PlayerLoadout
var _inventory: SlotInventory
var _texture: Callable
var _category: int
var _dimensions: Vector2i
var _preview_rect := Rect2i()
var _preview_valid := false


func configure(loadout: PlayerLoadout, inventory: SlotInventory, texture: Callable, category: int = BUMBLES) -> void:
	_loadout = loadout
	_inventory = inventory
	_texture = texture
	_category = category
	_dimensions = loadout.grid_size() if category == BUMBLES else Vector2i.ONE
	custom_minimum_size = Vector2(_dimensions * CELL_SIZE)
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	size_flags_vertical = SIZE_SHRINK_BEGIN
	mouse_filter = MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_exited.connect(_clear_preview)
	visibility_changed.connect(_clear_preview)
	_loadout.changed.connect(queue_redraw)
	queue_redraw()


func _draw() -> void:
	if _loadout == null:
		return
	draw_rect(Rect2(Vector2.ZERO, Vector2(_dimensions * CELL_SIZE)), BORDER_COLOR)
	for y in _dimensions.y:
		for x in _dimensions.x:
			var cell_rect := Rect2(Vector2(Vector2i(x, y) * CELL_SIZE), Vector2.ONE * CELL_SIZE)
			draw_rect(cell_rect.grow(-1.0), CELL_COLOR)
	if _category == BUMBLES:
		for anchor in _loadout.anchors():
			if anchor.x >= 0:
				_draw_item(_loadout.item_at(anchor), anchor)
	else:
		var item := _loadout.item_at(PlayerLoadout.armor_anchor(_category))
		if item != null:
			_draw_item(item, Vector2i.ZERO)
		elif empty_icon != null:
			var position := ((Vector2.ONE * CELL_SIZE - empty_icon.get_size()) * 0.5).floor()
			draw_texture(empty_icon, position, Color(1, 1, 1, 0.55))
	if _preview_rect.has_area():
		var in_bounds := _preview_rect.intersection(Rect2i(Vector2i.ZERO, _dimensions))
		var color := VALID_COLOR if _preview_valid else INVALID_COLOR
		for y in range(in_bounds.position.y, in_bounds.end.y):
			for x in range(in_bounds.position.x, in_bounds.end.x):
				var cell_rect := Rect2(Vector2(Vector2i(x, y) * CELL_SIZE), Vector2.ONE * CELL_SIZE).grow(-1.0)
				draw_rect(cell_rect, Color(color, 0.4))
				draw_rect(cell_rect, color, false, 2.0)


func _draw_item(item: InventoryItem, anchor: Vector2i) -> void:
	if item == null:
		return
	var area := Rect2(Vector2(anchor * CELL_SIZE), Vector2(item.wearable.dimensions * CELL_SIZE))
	draw_rect(area.grow(-1.0), INSTALLED_COLOR)
	draw_rect(area.grow(-2.0), BORDER_COLOR, false, 1.0)
	var icon := _texture.call(item.icon_id) as Texture2D
	if icon != null and icon.get_width() > 0 and icon.get_height() > 0:
		var available := area.size - Vector2(8, 8)
		var scale_factor := minf(available.x / icon.get_width(), available.y / icon.get_height())
		var icon_size := (icon.get_size() * minf(scale_factor, 2.0)).floor()
		draw_texture_rect(icon, Rect2((area.get_center() - icon_size * 0.5).floor(), icon_size), false)


func _cell(at: Vector2) -> Vector2i:
	return Vector2i((at / CELL_SIZE).floor())


func _source_at(at: Vector2) -> Vector2i:
	if _category == BUMBLES:
		return _loadout.module_at(_cell(at))
	return PlayerLoadout.armor_anchor(_category)


func _destination(at: Vector2, drag: Drag) -> Vector2i:
	if _category != BUMBLES:
		return PlayerLoadout.armor_anchor(_category)
	return _cell(at) - drag.grab_offset


func _get_tooltip(at_position: Vector2) -> String:
	var item := _loadout.item_at(_source_at(at_position))
	if item == null:
		return tooltip_text
	var definition := item.wearable
	var bonus := definition.attribute_bonus()
	var lines := PackedStringArray([item.title])
	if _category == BUMBLES:
		lines.append("%d×%d células" % [definition.dimensions.x, definition.dimensions.y])
	if not definition.description.is_empty():
		lines.append(definition.description)
	if bonus.x > 0:
		lines.append("+%d de vida máxima" % bonus.x)
	if bonus.y > 0:
		lines.append("+%d de mana máxima" % bonus.y)
	return "\n".join(lines)


func _get_drag_data(at: Vector2) -> Variant:
	var source := _source_at(at)
	var item := _loadout.item_at(source)
	if item == null:
		return null
	var preview := Button.new()
	preview.text = item.title
	preview.icon = _texture.call(item.icon_id) as Texture2D
	preview.add_theme_stylebox_override(&"normal", get_theme_stylebox(&"normal", &"Button"))
	preview.add_theme_color_override(&"font_color", get_theme_color(&"font_color", &"Button"))
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_drag_preview(preview)
	var drag := Drag.new()
	drag.loadout = _loadout
	drag.anchor = source
	drag.item = item
	if _category == BUMBLES:
		drag.grab_offset = _cell(at) - source
	return drag


func _can_drop_data(at: Vector2, data: Variant) -> bool:
	var drag := data as Drag
	if drag == null:
		_clear_preview()
		return false
	var item := drag.item
	var moving := drag.loadout == _loadout
	var from_inventory := drag.inventory == _inventory
	if item == null or (not moving and not from_inventory):
		_clear_preview()
		return false
	var target := _destination(at, drag)
	var displaced := _source_at(at)
	var valid := (
		_loadout.can_move(drag.anchor, target, item, displaced) if moving
		else _loadout.can_install_from(_inventory, drag.slot, item, target, displaced)
	)
	var footprint := Rect2i(Vector2i.ZERO, Vector2i.ONE)
	if _category == BUMBLES:
		footprint.position = target
		if item.wearable != null:
			footprint.size = item.wearable.dimensions
	if _preview_rect != footprint or _preview_valid != valid:
		_preview_rect = footprint
		_preview_valid = valid
		queue_redraw()
	return valid


func _drop_data(at: Vector2, data: Variant) -> void:
	if not _can_drop_data(at, data):
		_clear_preview()
		return
	var drag := data as Drag
	var target := _destination(at, drag)
	var displaced := _source_at(at)
	if drag.loadout == _loadout:
		_loadout.move(drag.anchor, target, drag.item, displaced)
	else:
		_loadout.install_from(_inventory, drag.slot, drag.item, target, displaced)
	_clear_preview()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_clear_preview()


func _clear_preview() -> void:
	if _preview_rect.has_area():
		_preview_rect = Rect2i()
		queue_redraw()
