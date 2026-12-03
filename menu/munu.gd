extends Control
@onready var menu_setting: Control = $menu_setting
@onready var btn_setting: TextureButton = $Setting

func _ready() -> void:
	# Ocultamos el menú al arrancar si no está oculto
	menu_setting.visible = false
	
func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_setting_pressed() -> void:
	menu_setting.visible = true

func _on_mapa_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://Escenas/mapa.tscn")


func _on_elaboracion_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://Escenas/cocina.tscn")


func _on_elaboracion_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_tree().call_deferred("change_scene_to_file", "res://Escenas/cocina.tscn")


func _on_tienda_elaboracion_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_tree().call_deferred("change_scene_to_file", "res://Escenas/tienda_mermeladas.tscn")


func _on_tienda_herramientas_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		GameManager.origen_tienda="menu"
		get_tree().call_deferred("change_scene_to_file", "res://Escenas/tienda.tscn")



func _on_casa_capy_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_tree().call_deferred("change_scene_to_file", "res://Pantalla_CasaCapi/pantalla_flotante_casita_capi.tscn")
