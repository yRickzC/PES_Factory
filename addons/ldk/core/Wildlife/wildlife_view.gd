class_name WildlifeView
extends Node3D
## Maps the actor's simulation clock to authored sprite poses.

const State = ActorStateMachine.State

@export var sprite: EntitySpriteView
@export var feedback_root: Node3D

@export var idle_row := 0
@export var stride_rows := PackedInt32Array()
@export var forage_rows := PackedInt32Array()
@export var death_rows := PackedInt32Array()
@export_range(0.1, 20.0, 0.1) var wander_gait_hz := 1.65
@export_range(0.1, 20.0, 0.1) var flee_gait_hz := 2.75
@export_range(0.1, 12.0, 0.1) var forage_hz := 3.2


func present(facing: Vector3, state: ActorStateMachine.State, elapsed: float, duration: float, moving: bool) -> void:
	if sprite == null:
		return
	var row := idle_row
	match state:
		State.WANDER, State.FLEE:
			if moving:
				var cadence := flee_gait_hz if state == State.FLEE else wander_gait_hz
				row = _row_at(stride_rows, fposmod(elapsed * cadence, 1.0))
		State.FORAGE:
			row = _row_at(forage_rows, fposmod(elapsed * forage_hz, 1.0))
		State.DEAD:
			row = _row_at(death_rows, elapsed / maxf(duration, 0.01))
	sprite.present(facing, row)


func _row_at(rows: PackedInt32Array, progress: float) -> int:
	if rows.is_empty():
		return idle_row
	return rows[clampi(int(progress * rows.size()), 0, rows.size() - 1)]
