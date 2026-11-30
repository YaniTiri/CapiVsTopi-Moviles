extends Control

const ESCENA_RECETAS := preload("res://Escenas/recetas.tscn")
var instancia_recetas: Node = null

func _on_texture_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menu/munu.tscn")

func _on_libro_pressed() -> void:
	if instancia_recetas == null or not is_instance_valid(instancia_recetas):
		instancia_recetas = ESCENA_RECETAS.instantiate()
		add_child(instancia_recetas)

		# Conecta la X dentro de recetas.tscn para ocultar/cerrar sin salir de la cocina
		var btn_cerrar := instancia_recetas.find_child("TextureButton", true, false)
		if btn_cerrar is BaseButton and not (btn_cerrar as BaseButton).pressed.is_connected(_cerrar_recetas):
			(btn_cerrar as BaseButton).pressed.connect(_cerrar_recetas)

	if instancia_recetas is CanvasItem:
		(instancia_recetas as CanvasItem).visible = not (instancia_recetas as CanvasItem).visible

func _cerrar_recetas() -> void:
	if instancia_recetas != null and is_instance_valid(instancia_recetas):
		if instancia_recetas is CanvasItem:
			(instancia_recetas as CanvasItem).visible = false
