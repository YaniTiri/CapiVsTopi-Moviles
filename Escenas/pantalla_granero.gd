extends Node2D

# ids de frutos de InventoryManager a su Label:
@onready var labels_frutos: Dictionary = {
	"tomates": $ContenedorFrutos/Label_1,
	"berenjenas": $ContenedorFrutos/Label_2,
	"ajies": $ContenedorFrutos/Label_3,
	"uvas": $ContenedorFrutos/Label_4,
	"maices": $ContenedorFrutos/Label_5,
	"frutillas": $ContenedorFrutos/Label_6,
	"moras": $ContenedorFrutos/Label_7,
	"calabazas": $ContenedorFrutos/Label_8,
	"arandanos": $ContenedorFrutos/Label_9,
	"cerezas": $ContenedorFrutos/Label_10,
	"fruta_dragon": $ContenedorFrutos/Label_11
}

@onready var boton_cerrar: BaseButton = $Button
@onready var panel_granero: Control = $TextureRect

func _ready() -> void:
	
	boton_cerrar.pressed.connect(cerrar_granero)
	
	actualizar_cantidades()
	

func actualizar_cantidades() -> void:
	for id_fruto in labels_frutos:
		var label: Label = labels_frutos[id_fruto]
		if label != null:
			var cantidad: int = InventoryManager.obtener_cantidad_fruto(id_fruto)
			label.text = str(cantidad)



func cerrar_granero() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://Escenas/mapa.tscn")
