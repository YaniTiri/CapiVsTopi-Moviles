extends Node2D

@onready var escena_anuncio = preload("res://Escenas/anuncio_simulado.tscn")

@onready var boton_canion: TextureButton = $BotonCanion
@onready var boton_super_semillas: TextureButton = $BotonSuperSemillas
@onready var boton_escudo: TextureButton = $BotonValla
@onready var boton_pocion: TextureButton = $BotonPocion
@onready var boton_escudo_piedra: TextureButton = $BotonPiedra
@onready var boton_bomba: TextureButton = $BotonBomba
@onready var boton_ametralladora: TextureButton = $BotonAmetralladora
@onready var boton_agua: TextureButton = $BotonAgua
@onready var boton_azucar: TextureButton = $BotonAzucar
@onready var boton_aceite: TextureButton = $BotonAceite
@onready var boton_siguiente_nivel: TextureButton = $siguiente_nivel
@onready var boton_anuncio: Button = find_child("BotonAnuncio", true, false) as Button

# ==========================================
# CANTIDADES DE CONSUMIBLES POR COMPRA
# ==========================================
@export var pack_vallas_piedra: int = 3
@export var pack_semillas_poderosas: int = 3
@export var pack_pociones: int = 1
@export var pack_bombas: int = 1

# ==========================================
# NIVEL REQUERIDO PARA DESBLOQUEAR MEJORAS:
# ==========================================
var nivel_requerido: Dictionary = {
	"canion_techo": 2,
	"semillas_poderosas": 1,
	"herramienta_escudo": 2,
	"pocion_curativa": 1,
	"escudo_piedra": 3,
	"bomba_anti_topos": 4,
	"ametralladora_canion": 5 
}

func _ready() -> void:
	
	#PARA TESTEAR TIENDA:
	#GameManager.monedas=3000
	#GameManager.actualizar_monedas.emit(GameManager.monedas)
	
	if boton_siguiente_nivel != null:
		# Solo se muestra si venimos de terminar una partida ganada:
		if GameManager.origen_tienda == "victoria" and GameManager.ruta_siguiente_nivel != "":
			boton_siguiente_nivel.show()
		else:
			boton_siguiente_nivel.hide()
	
	actualizar_botones()

func actualizar_botones() -> void:
	# 1. MEJORAS PERMANENTES (Solo se compran 1 vez)
	actualizar_estado_boton(boton_canion, "canion_techo")
	actualizar_estado_boton(boton_escudo, "herramienta_escudo")
	actualizar_estado_boton(boton_ametralladora, "ametralladora_canion")

	# 2. CONSUMIBLES (Se compran x paquetes)
	actualizar_estado_boton(boton_super_semillas, "semillas_poderosas")
	actualizar_estado_boton(boton_pocion, "pocion_curativa")
	actualizar_estado_boton(boton_escudo_piedra, "escudo_piedra")
	actualizar_estado_boton(boton_bomba, "bomba_anti_topos")

	# 2. INSUMOS DE COCINA (Libre, compras lo que quieras)
	actualizar_estado_ingrediente(boton_agua, "agua")
	actualizar_estado_ingrediente(boton_azucar, "azucar")
	actualizar_estado_ingrediente(boton_aceite, "aceite")


# Función auxiliar para mejoras: actualiza estado y el texto del Label de precio
func actualizar_estado_boton(boton: TextureButton, item_id: String) -> void:
	if boton == null:
		return
	
	var precio: int = GameManager.precios_mejoras.get(item_id, 0)
	var es_consumible: bool = item_id in ["escudo_piedra", "semillas_poderosas", "pocion_curativa", "bomba_anti_topos"]
	var ya_comprado: bool = GameManager.mejoras_desbloqueadas.get(item_id, false)
	# Si ya tiene la ametralladora, el cañón figura como comprado:
	if item_id == "canion_techo" and GameManager.mejoras_desbloqueadas.get("ametralladora_canion", false):
		ya_comprado = true
		
	# Verificación de nivel según el diccionario:
	var nivel_minimo: int = nivel_requerido.get(item_id, 1)
	var bloqueado_por_nivel: bool = GameManager.nivel_maximo_desbloqueado < nivel_minimo

	var label: Label = boton.get_node_or_null("Label")
	var candado: CanvasItem = boton.get_node_or_null("candado") as CanvasItem

	if bloqueado_por_nivel:
		boton.disabled = true
		boton.modulate = Color(0.3, 0.3, 0.3)
		if candado != null:
			candado.visible = true
		if label != null:
			label.text = "Nivel " + str(nivel_minimo)
	elif not es_consumible and ya_comprado:
		# Las mejoras permanentes:
		boton.disabled = true
		boton.modulate = Color(0.5, 0.5, 0.5)
		if candado != null:
			candado.visible = false
		if label != null:
			label.text = "Comprado"
	elif item_id == "ametralladora_canion" and not GameManager.mejoras_desbloqueadas.get("canion_techo", false):
		boton.disabled = true
		boton.modulate = Color(0.4, 0.4, 0.4)
		if candado != null:
			candado.visible = true 
		#if label != null:
		#	label.text = "Req. Cañón"
	else:
		# Los consumibles y mejoras pendientes muestran su precio:
		var alcanza_dinero: bool = GameManager.monedas >= precio
		boton.disabled = not alcanza_dinero
		boton.modulate = Color(1, 1, 1) if alcanza_dinero else Color(0.5, 0.5, 0.5)
		if candado != null:
			candado.visible = not alcanza_dinero
		if label != null:
			if es_consumible:
				var cantidad_tenemos = obtener_stock_actual(item_id)
				label.text = "$ " + str(precio) + " (x" + str(cantidad_tenemos) + ")"
			else:
				label.text = "$ " + str(precio)
	

# insumos de cocina: actualiza estado y texto del Label de precio
func actualizar_estado_ingrediente(boton: TextureButton, item_id: String) -> void:
	if boton == null:
		return
	
	var precio: int = GameManager.precios_mejoras.get(item_id, 0)
	var alcanza_dinero: bool = GameManager.monedas >= precio
	boton.disabled = not alcanza_dinero
	boton.modulate = Color(1, 1, 1) if alcanza_dinero else Color(0.5, 0.5, 0.5)
	
	# CANDADO:
	var candado: CanvasItem = boton.get_node_or_null("candado") as CanvasItem
	if candado == null:
		candado = boton.get_node_or_null("Candado") as CanvasItem
	if candado != null:
		candado.visible = boton.disabled
	
	var label: Label = boton.get_node_or_null("Label")
	if label != null:
		# cantidad actual en el inventario:
		var cantidad_actual: int = 0
		cantidad_actual = InventoryManager.obtener_ingredientes(item_id)
		# precio y cantidad actual:
		label.text = "$ " + str(precio) + " (x" + str(cantidad_actual) + ")"


func obtener_stock_actual(item_id: String) -> int:
	match item_id:
		"semillas_poderosas": return GameManager.semillas_poderosas
		"escudo_piedra": return GameManager.vallas_piedra
		"pocion_curativa": return GameManager.pociones_curativas
		"bomba_anti_topos": return GameManager.bombas_anti_topos
		_: return 0
		
func animar_feedback_boton(boton: Control) -> void:
	if boton == null:
		return
	
	# color actual
	var color_original = boton.modulate
	
	var tween = create_tween()
	tween.tween_property(boton, "modulate", Color(2.0, 2.0, 2.0), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# color normal:
	tween.tween_property(boton, "modulate", color_original, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# actualiza x si quedó 'Comprado':
	tween.tween_callback(actualizar_botones)
	
# actualiza el precio
#func actualizar_label_precio(boton: TextureButton, precio: int, ya_desbloqueado: bool = false) -> void:
#	var label: Label = boton.get_node_or_null("Label")
#	if label != null:
#		if ya_desbloqueado:
#			label.text = "Comprado"
#		else:
#			label.text = "$ " + str(precio)
			
################################################################
func _on_boton_canion_pressed() -> void:
	GameManager.tienda_comprar("canion_techo")
	animar_feedback_boton(boton_canion)



func _on_boton_super_semillas_pressed() -> void:
	var compra_exitosa = GameManager.tienda_comprar("semillas_poderosas")
	if compra_exitosa:
		GameManager.semillas_poderosas_actuales(pack_semillas_poderosas)
	animar_feedback_boton(boton_super_semillas)
	

func _on_boton_valla_pressed() -> void:
	
	GameManager.tienda_comprar("herramienta_escudo")
	animar_feedback_boton(boton_escudo)

func _on_boton_pocion_pressed() -> void:
	
	var compra_exitosa = GameManager.tienda_comprar("pocion_curativa")
	if compra_exitosa:
		GameManager.pociones_actuales(pack_pociones)
	animar_feedback_boton(boton_pocion)

func _on_boton_escudo_piedra_pressed() ->void:
	
	var compra_exitosa = GameManager.tienda_comprar("escudo_piedra")
	if compra_exitosa:
		GameManager.vallas_piedra_actuales(pack_vallas_piedra)
	animar_feedback_boton(boton_escudo_piedra)

func _on_boton_bomba_pressed() ->void:
	
	var compra_exitosa = GameManager.tienda_comprar("bomba_anti_topos")
	if compra_exitosa:
		GameManager.bombas_actuales(pack_bombas)
	animar_feedback_boton(boton_bomba)
	
func _on_boton_ametralladora_pressed() ->void:
	
	GameManager.tienda_comprar("ametralladora_canion")
	animar_feedback_boton(boton_ametralladora)

# ==============================================================================
# COMPRAS DE INSUMOS DE COCINA (COMPRA LIBRE / REPETIBLE)
# ==============================================================================

func comprar_insumo_cocina(id_insumo: String) -> void:
	var precio: int = GameManager.precios_mejoras.get(id_insumo, 0)
	if GameManager.monedas >= precio:
		GameManager.monedas -= precio
		GameManager.actualizar_monedas.emit(GameManager.monedas)
		if InventoryManager:
			InventoryManager.agregar_ingrediente(id_insumo, 1)
		actualizar_botones()
		print("Compraste: ", id_insumo)
	else:
		print("Monedas insuficientes para: ", id_insumo)


func _on_boton_agua_pressed() -> void:
	animar_feedback_boton(boton_agua)
	comprar_insumo_cocina("agua")


func _on_boton_azucar_pressed() -> void:
	animar_feedback_boton(boton_azucar)
	comprar_insumo_cocina("azucar")


func _on_boton_aceite_pressed() -> void:
	animar_feedback_boton(boton_aceite)
	comprar_insumo_cocina("aceite")


func _on_siguiente_nivel_pressed() -> void:
	if GameManager.ruta_siguiente_nivel != "" and ResourceLoader.exists(GameManager.ruta_siguiente_nivel):
		get_tree().call_deferred("change_scene_to_file", GameManager.ruta_siguiente_nivel)
	else:
		get_tree().call_deferred("change_scene_to_file", "res://menu/munu.tscn")


func _on_texture_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://menu/munu.tscn")


func _on_boton_anuncio_pressed() -> void:
	if boton_anuncio != null:
		boton_anuncio.disabled = true
	
	#anuncio simulado:
	var ad = escena_anuncio.instantiate()
	add_child(ad)
	await ad.anuncio_completado
	
	# suma 100 monedas:
	GameManager.sumar_monedas_huerta(100)
	GameManager.actualizar_monedas.emit(GameManager.monedas)
	
	# PopUp:
	var popup = GameManager.mostrar_desbloqueo(
		"¡RECOMPENSA OBTENIDA!", 
		"¡Ganaste 100 monedas!"
	)
	await popup.cerrado
	actualizar_botones()
	
	
	if boton_anuncio != null:
		boton_anuncio.disabled = false
