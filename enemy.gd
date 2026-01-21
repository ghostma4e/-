extends CharacterBody2D

@export var speed: float = 150.0
@export var health: int = 3
@export var damage: int = 10

@onready var sprite = $Sprite2D
@onready var anim = $AnimationPlayer

var player = null
var attack_cooldown = false

# --- НОВАЯ ПЕРЕМЕННАЯ ДЛЯ ОТБРОСА ---
var knockback_velocity = Vector2.ZERO

func apply_skin(texture_path: String):
	var tex = load(texture_path)
	if tex and sprite:
		sprite.texture = tex
		var file_name = texture_path.get_file().to_lower()
		
		if "skeleton" in file_name:
			health = 4
			speed = 130.0
			damage = 5
		elif "slime" in file_name:
			health = 2
			speed = 180.0
			damage = 3
		elif "orc" in file_name:
			health = 10
			speed = 80.0
			damage = 15

func _ready():
	add_to_group("enemies")
	if sprite and sprite.texture:
		sprite.hframes = 10
		sprite.vframes = 5
	_find_player()

func _find_player():
	player = get_tree().current_scene.find_child("Игрок", true, false)

func _physics_process(_delta):
	if not is_instance_valid(player) or (player.has_method("is_dead") and player.is_dead):
		velocity = Vector2.ZERO
		if anim: anim.stop()
		return

	# 1. ДВИЖЕНИЕ К ИГРОКУ
	var direction = (player.global_position - global_position).normalized()
	var move_velocity = direction * speed
	
	# 2. ПРИМЕНЕНИЕ ОТБРОСА
	# Складываем обычную скорость и вектор отброса
	velocity = move_velocity + knockback_velocity
	
	# Постепенно уменьшаем отброс до нуля (0.1 - это плавность торможения)
	knockback_velocity = lerp(knockback_velocity, Vector2.ZERO, 0.1)
	
	move_and_slide()
	
	# АНИМАЦИЯ И ПОВОРОТ
	if velocity.length() > 0:
		if direction.x > 0.1:
			sprite.flip_h = false 
		elif direction.x < -0.1:
			sprite.flip_h = true
		
		if anim and anim.has_animation("Walk"):
			if anim.current_animation != "Walk":
				anim.play("Walk")
	else:
		if anim: anim.stop()

	if global_position.distance_to(player.global_position) < 60:
		_attack_player_logic()

func _attack_player_logic():
	if not attack_cooldown and is_instance_valid(player) and player.has_method("take_damage"):
		player.take_damage(damage)
		attack_cooldown = true
		await get_tree().create_timer(1.5).timeout
		attack_cooldown = false

# --- ИЗМЕНЕННАЯ ФУНКЦИЯ take_damage ---
func take_damage(amount, source_position = null):
	health -= amount
	
	# Если мы знаем, откуда пришел удар (позиция игрока), толкаем врага
	if source_position != null:
		var knock_direction = (global_position - source_position).normalized()
		knockback_velocity = knock_direction * 400.0 # 400.0 - сила толчка
	
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color.RED, 0.1)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)
	
	if health <= 0:
		die()

func die():
	# 1. Отключаем всё лишнее, чтобы мертвый враг не мешал
	set_physics_process(false) # Враг перестает двигаться и атаковать
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true) # Перестает сталкиваться
	
	# 2. Создаем эффект плавного исчезновения (прозрачности)
	var tween = create_tween()
	
	# Параметры: анимируем свойство "modulate" (цвет и прозрачность)
	# Делаем его полностью прозрачным за 0.5 секунды
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	
	# 3. Удаляем врага только ПОСЛЕ того, как анимация закончится
	tween.finished.connect(func(): queue_free())
