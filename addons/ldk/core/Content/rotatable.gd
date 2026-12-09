@tool
class_name Rotatable
extends Resource
## Permite girar em quartos de volta no eixo Y.

const STATE_ID := &"ldk:rotation"

## Intervalo, em segundos, entre giros repetidos de um bloco já colocado.
@export_range(0.05, 3.0, 0.01, "or_greater") var repeat_interval := 0.28


static func direction(turns: int) -> Vector3i:
	match turns & 3:
		1: return Vector3i.RIGHT
		2: return Vector3i.FORWARD
		3: return Vector3i.LEFT
		_: return Vector3i.BACK
