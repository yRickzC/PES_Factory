extends CanvasLayer

const Preferences = preload("res://addons/ldk/core/Settings/game_preferences.gd")
const THEME = preload("res://src/UI/Menu/pixel_menu_theme.tres")

var _read_position: Callable
var _read_hour: Callable
var _label := Label.new()
var _menu_open := false
var _last_cell: Vector3i
var _last_minute := -1


func configure(read_position: Callable, read_hour: Callable) -> void:
	_read_position = read_position
	_read_hour = read_hour


func set_menu_open(open: bool) -> void:
	_menu_open = open
	_sync_visibility()


func _ready() -> void:
	var panel := PanelContainer.new()
	panel.theme = THEME
	panel.position = Vector2(10, 10)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override(&"font_size", 11)
	panel.add_child(_label)
	add_child(panel)
	Preferences.current.options_changed.connect(_sync_visibility)
	_sync_visibility()


func _sync_visibility() -> void:
	visible = not _menu_open and Preferences.current.option(&"show_statistics")
	set_process(visible)
	if visible:
		_refresh()


func _process(_delta: float) -> void:
	_refresh()


func _refresh() -> void:
	var position: Vector3 = _read_position.call()
	var cell := Vector3i(position.floor())
	var hour: float = _read_hour.call()
	var minute := posmod(floori(hour * 60.0), 24 * 60)
	if cell == _last_cell and minute == _last_minute:
		return
	_last_cell = cell
	_last_minute = minute
	_label.text = "X %d   Y %d   Z %d\nHora  %02d:%02d" % [
		cell.x, cell.y, cell.z, floori(minute / 60.0), minute % 60
	]
