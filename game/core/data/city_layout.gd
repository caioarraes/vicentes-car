class_name CityLayout
extends Resource
## Cidade em grade de ruas retas (A2). Pontos são cruzamentos: x em 0..width_blocks, y em 0..height_blocks.
## Distância = quarteirões andados (Manhattan) × km por quarteirão.

@export var width_blocks: int = 12
@export var height_blocks: int = 8
@export var km_per_block: float = 0.5
## Velocidade média na cidade (minutos por km).
@export var minutes_per_km: float = 2.0
@export var home: Vector2i = Vector2i(1, 6)
@export var gas_station: Vector2i = Vector2i(9, 2)
@export var diner: Vector2i = Vector2i(5, 4)      ## lanchonete
@export var workshop: Vector2i = Vector2i(11, 7)  ## oficina
@export var park: Vector2i = Vector2i(3, 1)       ## praça (folga)


func distance_km(a: Vector2i, b: Vector2i) -> float:
	return (absi(a.x - b.x) + absi(a.y - b.y)) * km_per_block


func drive_minutes(km: float) -> int:
	return ceili(maxf(km, 0.0) * minutes_per_km)


func is_inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x <= width_blocks and p.y <= height_blocks


func random_point(rng: RandomNumberGenerator) -> Vector2i:
	return Vector2i(rng.randi_range(0, width_blocks), rng.randi_range(0, height_blocks))


## Caminho em "L" pelas ruas (primeiro na horizontal), para desenhar/animar.
func path_corners(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var corners: Array[Vector2i] = [a]
	var corner := Vector2i(b.x, a.y)
	if corner != a and corner != b:
		corners.append(corner)
	if b != a:
		corners.append(b)
	return corners
