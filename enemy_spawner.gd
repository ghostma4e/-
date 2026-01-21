extends Node2D

@export var enemy_scene: PackedScene = preload("res://enemy.tscn")
@export var spawn_distance: float = 750.0
@export var max_enemies: int = 30

# --- НОВАЯ ПЕРЕМЕННАЯ ДЛЯ МАСШТАБА ---
# Менять её нужно в Инспекторе узла Спавнера на каждой сцене отдельно
@export var enemy_scale: float = 1.0 

@export var enemy_textures: Array[String] = [
	"res://skeleton.png", 
	"res://slime.png", 
	"res://orc.png"
]

@onready var timer = $Timer
var player = null

func _ready():
	randomize()
	player = get_tree().current_scene.find_child("Игрок", true, false)
	if timer:
		timer.timeout.connect(_on_timer_timeout)
		timer.start()

func _on_timer_timeout():
	var current_enemies = get_tree().get_nodes_in_group("enemies").size()
	if is_instance_valid(player) and current_enemies < max_enemies:
		spawn_enemy()

func spawn_enemy():
	var enemy = enemy_scene.instantiate()
	
	# 1. Применяем масштаб СРАЗУ после создания объекта
	enemy.scale = Vector2(enemy_scale, enemy_scale)
	
	# 2. Настраиваем скин и характеристики
	if enemy_textures.size() > 0:
		var random_tex_path = enemy_textures[randi() % enemy_textures.size()]
		if enemy.has_method("apply_skin"):
			enemy.apply_skin(random_tex_path)
	
	# 3. Рассчитываем позицию
	var random_angle = randf() * TAU
	var spawn_pos = player.global_position + Vector2.RIGHT.rotated(random_angle) * spawn_distance
	enemy.global_position = spawn_pos
	
	# 4. Добавляем в мир
	get_tree().current_scene.add_child(enemy)
