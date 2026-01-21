extends CharacterBody2D

# --- ПЕРЕМЕННЫЕ СОСТОЯНИЯ ---
var is_attacking = false
var is_dead = false
var health = 100
var current_hero_name = "goblin" 
var last_side = "Down" 
var can_take_damage = true 
var projectile_scene = preload("res://projectile.tscn")
var butterfly_scene = preload("res://butterfly.tscn")

# --- НАСТРОЙКИ ГЕРОЕВ (Урон и скорость) ---
var hero_settings = {
	"goblin": {"damage": 2, "speed": 1.0},
	"knight": {"damage": 5, "speed": 1.5},
	"wizard": {"damage": 3, "speed": 1.2},
	"girl": {"damage": 1, "speed": 2} # Добавь эту строку
}
var current_damage = 2
var attack_speed = 1.0 
var attack_timer = 0.0

@onready var anim = $AnimationPlayer
@onready var sprite = $Sprite2D

# Используем @onready через $ — это самый надежный способ в Godot 4
@onready var attack_area_node = $AttackArea
@onready var attack_collision = $AttackArea/CollisionShape2D
@onready var attack_effect = $AttackEffect 


func _ready():
	if Global.выбранный_персонаж_путь == "":
		Global.выбранный_персонаж_путь = "res://goblin_Down.png"
	
	var full_path = Global.выбранный_персонаж_путь
	var file_name = full_path.get_file().get_basename() 
	current_hero_name = file_name.split("_")[0] 
	
	# Подгружаем настройки урона для выбранного героя
	if hero_settings.has(current_hero_name):
		current_damage = hero_settings[current_hero_name]["damage"]
		attack_speed = hero_settings[current_hero_name]["speed"]
	
	update_hero_texture(full_path)
	
	# Безопасная проверка при старте
	if attack_collision:
		attack_collision.disabled = true
	if attack_effect:
		attack_effect.visible = false

func update_hero_texture(path: String):
	if not FileAccess.file_exists(path): return
	var new_tex = load(path)
	if new_tex:
		sprite.texture = new_tex
		sprite.hframes = 9
		sprite.vframes = 1
		sprite.region_enabled = true
		sprite.region_rect = Rect2(0, 0, new_tex.get_width(), new_tex.get_height())

func _physics_process(delta):
	if is_dead: return

	attack_timer += delta
	if attack_timer >= attack_speed:
		auto_attack()
		attack_timer = 0.0
	
	var direction = Input.get_vector("Влево", "Вправо", "Вверх", "Вниз")
	velocity = direction * 400.0
	move_and_slide()

	var current_side = last_side
	if direction != Vector2.ZERO:
		if abs(direction.x) >= abs(direction.y):
			current_side = "Right" if direction.x > 0 else "Left"
		else:
			current_side = "Down" if direction.y > 0 else "Up"
		last_side = current_side 
	
	_rotate_attack_area()

	# Логика смены текстур
	var texture_side = current_side
	if current_side == "Right":
		sprite.flip_h = true
		texture_side = "Left"
	else:
		sprite.flip_h = false

	var new_path = "res://" + current_hero_name + "_" + texture_side + ".png"
	if sprite.texture == null or sprite.texture.resource_path != new_path:
		update_hero_texture(new_path)

	# --- ЛОГИКА АНИМАЦИЙ (ИСПРАВЛЕННАЯ) ---
	if is_attacking:
		# Проигрываем атаку. Если она уже идет, не перезапускаем каждый кадр через play()
		var attack_anim_name = "Attack_" + last_side
		if anim.has_animation(attack_anim_name):
			if anim.current_animation != attack_anim_name:
				anim.play(attack_anim_name)
	
	elif direction != Vector2.ZERO:
		# Проигрываем ходьбу, только если не атакуем
		var anim_to_play = "Walk_" + current_side
		if not anim.has_animation(anim_to_play): 
			anim_to_play = "Walk_" + texture_side
		if anim.current_animation != anim_to_play:
			anim.play(anim_to_play)
			
	else:
		# Если не идем и НЕ атакуем — тогда стоим
		if anim.has_animation("Стоит"):
			if anim.current_animation != "Стоит":
				anim.play("Стоит")
		else:
			anim.stop()
			sprite.frame = 0

# ... (весь верхний код остается прежним) ...

func auto_attack():
	if not attack_collision or not attack_area_node: return

	if current_hero_name == "goblin" or current_hero_name == "knight":
		perform_melee_attack()
	elif current_hero_name == "wizard":
		perform_magic_attack()
	elif current_hero_name == "girl": # Наша Фея
		perform_fairy_attack()

func perform_fairy_attack():
	is_attacking = true
	var bf = butterfly_scene.instantiate()
	
	# Передаем бабочке ссылку на себя, чтобы она нас игнорировала
	if bf.has_method("set_owner_node"):
		bf.set_owner_node(self)
	
	bf.global_position = global_position + Vector2(0, -20)
	bf.rotation = randf_range(0, TAU)
	get_tree().current_scene.add_child(bf)
	
	var anim_name = "Attack_" + last_side
	if anim.has_animation(anim_name):
		anim.play(anim_name)
		
	await get_tree().create_timer(0.4).timeout
	is_attacking = false


func perform_magic_attack():
	is_attacking = true
	
	# 1. Определяем направление полета на основе last_side
	var shoot_direction = Vector2.ZERO
	match last_side:
		"Up": shoot_direction = Vector2.UP
		"Down": shoot_direction = Vector2.DOWN
		"Left": shoot_direction = Vector2.LEFT
		"Right": shoot_direction = Vector2.RIGHT

	# 2. Создаем пулю
	var bullet = projectile_scene.instantiate()
	
	# 3. Ставим пулю в позицию игрока
	bullet.global_position = global_position
	bullet.direction = shoot_direction
	bullet.damage = current_damage # Используем урон мага из настроек
	
	# 4. Добавляем пулю на сцену (в корень уровня)
	get_tree().current_scene.add_child(bullet)

	# 5. Проигрываем анимацию атаки
	var attack_anim_name = "Attack_" + last_side
	if anim.has_animation(attack_anim_name):
		anim.play(attack_anim_name)
	
	# Небольшая пауза между выстрелами
	await get_tree().create_timer(0.4).timeout
	is_attacking = false

func perform_melee_attack():
	is_attacking = true
	attack_collision.disabled = false
	
	if attack_effect:
		attack_effect.visible = true
		attack_effect.frame = 0
		attack_effect.play("HitEffect")

	var hit_enemies = []
	var attack_duration = 0.3
	var timer = 0.0
	
	while timer < attack_duration:
		var targets = attack_area_node.get_overlapping_bodies()
		for body in targets:
			if body.is_in_group("enemies") and not body in hit_enemies and body.has_method("take_damage"):
				body.take_damage(current_damage, global_position)
				hit_enemies.append(body)
		
		await get_tree().physics_frame
		timer += get_physics_process_delta_time()

	attack_collision.disabled = true
	if attack_effect:
		attack_effect.visible = false
	is_attacking = false

func _rotate_attack_area():
	if not attack_area_node: return
	
	# ВОЗВРАЩАЕМ ТВОИ ОРИГИНАЛЬНЫЕ КООРДИНАТЫ БЕЗ ИЗМЕНЕНИЙ
	match last_side:
		"Up":
			attack_area_node.position = Vector2(-5, -55)
			attack_area_node.rotation_degrees = 90
			if attack_effect:
				attack_effect.position = Vector2(0, -25)
				attack_effect.rotation_degrees = -90
		"Down":
			attack_area_node.position = Vector2(-7, -1)
			attack_area_node.rotation_degrees = 90
			if attack_effect:
				attack_effect.position = Vector2(0, 18)
				attack_effect.rotation_degrees = 90
		"Left":
			attack_area_node.position = Vector2(-45, 0)
			attack_area_node.rotation_degrees = 0
			if attack_effect:
				attack_effect.position = Vector2(-18, -5)
				attack_effect.rotation_degrees = 180
		"Right":
			attack_area_node.position = Vector2(1, -1)
			attack_area_node.rotation_degrees = 0
			if attack_effect:
				attack_effect.position = Vector2(18, -5)
				attack_effect.rotation_degrees = 0

func take_damage(amount):
	if is_dead or not can_take_damage: return
	health -= amount
	can_take_damage = false 
	
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color.RED, 0.1)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)
	
	if health <= 0:
		die()
	else:
		await get_tree().create_timer(0.5).timeout
		can_take_damage = true

func die():
	if is_dead: return
	is_dead = true
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()
