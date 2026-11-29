extends Node2D
class_name CanastaCosecha

@onready var canasta_vacia: Sprite2D = $CanastaVacia
@onready var contenedor_canastas: Node2D = $ContenedorCanastas
@onready var cantidad_label: Label = $CantidadLabel

var canasta_nivel_actual: Sprite2D = null

func _ready() -> void:
	await get_tree().process_frame
	InventoryManager.fruto_actualizado.connect(_on_fruto_actualizado)
	
	
	for hijo in contenedor_canastas.get_children():
		if hijo is Sprite2D:
			hijo.hide()
	
	var nombre_nodo = "Canasta_" + str(GameManager.nivel_actual)
	canasta_nivel_actual = contenedor_canastas.get_node_or_null(nombre_nodo) as Sprite2D
	
	
	actualizar_vista(GameManager.frutos_cosechados_en_nivel)


func _on_fruto_actualizado(_id_fruto: String, _nueva_cantidad: int) -> void:
	actualizar_vista(GameManager.frutos_cosechados_en_nivel)
	


func actualizar_vista(total: int) -> void:
	if total <= 0:
		canasta_vacia.show()
		if canasta_nivel_actual != null:
			canasta_nivel_actual.hide()
		cantidad_label.text = "00"
	else:
		# canasta del fruto del nivel:
		canasta_vacia.hide()
		if canasta_nivel_actual != null:
			canasta_nivel_actual.show()
		cantidad_label.text = str(total)
