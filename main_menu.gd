extends Control

# Исправленное имя узла
@onready var settings_panel = $SettingPanel 

func _ready():
	# Теперь Godot найдет узел и сможет его скрыть
	if settings_panel:
		settings_panel.hide()
	
	# Проверяем наличие слайдера внутри SettingPanel
	if has_node("SettingPanel/HSlider"):
		var bus_index = AudioServer.get_bus_index("Master")
		$SettingPanel/HSlider.value = db_to_linear(AudioServer.get_bus_volume_db(bus_index))

func _on_start_button_pressed():
	get_tree().change_scene_to_file("res://character_selection.tscn")

func _on_exit_button_pressed():
	get_tree().quit()

# --- ЛОГИКА ОКНА НАСТРОЕК ---

func _on_settings_button_pressed():
	settings_panel.show()

# Объединил твою функцию "назад" с логикой закрытия
func _on_назад_pressed() -> void:
	settings_panel.hide()

func _on_check_button_toggled(button_pressed: bool):
	if button_pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_h_slider_value_changed(value: float):
	var bus_index = AudioServer.get_bus_index("Master")
	# linear_to_db превращает 0.0-1.0 в понятные для Godot децибелы
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))
