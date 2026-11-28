class_name CityView
extends Node2D
## View do mapa em grade (A2), com a 1ª versão da pixel art (sprites de tools/gen_art.py).
## Escuta o EventBus; não conhece outras features. Quem marca embarque/destino é a cena de composição.

@export var cell_px: int = 20
@export var move_seconds: float = 1.0

const BUILDINGS: Array[Texture2D] = [
	preload("res://assets/sprites/building_0.png"), preload("res://assets/sprites/building_1.png"),
	preload("res://assets/sprites/building_2.png"), preload("res://assets/sprites/building_3.png"),
	preload("res://assets/sprites/building_4.png"), preload("res://assets/sprites/building_5.png"),
]
const PARK_BLOCK := preload("res://assets/sprites/park_block.png")
const CAR := {
	"right": preload("res://assets/sprites/car_right.png"), "left": preload("res://assets/sprites/car_left.png"),
	"up": preload("res://assets/sprites/car_up.png"), "down": preload("res://assets/sprites/car_down.png"),
}
const ICON_HOME := preload("res://assets/sprites/icon_home.png")
const ICON_GAS := preload("res://assets/sprites/icon_gas.png")
const ICON_DINER := preload("res://assets/sprites/icon_diner.png")
const ICON_WORKSHOP := preload("res://assets/sprites/icon_workshop.png")
const ICON_PARK := preload("res://assets/sprites/icon_park.png")
const PIN_PICKUP := preload("res://assets/sprites/pin_pickup.png")
const PIN_DROPOFF := preload("res://assets/sprites/pin_dropoff.png")

const COLOR_ASPHALT := Color8(58, 61, 79)
const COLOR_LINE := Color8(232, 227, 200, 140)
const INSET := 3  # calçada + prédio começam 3 px depois do cruzamento (ruas de 6 px)

var _car_px: Vector2
var _car_dir: String = "right"
var _pickup: Vector2i = Vector2i(-1, -1)
var _dropoff: Vector2i = Vector2i(-1, -1)
var _tween: Tween


func _ready() -> void:
	EventBus.car_drove.connect(_on_car_drove)
	EventBus.state_replaced.connect(_snap_to_state)
	_snap_to_state()


func map_size_px() -> Vector2:
	var city := Catalog.city()
	return Vector2(city.width_blocks, city.height_blocks) * cell_px


## Marca embarque (verde) e destino (vermelho). Use clear_markers() para tirar.
func set_markers(pickup: Vector2i, dropoff: Vector2i) -> void:
	_pickup = pickup
	_dropoff = dropoff
	queue_redraw()


func clear_markers() -> void:
	set_markers(Vector2i(-1, -1), Vector2i(-1, -1))


func _to_px(p: Vector2i) -> Vector2:
	return Vector2(p) * cell_px


func _snap_to_state() -> void:
	if _tween:
		_tween.kill()
	_car_px = _to_px(GameState.data.get_car_position())
	queue_redraw()


func _on_car_drove(_km: float, to: Vector2i) -> void:
	if _tween:
		_tween.kill()
	var from := Vector2i((_car_px / cell_px).round())
	var corners := Catalog.city().path_corners(from, to)
	if corners.size() < 2:  # já está no lugar: nada para animar
		_set_car_px(_to_px(to))
		return
	_tween = create_tween()
	var step_time := move_seconds / maxf(1.0, corners.size() - 1.0)
	for i in range(1, corners.size()):
		_tween.tween_method(_set_car_px, _to_px(corners[i - 1]), _to_px(corners[i]), step_time)


func _set_car_px(px: Vector2) -> void:
	var delta := px - _car_px
	if delta.length() > 0.01:
		if absf(delta.x) >= absf(delta.y):
			_car_dir = "right" if delta.x > 0 else "left"
		else:
			_car_dir = "down" if delta.y > 0 else "up"
	_car_px = px
	queue_redraw()


func _draw() -> void:
	var city := Catalog.city()
	var size := map_size_px()
	draw_rect(Rect2(Vector2.ZERO, size), COLOR_ASPHALT)
	_draw_lane_marks(city)
	var park_block := city.park - Vector2i(0, 1)
	for x in city.width_blocks:
		for y in city.height_blocks:
			var pos := Vector2(x, y) * cell_px + Vector2(INSET, INSET)
			if Vector2i(x, y) == park_block:
				draw_texture(PARK_BLOCK, pos)
			else:
				draw_texture(BUILDINGS[(x * 31 + y * 17 + x * y * 7) % BUILDINGS.size()], pos)

	_draw_icon(ICON_HOME, city.home)
	_draw_icon(ICON_GAS, city.gas_station)
	_draw_icon(ICON_DINER, city.diner)
	_draw_icon(ICON_WORKSHOP, city.workshop)
	_draw_icon(ICON_PARK, city.park)
	if city.is_inside(_pickup):
		draw_texture(PIN_PICKUP, _to_px(_pickup) - Vector2(3, 8))
	if city.is_inside(_dropoff):
		draw_texture(PIN_DROPOFF, _to_px(_dropoff) - Vector2(3, 8))
	draw_texture(CAR[_car_dir], (_car_px - Vector2(4, 4)).round())


## Faixas tracejadas no meio das ruas.
func _draw_lane_marks(city: CityLayout) -> void:
	for y in range(1, city.height_blocks):
		for x in range(0, city.width_blocks * cell_px, 6):
			draw_rect(Rect2(x + 1, y * cell_px, 3, 1), COLOR_LINE)
	for x in range(1, city.width_blocks):
		for y in range(0, city.height_blocks * cell_px, 6):
			draw_rect(Rect2(x * cell_px, y + 1, 1, 3), COLOR_LINE)


func _draw_icon(tex: Texture2D, p: Vector2i) -> void:
	draw_texture(tex, _to_px(p) - Vector2(5, 5))
