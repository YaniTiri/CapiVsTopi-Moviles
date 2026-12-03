extends Control

#const ESCENA_RECETAS := preload("res://Escenas/recetas.tscn")
#var instancia_recetas: Node = null
@onready var panel_recetas: Control = $Recetas # O find_child("Recetas", true, false)

func _ready() -> void:
	# Libro oculto al entrar a la cocina:
	if panel_recetas:
		panel_recetas.hide()
		
		# Conectamos botón cerrar del nodo Recetas:
		var btn_cerrar = panel_recetas.find_child("TextureButton", true, false)
		if btn_cerrar is BaseButton and not btn_cerrar.pressed.is_connected(_on_cerrar_recetas_pressed):
			btn_cerrar.pressed.connect(_on_cerrar_recetas_pressed)

func _on_texture_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://menu/munu.tscn")

func _on_libro_pressed() -> void:
	if panel_recetas:
		panel_recetas.show()

# Botón de cerrar adentro del libro:
func _on_cerrar_recetas_pressed() -> void:
	if panel_recetas:
		panel_recetas.hide()
