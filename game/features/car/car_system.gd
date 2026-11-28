class_name CarSystem
extends Node
## Porta de entrada da feature car (AR9.3): andar pela cidade, combustível, guincho,
## desgaste e oficina (M7).

signal notice(text: String)

const SERVICE := preload("res://features/car/data/car_service_config.tres")


func _ready() -> void:
	EventBus.car_drove.connect(_on_car_drove)


## Dirige até [param target]. Retorna false (e avisa) se o combustível não der.
func drive_to(target: Vector2i) -> bool:
	var s := GameState.data
	var car := Catalog.car(str(s.car["id"]))
	var city := Catalog.city()
	var km := city.distance_km(s.get_car_position(), target)
	if km <= 0.0:
		return true
	if not CarRules.can_drive(float(s.car["fuel"]), km, car):
		notice.emit("Combustível não dá para ir até lá. Use \"Abastecer\" (o guincho leva ao posto).")
		return false
	Clock.advance(city.drive_minutes(km))
	EventBus.car_drove.emit(km, target)
	return true


## Vai ao posto (ou chama o guincho, se não der para chegar) e enche o tanque com o dinheiro que tiver.
func refuel_at_station() -> void:
	var s := GameState.data
	var car := Catalog.car(str(s.car["id"]))
	var fuel := Catalog.fuel(car.fuel_id)
	var city := Catalog.city()
	var km := city.distance_km(s.get_car_position(), city.gas_station)
	var plan := CarRules.refuel_plan(float(s.car["fuel"]), km, s.money_cents, car, fuel, SERVICE)
	if not plan["ok"]:
		notice.emit(plan["reason"])
		return

	if plan["tow"]:
		Clock.advance(SERVICE.tow_minutes)
		EventBus.car_drove.emit(0.0, city.gas_station)  # guincho: anda sem gastar combustível
	elif km > 0.0:
		Clock.advance(city.drive_minutes(km))
		EventBus.car_drove.emit(km, city.gas_station)
	if plan["liters"] > 0.0:
		Clock.advance(fuel.refuel_minutes)
	s.car["fuel"] = plan["final_fraction"]
	EventBus.money_spent.emit(plan["cost_cents"], "combustível")
	EventBus.car_changed.emit()
	var text := "Abasteceu %.1f L de %s por $ %.2f." % [
			plan["liters"], fuel.display_name.to_lower(), plan["fuel_cost_cents"] / 100.0]
	if plan["tow"]:
		text = "Guincho até o posto: $ %.2f. " % (plan["tow_cost_cents"] / 100.0) + text
	notice.emit(text)


## Leva à oficina e zera o desgaste.
func repair_at_workshop() -> void:
	var s := GameState.data
	var car := Catalog.car(str(s.car["id"]))
	var wear := float(s.car["wear"])
	if wear < 0.01:
		notice.emit("O carro está em bom estado.")
		return
	var cost := CarRules.repair_cost(wear, car)
	if s.money_cents < cost:
		notice.emit("O conserto custa $ %.2f e você não tem." % (cost / 100.0))
		return
	if not drive_to(Catalog.city().workshop):
		return
	Clock.advance(SERVICE.repair_minutes)
	s.car["wear"] = 0.0
	EventBus.money_spent.emit(cost, "oficina")
	EventBus.car_changed.emit()
	notice.emit("Oficina: carro revisado por $ %.2f." % (cost / 100.0))


## Troca o modelo alugado (protótipo: comparar gasolina x álcool). Mantém os litros que estavam no tanque.
func switch_car(car_id: String) -> void:
	var s := GameState.data
	var old_car := Catalog.car(str(s.car["id"]))
	var car := Catalog.car(car_id)
	var liters := old_car.liters_in_tank(float(s.car["fuel"]))
	s.car["id"] = car.id
	s.car["fuel"] = clampf(liters / car.tank_liters, 0.0, 1.0) if car.tank_liters > 0.0 else 0.0
	EventBus.car_changed.emit()
	notice.emit("Agora com: %s" % car.display_name)


func _on_car_drove(km: float, to: Vector2i) -> void:
	var s := GameState.data
	var car := Catalog.car(str(s.car["id"]))
	s.car["fuel"] = CarRules.fuel_after_driving(float(s.car["fuel"]), km, car)
	var was_broken := CarRules.is_broken(float(s.car["wear"]))
	s.car["wear"] = CarRules.wear_after_driving(float(s.car["wear"]), km, car)
	s.set_car_position(to)
	if not was_broken and CarRules.is_broken(float(s.car["wear"])):
		notice.emit("O carro quebrou! Leve à oficina.")
	EventBus.car_changed.emit()
