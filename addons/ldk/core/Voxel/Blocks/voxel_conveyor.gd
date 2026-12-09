@tool
class_name VoxelConveyor
extends Resource
## Transporte em uma faixa horizontal. O modelo deve apontar para +Z antes de girar.

## Velocidade em blocos por segundo. Também controla a animação dos roletes.
@export_range(0.1, 16.0, 0.1) var speed := 1.5
## Altura da superfície de transporte em relação à base da célula.
@export_range(0.0, 1.0, 0.01) var surface_height := 0.25
