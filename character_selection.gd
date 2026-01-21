extends CanvasLayer

var selected_hero = ""
var selected_map = "" 

var is_charging = false
var charge_time = 0.0

# 1. Главный текст сверху
@onready var main_label = $HeroSelectionArea/Control/Label 

# 2. Текст и полоска внутри триггера
@onready var battle_label = $HeroSelectionArea/BattleTrigger/Label
@onready var progress_bar = $HeroSelectionArea/BattleTrigger/ProgressBar

# Цвета для героев
@onready var goblin_bg = $HeroSelectionArea/TriggerGoblin/ColorRect
@onready var wolf_bg = $HeroSelectionArea/TriggerWolf/ColorRect
@onready var girl_bg = $HeroSelectionArea/TriggerGirl/ColorRect
@onready var wizard_bg = $HeroSelectionArea/TriggerWizard/ColorRect # Исправил путь здесь

# Цвета для карт
@onready var map1_bg = $HeroSelectionArea/TriggerMap1/ColorRect
@onready var map2_bg = $HeroSelectionArea/TriggerMap2/ColorRect

var color_active = Color(1, 0.8, 0, 0.4) 
var color_idle = Color(0, 0, 0, 0.5)      

func _ready():
	main_label.text = "СДЕЛАЙТЕ ВЫБОР"
	
	# Инициализируем цвета всех героев и карт
	_animate_color(goblin_bg, color_idle)
	_animate_color(wolf_bg, color_idle)
	_animate_color(girl_bg, color_idle)
	_animate_color(wizard_bg, color_idle)
	
	_animate_color(map1_bg, color_idle)
	_animate_color(map2_bg, color_idle)
	
	battle_label.text = "НАЧАТЬ"
	battle_label.visible = true
	progress_bar.visible = false
	progress_bar.value = 0
	progress_bar.max_value = 2.0 

func _process(delta):
	if is_charging:
		charge_time += delta
		progress_bar.value = charge_time
		
		if charge_time >= 2.0:
			is_charging = false
			Global.выбранный_персонаж_путь = selected_hero
			get_tree().change_scene_to_file(selected_map)

# --- ВЫБОР ГЕРОЯ ---

func _on_trigger_goblin_body_entered(body: Node2D) -> void:
	if body.name == "Игрок":
		selected_hero = "res://goblin_Down.png"
		main_label.text = "ГОБЛИН ГОТОВ К БОЮ"
		_animate_color(goblin_bg, color_active)
		_animate_color(wolf_bg, color_idle)
		_animate_color(girl_bg, color_idle)
		_animate_color(wizard_bg, color_idle)

func _on_trigger_wolf_body_entered(body: Node2D) -> void:
	if body.name == "Игрок":
		selected_hero = "res://wolf_Down.png"
		main_label.text = "ВОЛК ГОТОВ К БОЮ"
		_animate_color(wolf_bg, color_active)
		_animate_color(goblin_bg, color_idle)
		_animate_color(girl_bg, color_idle)
		_animate_color(wizard_bg, color_idle)

func _on_trigger_girl_body_entered(body: Node2D) -> void:
	if body.name == "Игрок":
		selected_hero = "res://girl_Down.png"
		main_label.text = "ДЕВОЧКА ГОТОВА К БОЮ"
		_animate_color(girl_bg, color_active)
		_animate_color(goblin_bg, color_idle)
		_animate_color(wolf_bg, color_idle)
		_animate_color(wizard_bg, color_idle)

func _on_trigger_wizard_body_entered(body: Node2D) -> void:
	if body.name == "Игрок":
		selected_hero = "res://wizard_Down.png"
		main_label.text = "МАГ ГОТОВ К БОЮ"
		_animate_color(wizard_bg, color_active)
		_animate_color(goblin_bg, color_idle)
		_animate_color(wolf_bg, color_idle)
		_animate_color(girl_bg, color_idle)

# --- ВЫБОР КАРТЫ ---

func _on_trigger_map_1_body_entered(body: Node2D) -> void:
	if body.name == "Игрок":
		selected_map = "res://main.tscn"
		main_label.text = "ЛОКАЦИЯ: ОЗЕРО"
		_animate_color(map1_bg, color_active)
		_animate_color(map2_bg, color_idle)

func _on_trigger_map_2_body_entered(body: Node2D) -> void:
	if body.name == "Игрок":
		selected_map = "res://level_2.tscn"
		main_label.text = "ЛОКАЦИЯ: ЛЕС"
		_animate_color(map2_bg, color_active)
		_animate_color(map1_bg, color_idle)

# --- ТРИГГЕР БОЯ ---

func _on_battle_trigger_body_entered(body: Node2D) -> void:
	if body.name == "Игрок":
		if selected_hero != "" and selected_map != "":
			progress_bar.visible = true
			progress_bar.value = 0
			charge_time = 0.0
			is_charging = true
			create_tween().tween_property(battle_label, "modulate", Color.ORANGE, 0.2)
		else:
			main_label.text = "ВЫБЕРИТЕ И ГЕРОЯ И КАРТУ!"
			shake_node($HeroSelectionArea/BattleTrigger)

func _on_battle_trigger_body_exited(body: Node2D) -> void:
	if body.name == "Игрок":
		is_charging = false
		charge_time = 0.0
		progress_bar.visible = false
		create_tween().tween_property(battle_label, "modulate", Color.WHITE, 0.2)

# --- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ---

func _animate_color(target, new_color):
	if target:
		var tween = create_tween()
		tween.tween_property(target, "color", new_color, 0.3)

func shake_node(node):
	if node:
		var orig_pos = node.position
		var tween = create_tween()
		for i in range(4):
			tween.tween_property(node, "position", orig_pos + Vector2(randf_range(-5,5), 0), 0.05)
		tween.tween_property(node, "position", orig_pos, 0.05)
