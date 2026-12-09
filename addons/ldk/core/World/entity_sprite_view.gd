class_name EntitySpriteView
extends Sprite3D
## Presents poses from an atlas on the same vertical plane as the Explorer.

## Columns ordered from +Z toward +X. A single entry gives a nondirectional sprite.
@export var facing_columns := PackedInt32Array([0])
## Reuse the opposite direction's artwork for headings to the left of the camera.
@export var mirror_left := false

var _direction_index := 0


func present(facing: Vector3, pose_row: int) -> void:
	var direction_count := facing_columns.size()
	if direction_count == 0:
		return
	if not is_zero_approx(facing.x) or not is_zero_approx(facing.z):
		var sector := atan2(facing.x, facing.z) * direction_count / TAU
		_direction_index = posmod(roundi(sector), direction_count)
	var next_frame := Vector2i(
		clampi(facing_columns[_direction_index], 0, hframes - 1),
		clampi(pose_row, 0, vframes - 1)
	)
	var mirrored := mirror_left and 2 * _direction_index > direction_count
	if frame_coords != next_frame:
		frame_coords = next_frame
	if flip_h != mirrored:
		flip_h = mirrored
