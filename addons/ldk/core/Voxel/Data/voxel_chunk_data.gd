class_name VoxelChunkData
extends RefCounted
## Immutable after construction. Only mixed chunks allocate a cell buffer.

const SIZE := 16
const AREA := SIZE * SIZE
const VOLUME := AREA * SIZE
const DIRECTIONS: Array[Vector3i] = [
	Vector3i.RIGHT, Vector3i.LEFT, Vector3i.UP, Vector3i.DOWN,
	Vector3i.BACK, Vector3i.FORWARD,
]

var _uniform_id: int
var _cells := PackedByteArray()
var _wide_cells := PackedInt32Array()


## Takes ownership of one buffer. Empty buffers describe a uniform chunk.
func _init(cells := PackedByteArray(), uniform_id := 0, wide_cells := PackedInt32Array()) -> void:
	_uniform_id = uniform_id
	if not wide_cells.is_empty():
		assert(cells.is_empty() and wide_cells.size() == VOLUME)
		_uniform_id = wide_cells[0]
		for id in wide_cells:
			if id != _uniform_id:
				_wide_cells = wide_cells
				_uniform_id = -1
				break
		return
	if cells.is_empty():
		return
	assert(cells.size() == VOLUME)
	_uniform_id = cells[0]
	for id in cells:
		if id != _uniform_id:
			_cells = cells
			_uniform_id = -1
			return


static func chunk_of(cell: Vector3i) -> Vector3i:
	# Arithmetic right shift is floor division by 16, including negative cells.
	return Vector3i(cell.x >> 4, cell.y >> 4, cell.z >> 4)


static func local_of(cell: Vector3i) -> Vector3i:
	return Vector3i(cell.x & 15, cell.y & 15, cell.z & 15)


static func index_of(local: Vector3i) -> int:
	return local.x + SIZE * local.z + AREA * local.y


static func local_from_index(index: int) -> Vector3i:
	return Vector3i(index & 15, index >> 8, (index >> 4) & 15)


func uniform_id() -> int:
	return _uniform_id


func id_at(index: int) -> int:
	if _uniform_id >= 0:
		return _uniform_id
	return _cells[index] if _wide_cells.is_empty() else _wide_cells[index]


func contains_id(id: int) -> bool:
	if _uniform_id >= 0:
		return _uniform_id == id
	if not _wide_cells.is_empty():
		return _wide_cells.has(id)
	return id <= 255 and _cells.has(id)


static func turns_at(packed: PackedByteArray, index: int) -> int:
	return (packed[index >> 2] >> ((index & 3) << 1)) & 3 if not packed.is_empty() else 0


func payload_bytes() -> int:
	return _cells.size() + _wide_cells.size() * 4


func with_changes(changes: Dictionary[int, int]) -> VoxelChunkData:
	if changes.is_empty():
		return self
	var wide := not _wide_cells.is_empty() or _uniform_id > 255
	for id in changes.values():
		if id > 255:
			wide = true
			break
	if wide:
		var wide_cells := _wide_cells.duplicate()
		if wide_cells.is_empty():
			wide_cells.resize(VOLUME)
			if _uniform_id >= 0:
				wide_cells.fill(_uniform_id)
			else:
				for index in VOLUME:
					wide_cells[index] = _cells[index]
		for index in changes:
			wide_cells[index] = changes[index]
		return VoxelChunkData.new(PackedByteArray(), 0, wide_cells)
	var cells := _cells.duplicate()
	if _uniform_id >= 0:
		cells.resize(VOLUME)
		cells.fill(_uniform_id)
	for index in changes:
		cells[index] = changes[index]
	return VoxelChunkData.new(cells)
