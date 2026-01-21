extends Node2D

func _ready():
	# 1. Ищем игрока
	var player = find_child("Игрок")
	
	if player:
		# Увеличиваем персонажа в 3 раза
		player.scale = Vector2(8, 8)
	
		# 2. Ищем камеру внутри игрока
		var camera = player.find_child("Camera2D") 
		
		if camera:
			# Устанавливаем масштаб камеры (0.8 — это небольшой зум-аут, чтобы видеть больше)
			camera.zoom = Vector2(0.5, 0.5)
		else:
			print("Камера не найдена внутри игрока!")
	else:
		print("Игрок не найден на сцене уровня!")

# 3. ИСПРАВЛЕННАЯ ФУНКЦИЯ УДАРА
# Эта функция сработает, когда зона удара игрока коснется врага
func _on_attack_area_body_entered(body: Node2D) -> void:
	# Проверяем, что объект, в который мы попали — враг
	if body.is_in_group("enemies"):
		if body.has_method("take_damage"):
			# Наносим урон (например, 2 единицы)
			body.take_damage(2)
			print("Удар по врагу: ", body.name)
