class_name VoxelConveyorNetwork
extends RefCounted
## A track carries one item. Active chunks advance in a single simulation step.

signal cargo_changed

const Chunk = preload("res://addons/ldk/core/Voxel/Data/voxel_chunk_data.gd")
const HORIZONTAL := [Vector3i.RIGHT, Vector3i.LEFT, Vector3i.BACK, Vector3i.FORWARD]
const NO_INLET := 4
const STOP_OFFSET := 0.88

class Track extends RefCounted:
	var cell: Vector3i
	var direction: Vector3i
	var speed: float
	var height: float
	var connected := false
	var cargo_slot := -1
	var overshoot := 0.0

class Segment extends RefCounted:
	var tracks: Dictionary[int, Track] = {}
	var cells := PackedInt32Array()
	var items := PackedInt32Array()
	var progress := PackedFloat32Array()
	var inlets := PackedByteArray()

var _world: VoxelWorld
var _segments: Dictionary[Vector3i, Segment] = {}
var _active: Dictionary[Vector3i, Segment] = {}
var _parked: Dictionary[Vector3i, Dictionary] = {}
var _item_slots: Dictionary[StringName, int] = {}
var _items: Array[InventoryItem] = []
var _ready_to_transfer: Array[Track] = []


func configure(world: VoxelWorld, registry: ContentRegistry) -> void:
	_world = world
	for id in registry.ids():
		var item := registry.find(id) as InventoryItem
		if item != null:
			_item_slots[id] = _items.size()
			_items.append(item)
	world.chunk_ready.connect(_load_chunk)
	world.chunk_unloaded.connect(_unload_chunk)
	world.blocks_changed.connect(_update_cells)
	world.block_rotated.connect(_update_cell)
	world.replacement_allowed = _can_replace


func insert(cell: Vector3i, item: InventoryItem) -> bool:
	var track := _track_at(cell)
	var item_slot := _item_slots.get(ContentRegistry.normalize_id(item.id), -1) as int
	if track == null or track.cargo_slot >= 0 or item_slot < 0 or not _can_replace(cell):
		return false
	_push(track, item_slot, 0.5)
	cargo_changed.emit()
	return true


func item_at(cell: Vector3i) -> InventoryItem:
	var track := _track_at(cell)
	if track == null or track.cargo_slot < 0:
		return null
	return _items[_segments[Chunk.chunk_of(cell)].items[track.cargo_slot]]


func take(cell: Vector3i) -> InventoryItem:
	var item := item_at(cell)
	if item != null:
		_pop(_track_at(cell))
		cargo_changed.emit()
	return item


func advance(delta: float) -> void:
	if _active.is_empty() or delta <= 0.0:
		return
	var changed := false
	_ready_to_transfer.clear()
	for coord in _active:
		var segment := _active[coord]
		for slot in segment.cells.size():
			var track := segment.tracks[segment.cells[slot]]
			var destination := _track_at(track.cell + track.direction) if track.connected else null
			var free := destination != null and destination.cargo_slot < 0
			var limit := 1.0 if free else STOP_OFFSET
			var previous := segment.progress[slot]
			var advance_to := previous + track.speed * delta
			var next := maxf(previous, minf(advance_to, limit))
			segment.progress[slot] = next
			changed = changed or segment.progress[slot] != previous
			if free and next >= 1.0:
				track.overshoot = (advance_to - 1.0) / track.speed
				_ready_to_transfer.append(track)
	# Use the same order for competing inlets regardless of chunk load order.
	if _ready_to_transfer.size() > 1:
		_ready_to_transfer.sort_custom(func(a: Track, b: Track) -> bool: return a.cell < b.cell)
	for source in _ready_to_transfer:
		var destination := _track_at(source.cell + source.direction)
		if destination.cargo_slot >= 0:
			continue
		var carried := minf(source.overshoot * destination.speed, STOP_OFFSET)
		_push(destination, _pop(source), carried, HORIZONTAL.find(source.direction))
		changed = true
	if changed:
		cargo_changed.emit()


func visit_cargo(visit: Callable) -> void:
	for coord in _active:
		var segment := _active[coord]
		for slot in segment.cells.size():
			var track := segment.tracks[segment.cells[slot]]
			var lift := Vector3(0.5, track.height, 0.5)
			var position := Vector3(track.cell) + lift
			var offset := segment.progress[slot] - 0.5
			var inlet := segment.inlets[slot]
			var direction: Vector3i = HORIZONTAL[inlet] if offset < 0.0 and inlet < NO_INLET else track.direction
			position += Vector3(direction) * offset
			visit.call(_items[segment.items[slot]], position)


func export_state() -> Array:
	var rows: Array = []
	for coord in _parked:
		var parked := _parked[coord]
		for index: int in parked:
			var entry: Array = parked[index]
			rows.append([coord * Chunk.SIZE + Chunk.local_from_index(index), entry[0], entry[1], entry[2]])
	for segment: Segment in _active.values():
		for slot in segment.cells.size():
			var track := segment.tracks[segment.cells[slot]]
			rows.append([track.cell, _items[segment.items[slot]].id, segment.progress[slot], segment.inlets[slot]])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return rows


func restore_state(rows: Variant) -> bool:
	if not rows is Array:
		return false
	var parked: Dictionary[Vector3i, Dictionary] = {}
	for value: Variant in rows:
		if not value is Array or value.size() not in [3, 4]:
			return false
		var row: Array = value
		if not row[0] is Vector3i or not (row[1] is StringName or row[1] is String):
			return false
		var id := ContentRegistry.normalize_id(StringName(row[1]))
		if ContentRegistry.namespace_of(id).is_empty() or not (row[2] is float or row[2] is int):
			return false
		var position := float(row[2])
		if not is_finite(position) or position < 0.0 or position > 1.0:
			return false
		var inlet: Variant = row[3] if row.size() == 4 else NO_INLET
		if not inlet is int or inlet < 0 or inlet > NO_INLET:
			return false
		var cell: Vector3i = row[0]
		var coord := Chunk.chunk_of(cell)
		var chunk_state: Dictionary = parked.get_or_add(coord, {})
		var index := _index(cell)
		if chunk_state.has(index):
			return false
		chunk_state[index] = [id, position, inlet]
	_parked = parked
	return true


func _load_chunk(coord: Vector3i) -> void:
	var cells := _world.transport_cells(coord)
	for cell in cells:
		_register_track(cell)
	for cell in cells:
		_update_outlets(cell)
	if _active.has(coord):
		cargo_changed.emit()


func _unload_chunk(coord: Vector3i) -> void:
	var segment: Segment = _segments.get(coord)
	if segment == null:
		return
	_segments.erase(coord)
	if _active.erase(coord):
		var parked: Dictionary = _parked.get_or_add(coord, {})
		for slot in segment.cells.size():
			parked[segment.cells[slot]] = [_items[segment.items[slot]].id, segment.progress[slot], segment.inlets[slot]]
		cargo_changed.emit()
	for index in segment.tracks:
		var local := Chunk.local_from_index(index)
		if local.x == 0 or local.x == Chunk.SIZE - 1 or local.z == 0 or local.z == Chunk.SIZE - 1:
			_update_outlets(segment.tracks[index].cell)


func _update_cells(cells: Array[Vector3i]) -> void:
	for cell in cells:
		if not _world.is_chunk_ready(Chunk.chunk_of(cell)):
			continue
		var track := _track_at(cell)
		if track == null:
			if _world.is_conveyor_at(cell):
				_register_track(cell)
		else:
			var coord := Chunk.chunk_of(cell)
			var segment := _segments[coord]
			segment.tracks.erase(_index(cell))
			if segment.tracks.is_empty():
				_segments.erase(coord)
			if _world.is_conveyor_at(cell):
				_register_track(cell)
		_update_outlets(cell)


func _update_cell(cell: Vector3i) -> void:
	var track := _track_at(cell)
	if track == null:
		return
	track.direction = _direction_at(cell)
	_update_outlets(cell)
	if track.cargo_slot >= 0:
		cargo_changed.emit()


func _register_track(cell: Vector3i) -> void:
	var definition := _world.block_definition_at(cell)
	var track := Track.new()
	track.cell = cell
	track.speed = clampf(definition.conveyor.speed, 0.1, 16.0)
	track.height = definition.conveyor.surface_height
	track.direction = _direction_at(cell)
	var coord := Chunk.chunk_of(cell)
	if not _segments.has(coord):
		_segments[coord] = Segment.new()
	var index := _index(cell)
	_segments[coord].tracks[index] = track
	var parked: Dictionary = _parked.get(coord, {})
	if parked.has(index):
		var row: Array = parked[index]
		var item_slot: int = _item_slots.get(ContentRegistry.normalize_id(row[0]), -1)
		if item_slot >= 0:
			_push(track, item_slot, row[1], row[2])
			parked.erase(index)
			if parked.is_empty():
				_parked.erase(coord)


func _update_outlets(cell: Vector3i) -> void:
	_update_outlet(_track_at(cell))
	for direction: Vector3i in HORIZONTAL:
		_update_outlet(_track_at(cell + direction))


func _update_outlet(track: Track) -> void:
	if track == null:
		return
	var other := _track_at(track.cell + track.direction)
	track.connected = other != null and other.direction != -track.direction


func _direction_at(cell: Vector3i) -> Vector3i:
	var definition := _world.block_definition_at(cell)
	return Rotatable.direction(definition.quarter_turns + _world.orientation_at(cell))


func _track_at(cell: Vector3i) -> Track:
	var segment: Segment = _segments.get(Chunk.chunk_of(cell))
	return segment.tracks.get(_index(cell)) if segment != null else null


func _can_replace(cell: Vector3i) -> bool:
	var track := _track_at(cell)
	if track != null and track.cargo_slot >= 0:
		return false
	var parked: Dictionary = _parked.get(Chunk.chunk_of(cell), {})
	return not parked.has(_index(cell))


func _push(track: Track, item: int, progress: float, inlet := NO_INLET) -> void:
	var coord := Chunk.chunk_of(track.cell)
	var segment := _segments[coord]
	track.cargo_slot = segment.cells.size()
	segment.cells.append(_index(track.cell))
	segment.items.append(item)
	segment.progress.append(progress)
	segment.inlets.append(inlet)
	_active[coord] = segment


func _pop(track: Track) -> int:
	var coord := Chunk.chunk_of(track.cell)
	var segment := _segments[coord]
	var slot := track.cargo_slot
	var last := segment.cells.size() - 1
	var item := segment.items[slot]
	if slot != last:
		var moved := segment.cells[last]
		segment.cells[slot] = moved
		segment.items[slot] = segment.items[last]
		segment.progress[slot] = segment.progress[last]
		segment.inlets[slot] = segment.inlets[last]
		segment.tracks[moved].cargo_slot = slot
	segment.cells.resize(last)
	segment.items.resize(last)
	segment.progress.resize(last)
	segment.inlets.resize(last)
	track.cargo_slot = -1
	if last == 0:
		_active.erase(coord)
	return item


static func _index(cell: Vector3i) -> int:
	return Chunk.index_of(Chunk.local_of(cell))
