extends Node2D

var precios_frascos: Dictionary = {
	"mermelada_tomates": 20,
	"conserva_tomates": 50,
	"conserva_berenjenas": 100,
	"conserva_ajies": 150,
	"mermelada_uvas": 200,
	"conserva_maiz": 300,
	"mermelada_frutillas": 400,
	"mermelada_moras": 500,
	"mermelada_calabazas": 600,
	"mermelada_arandanos": 700,
	"mermelada_cerezas": 800,
	"mermelada_fruta_dragon": 1000
}

func _ready() -> void:
	var lista_claves = precios_frascos.keys()
	
	# Botones del 1 al 12:
	for i in range(lista_claves.size()):
		var nombre_boton = "Elaborado_" + str(i + 1)
		var boton: TextureButton = get_node_or_null(nombre_boton)
		
		if boton != null:
			var id_frasco = lista_claves[i]
			boton.pressed.connect(vender_todo_el_stock.bind(id_frasco))
			boton.pressed.connect(animar_boton.bind(boton))
	
	actualizar_pantalla()

func animar_boton(boton) -> void:
	create_tween().tween_property(boton, "modulate", Color(1, 1, 1), 0.2).from(Color(1.5, 1.5, 1.5))

func actualizar_pantalla() -> void:
	# UI tickets:
	var label_tickets: Label = get_node_or_null("Sprite2D/Label")
	if label_tickets != null and "tickets_decoracion" in InventoryManager:
		label_tickets.text = str(InventoryManager.tickets_decoracion)
	
	# Cantidades de cada frasco:
	var lista_claves = precios_frascos.keys()
	for i in range(lista_claves.size()):
		var boton: TextureButton = get_node_or_null("Elaborado_" + str(i + 1))
		if boton != null:
			var id_frasco = lista_claves[i]
			var cantidad: int = InventoryManager.obtener_cantidad_producto(id_frasco)
			
			var label_frasco: Label = boton.get_node_or_null("Label")
			if label_frasco != null:
				label_frasco.text = str(cantidad)
			boton.disabled = (cantidad <= 0)

func vender_todo_el_stock(id_frasco: String) -> void:
	var cantidad: int = InventoryManager.obtener_cantidad_producto(id_frasco)
	var precio: int = precios_frascos.get(id_frasco, 20)
	
	# Vendemos todo el stock y recibimos los tickets:
	for i in range(cantidad):
		InventoryManager.vender_producto(id_frasco, precio)
	
	actualizar_pantalla()

func _on_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://menu/munu.tscn")

func _on_texture_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://menu/munu.tscn")
