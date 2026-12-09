class_name VoxelConveyorView
extends Node3D
## Each item graphic gets one reusable batch for resident cargo.

var _network: VoxelConveyorNetwork
var _texture_for: Callable
var _batches: Dictionary[InventoryItem, MultiMesh] = {}
var _counts: Dictionary[InventoryItem, int] = {}
var _positions: Dictionary[InventoryItem, Array] = {}
var _redraw_pending := false


func configure(network: VoxelConveyorNetwork, texture_for: Callable) -> void:
	_network = network
	_texture_for = texture_for
	network.cargo_changed.connect(_queue_redraw)


func _queue_redraw() -> void:
	if not _redraw_pending:
		_redraw_pending = true
		_redraw.call_deferred()


func _redraw() -> void:
	_redraw_pending = false
	_positions.clear()
	_network.visit_cargo(_collect_position)
	for item in _counts:
		_batches[item].visible_instance_count = 0
	_counts.clear()
	for item in _positions:
		var positions := _positions[item]
		var batch: MultiMesh = _batches.get(item)
		if batch == null:
			batch = _create_batch(item)
		var capacity := maxi(batch.instance_count, 8)
		while capacity < positions.size():
			capacity *= 2
		if capacity != batch.instance_count:
			batch.instance_count = capacity
		for index in positions.size():
			batch.set_instance_transform(index, Transform3D(Basis.IDENTITY, positions[index]))
		batch.visible_instance_count = positions.size()
		_counts[item] = positions.size()


func _collect_position(item: InventoryItem, position: Vector3) -> void:
	if not _positions.has(item):
		_positions[item] = [] as Array[Vector3]
	var positions: Array[Vector3] = _positions[item]
	positions.append(position + Vector3.UP * 0.17)


func _create_batch(item: InventoryItem) -> MultiMesh:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.34, 0.34)
	var material := StandardMaterial3D.new()
	material.albedo_texture = _texture_for.call(item.icon_id)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mesh.material = material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = batch
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	_batches[item] = batch
	return batch
