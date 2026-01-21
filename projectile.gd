extends Area2D

var speed = 600.0
var damage = 5
var direction = Vector2.ZERO

@onready var sprite = $Sprite2D
@onready var particles = $HitParticles # Название должно совпадать с узлом в сцене

func _ready():
	body_entered.connect(_on_body_entered)
	# Авто-удаление если никуда не попали за 2 сек
	get_tree().create_timer(2.0).timeout.connect(func(): queue_free())

func _physics_process(delta):
	if speed > 0: # Двигаемся, только пока скорость есть
		position += direction * speed * delta

func _on_body_entered(body):
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.take_damage(damage, global_position)
		explode()
	elif body is StaticBody2D:
		explode()

func explode():
	# 1. Останавливаем движение и скрываем пулю
	speed = 0
	if sprite:
		sprite.visible = false
	
	# 2. Отключаем столкновения, чтобы не взорваться дважды
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	
	# 3. Настраиваем частицы программно (для гарантии)
	if particles:
		particles.emitting = true
		particles.one_shot = true
		particles.explosiveness = 1.0
		
		# Делаем их ГИГАНТСКИМИ для теста (потом уменьшишь)
		particles.scale_amount_min = 10.0
		particles.scale_amount_max = 15.0
		
		# Ждем, пока они догорят, прежде чем удалить объект
		await get_tree().create_timer(particles.lifetime).timeout
	
	# 4. Только теперь удаляем всю пулю целиком
	queue_free()
