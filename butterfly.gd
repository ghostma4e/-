extends Area2D

var speed = 550.0
var damage = 4
var target = null
var creator = null

func set_owner_node(node):
	creator = node

func _ready():
	body_entered.connect(_on_body_entered)
	# Ищем цель сразу
	find_target()
	
	# Если через 5 секунд бабочка еще жива — удаляем, чтобы не висела в воздухе
	get_tree().create_timer(5.0).timeout.connect(func(): queue_free())

func _physics_process(delta):
	if is_instance_valid(target):
		# Вычисляем направление к врагу
		var direction = (target.global_position - global_position).normalized()
		
		# Плавно поворачиваемся к нему
		var current_dir = Vector2.RIGHT.rotated(rotation)
		var next_dir = current_dir.lerp(direction, 0.2)
		rotation = next_dir.angle()
		
		# ВАЖНО: Бабочка ВСЕГДА движется вперед со скоростью speed
		position += Vector2.RIGHT.rotated(rotation) * speed * delta
	else:
		# Если цели нет, летим просто прямо
		position += Vector2.RIGHT.rotated(rotation) * speed * delta
		# И пытаемся найти цель снова
		find_target()

func find_target():
	var closest_dist = 2000.0
	# Ищем среди всех узлов в группе "enemies"
	var enemies = get_tree().get_nodes_in_group("enemies")
	
	for e in enemies:
		if e == creator: continue
		
		var dist = global_position.distance_to(e.global_position)
		# Игнорируем тех, кто ближе 60 пикселей (чтобы не наводиться на себя)
		if dist < 60: continue 
		
		if dist < closest_dist:
			closest_dist = dist
			target = e

func _on_body_entered(body):
	# Если это враг (проверка по группе)
	if body.is_in_group("enemies") and body != creator:
		if body.has_method("take_damage"):
			body.take_damage(damage, global_position)
		# СРАЗУ УДАЛЯЕМ, чтобы не стояла на месте
		queue_free()
