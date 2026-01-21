extends CharacterBody2D

var speed = 150.0

func _physics_process(delta):
	# Ищем игрока в самой главной сцене по его имени
	# ВАЖНО: Напиши тут имя узла игрока точно так, как оно написано слева в дереве сцен
	var player = get_tree().root.find_child("Игрок", true, false)
	
	if player:
		# Направление = (Позиция цели - Моя позиция).Нормализация
		var direction = global_position.direction_to(player.global_position)
		
		velocity = direction * speed
		move_and_slide()
	else:
		# Если враг не нашел игрока, он напишет об этом внизу в "Вывод"
		print("Я не вижу игрока! Проверь имя узла.")








func _on_зона_урона_body_entered(body: Node2D) -> void:
	# Мы проверяем, совпадает ли имя того, кто вошел, с именем твоего игрока
	if body.name == "Игрок":
		print("БОНЬК!") # Это напишется внизу для проверки
		get_tree().reload_current_scene() # Это перезагрузит игру
