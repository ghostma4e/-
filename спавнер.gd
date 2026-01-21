extends Node2D

# Тяни сюда файл врага
@export var enemy_scene: PackedScene = preload("res://враг.tscn") 
# Дистанция появления
@export var spawn_distance: float = 700.0
# Масштаб врага для ЭТОГО уровня (меняй в инспекторе)
@export var enemy_scale: float = 1.0

# Список текстур для выбора
@export var enemy_textures: Array[String] = [
	"res://skeleton.png", 
	"res://slime.png", 
	"res://orc.png"
]

func _on_timer_timeout():
	# 1. Ищем игрока
	var player = get_tree().root.find_child("Игрок", true, false)
	
	if is_instance_valid(player):
		var enemy = enemy_scene.instantiate()
		
		# --- НОВАЯ ЛОГИКА МАСШТАБА ---
		enemy.scale = Vector2(enemy_scale, enemy_scale)
		
		# --- НОВАЯ ЛОГИКА ТЕКСТУР ---
		if enemy_textures.size() > 0:
			var random_tex = enemy_textures[randi() % enemy_textures.size()]
			if enemy.has_method("apply_skin"):
				enemy.apply_skin(random_tex)
		
		# 2. Создаем случайный угол
		var angle = randf() * TAU # TAU это PI * 2
		
		# 3. Дистанция появления
		var direction = Vector2.RIGHT.rotated(angle)
		var spawn_position = player.global_position + direction * spawn_distance
		
		enemy.global_position = spawn_position
		
		# 4. Добавляем врага (лучше в current_scene, чтобы не зависеть от иерархии)
		get_tree().current_scene.add_child(enemy)
