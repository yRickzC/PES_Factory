extends Control

enum Symbol { HEART, FLAME }

const SEGMENTS := 10
const BORDER := Color(0.18, 0.28, 0.31, 1)
const SHADOW := Color(0.13, 0.21, 0.24, 0.52)
const SLOT := Color(0.93, 0.85, 0.67, 1)
const TRACK := Color("#34484e")
const HEART := [
	"000000000000",
	"001100011000",
	"014310132100",
	"143331333210",
	"143333333210",
	"133333332210",
	"013333322100",
	"001333221000",
	"000132210000",
	"000012100000",
	"000001000000",
	"000000000000",
]
const FLAME := [
	"000000100000",
	"000001310000",
	"000001331000",
	"000013331000",
	"001013433100",
	"013134433100",
	"013334432210",
	"013344332210",
	"013344322210",
	"001343222100",
	"000112211000",
	"000001100000",
]

@export var symbol: Symbol = Symbol.HEART
@export var fill_color := Color("#b53b4c")

var _fraction := 0.0


func _ready() -> void:
	resized.connect(queue_redraw)


func set_amount(current: int, maximum: int) -> void:
	_fraction = clampf(float(current) / maxi(1, maximum), 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	var badge_x := floorf(size.x) - 20.0
	_draw_frame(Rect2(0, 3, badge_x + 3, 14))

	var track := Rect2(3, 6, badge_x - 3, 8)
	draw_rect(track, TRACK)
	var fill_width := roundf(track.size.x * _fraction)
	if fill_width > 0.0:
		draw_rect(Rect2(track.position, Vector2(fill_width, track.size.y)), fill_color)
		draw_rect(Rect2(track.position, Vector2(fill_width, 1)), fill_color.lightened(0.23))
		draw_rect(Rect2(track.position + Vector2(0, 7), Vector2(fill_width, 1)), fill_color.darkened(0.28))
	for segment in range(1, SEGMENTS):
		var x := track.position.x + roundf(track.size.x * segment / SEGMENTS)
		draw_rect(Rect2(x, track.position.y, 1, track.size.y), SHADOW)

	var badge := Rect2(badge_x, 0, 20, 20)
	_draw_frame(badge)
	_draw_symbol(badge.position + Vector2(4, 4))


func _draw_frame(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position + Vector2(2, 2), rect.size), SHADOW)
	draw_rect(rect, BORDER)
	draw_rect(rect.grow(-2), SLOT)


func _draw_symbol(origin: Vector2) -> void:
	var pixels: Array = HEART if symbol == Symbol.HEART else FLAME
	# Zero is transparent. The other digits select shades from outline to highlight.
	var palette := [Color.TRANSPARENT, BORDER, fill_color.darkened(0.35), fill_color, fill_color.lightened(0.75)]
	for y in range(pixels.size()):
		var row: String = pixels[y]
		for x in range(row.length()):
			var shade := row.unicode_at(x) - 48
			if shade != 0:
				draw_rect(Rect2(origin + Vector2(x, y), Vector2.ONE), palette[shade])
