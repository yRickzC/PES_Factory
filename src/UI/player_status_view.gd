extends CanvasLayer

const StatusMeter = preload("res://src/UI/player_status_meter.gd")

@onready var _health: StatusMeter = %Health
@onready var _health_value: Label = %HealthValue
@onready var _mana: StatusMeter = %Mana
@onready var _mana_value: Label = %ManaValue


func set_health(current: int, maximum: int) -> void:
	_update_meter(_health, _health_value, current, maximum)


func set_mana(current: int, maximum: int) -> void:
	_update_meter(_mana, _mana_value, current, maximum)


func _update_meter(meter: StatusMeter, amount: Label, current: int, maximum: int) -> void:
	meter.set_amount(current, maximum)
	amount.text = "%d/%d" % [current, maximum]
