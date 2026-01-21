extends CanvasLayer

# ВНИМАНИЕ: Проверь, чтобы имена узлов в коде СОВПАДАЛИ с именами в дереве сцены (слева)
# Если у тебя PanelContainer называется полностью, то и тут пиши полностью.
@onready var hero_grid = $Background/PanelContai/VBoxConta/HeroGrid
@onready var map_grid = $Background/PanelContai/VBoxConta/MapGrid
@onready var label = $Background/PanelContai/VBoxConta/Label

func _ready():
	# Сбрасываем меню в начальное состояние
	hero_grid.show()
	map_grid.hide()
	label.text = "CHOOSE YOUR HERO"

# --- ЛОГИКА ВЫБОРА ГЕРОЯ ---

# Этот сигнал подключи к ПЕРВОЙ кнопке (Гоблин)
func _on_goblin_button_pressed():
	Global.выбранный_персонаж_путь = "res://goblin_Down.png"
	_show_map_selection()

# Этот сигнал подключи ко ВТОРОЙ кнопке (Волк)
func _on_wolf_button_pressed():
	# Проверь, чтобы этот путь вел именно к спрайту волка
	Global.выбранный_персонаж_путь = "res://wolf_Down.png"
	_show_map_selection()

# Функция переключения интерфейса
func _show_map_selection():
	hero_grid.hide() # Прячем героев
	map_grid.show()  # Показываем карты
	label.text = "SELECT LOCATION"

# --- ЛОГИКА ВЫБОРА КАРТЫ ---

# Этот сигнал подключи к кнопке внутри MapGrid (Карта 1)
func _on_map_1_pressed():
	# Переходим на твою основную сцену с травой
	get_tree().change_scene_to_file("res://main.tscn")

# Этот сигнал подключи к другой кнопке внутри MapGrid (Карта 2)
func _on_map_2_pressed():
	# Если сцены 'map_water.tscn' еще нет, игра выдаст ошибку
	get_tree().change_scene_to_file("res://map_water.tscn")

# Твоя пустая функция, можешь её удалить, если не используешь
func _on_button_pressed() -> void:
	pass
