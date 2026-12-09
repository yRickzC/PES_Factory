extends RefCounted
## Extends a horizontal run of conveyors one adjacent cell at a time.

var active := false
var cell: Vector3i
var _last_step := Vector3i.ZERO


func begin(anchor: Vector3i) -> void:
	active = true
	cell = anchor
	_last_step = Vector3i.ZERO


func clear() -> void:
	active = false


func extend_to(
	world: VoxelWorld, destination: Vector3i, definition: VoxelBlock, place: Callable
) -> void:
	if not active or cell.y != destination.y or cell == destination:
		return
	var block_id := world.get_block(cell)
	if world.block_definition_at(cell) != definition:
		clear()
		return
	var first_axis := _preferred_axis(destination - cell)
	while active and cell != destination:
		var step := _step_toward(destination - cell, first_axis)
		var next := cell + step
		var turns := _turns_for_step(step, definition.quarter_turns)
		if world.get_block(next) == block_id or not bool(place.call(next, turns)):
			break
		world.set_block_orientation(cell, turns)
		cell = next
		_last_step = step


static func _turns_for_step(step: Vector3i, base_turns: int) -> int:
	for turns in 4:
		if Rotatable.direction(base_turns + turns) == step:
			return turns
	return 0


func _preferred_axis(delta: Vector3i) -> int:
	var x := absi(delta.x)
	var z := absi(delta.z)
	return Vector3i.AXIS_X if x > z or (x == z and _last_step.z == 0) else Vector3i.AXIS_Z


static func _step_toward(delta: Vector3i, first_axis: int) -> Vector3i:
	if delta.z == 0 or (delta.x != 0 and first_axis == Vector3i.AXIS_X):
		return Vector3i(signi(delta.x), 0, 0)
	return Vector3i(0, 0, signi(delta.z))
