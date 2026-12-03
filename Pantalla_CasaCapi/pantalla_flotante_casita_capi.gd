extends CanvasLayer

@onready var escena_anuncio = preload("res://Escenas/anuncio_simulado.tscn")
@onready var boton_anuncio: Button = find_child("BotonAnuncioTickets", true, false) as Button

const TEXTURA_PRECIO = preload("res://Escenas/assets/Pantalla_Flotante/Boton_precios.png")

# Tamaño de los carteles de precio
const TAMANO_CARTEL = Vector2(260, 85)

# Ajuste del botón de Navidad
const TAMANO_BOTON_NAVIDAD = Vector2(240, 80)
const POSICION_BOTON_NAVIDAD = Vector2(450, 480)

# Ponelo en true para ver el árbol y las guirnaldas aunque no esté comprado aún
const MOSTRAR_NAVIDAD_SIEMPRE = false

# Nombres posibles de nodos de guirnaldas/luces en la escena
const NOMBRES_GUIRNALDAS = [
	"Guirnaldas",
	"Guirnalda",
	"GuirnaldasTecho",
	"GuirnaldaTecho",
	"LucesTecho",
	"LucesNavidad",
	"Luces",
]

@onready var label_monedas: Label = find_child("Label", true, false) as Label

@onready var boton_repisa: Button = find_child("Boton_repisa", true, false) as Button
@onready var boton_sillon: Button = find_child("Boton_sillon", true, false) as Button
@onready var boton_libros: Button = find_child("Boton_libros", true, false) as Button
@onready var boton_maceta: Button = find_child("Boton_Maceta", true, false) as Button
@onready var boton_chimenea: Button = find_child("Boton_adornochimenea", true, false) as Button
@onready var boton_navidad: Button = find_child("Boton_navidad", true, false) as Button

@onready var visual_navidad: CanvasItem = find_child("Navidad", true, false) as CanvasItem
@onready var visual_repisa: CanvasItem = find_child("Repisa", true, false) as CanvasItem
@onready var visual_sillon: CanvasItem = find_child("Sillon", true, false) as CanvasItem
@onready var visual_libros: CanvasItem = find_child("Libros", true, false) as CanvasItem
@onready var visual_maceta: CanvasItem = find_child("Maceta", true, false) as CanvasItem 
@onready var visual_chimenea: CanvasItem = find_child("AdornoChimenea", true, false) as CanvasItem 
@onready var boton_cerrar: Button = find_child("Cerrar", true, false) as Button

var _guirnaldas_nodos: Array[CanvasItem] = []
var _tween_arbol: Tween
var _tween_guirnaldas: Tween


func _obtener_monedas() -> int:
	return InventoryManager.tickets_decoracion


func _asignar_monedas(valor: int) -> void:
	InventoryManager.tickets_decoracion = valor
	InventoryManager.tickets_actualizados.emit(valor)


func _ready() -> void:
	_buscar_guirnaldas()
	conectar_botones()
	aplicar_estilo_a_botones()
	actualizar_interfaz()

	await get_tree().process_frame
	for btn in obtener_botones():
		if is_instance_valid(btn):
			btn.size = TAMANO_CARTEL
	_aplicar_ajuste_boton_navidad()


func _buscar_guirnaldas() -> void:
	_guirnaldas_nodos.clear()
	for nombre in NOMBRES_GUIRNALDAS:
		var nodo := find_child(nombre, true, false) as CanvasItem
		if nodo != null and not _guirnaldas_nodos.has(nodo):
			_guirnaldas_nodos.append(nodo)


func _actualizar_animacion_luces(activa: bool) -> void:
	if _tween_arbol != null and _tween_arbol.is_valid():
		_tween_arbol.kill()
	if _tween_guirnaldas != null and _tween_guirnaldas.is_valid():
		_tween_guirnaldas.kill()

	if visual_navidad != null and is_instance_valid(visual_navidad):
		if activa:
			visual_navidad.modulate = Color(1.0, 1.0, 1.0, 1.0)
			_tween_arbol = create_tween().set_loops()
			_tween_arbol.tween_property(visual_navidad, "modulate", Color(1.22, 1.18, 1.02, 1.0), 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_tween_arbol.tween_property(visual_navidad, "modulate", Color(0.95, 0.96, 1.05, 1.0), 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		else:
			visual_navidad.modulate = Color.WHITE

	for g in _guirnaldas_nodos:
		if is_instance_valid(g):
			g.visible = activa

	if activa and not _guirnaldas_nodos.is_empty():
		_tween_guirnaldas = create_tween().set_loops()
		for i in range(_guirnaldas_nodos.size()):
			var g := _guirnaldas_nodos[i]
			if not is_instance_valid(g):
				continue
			g.modulate = Color.WHITE
			_tween_guirnaldas.parallel().tween_property(g, "modulate", Color(1.28, 1.15, 0.95, 1.0), 0.65).set_delay(i * 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_tween_guirnaldas.parallel().tween_property(g, "modulate", Color(0.92, 0.95, 1.12, 1.0), 0.65).set_delay(0.65 + i * 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func obtener_botones() -> Array:
	return [
		boton_repisa,
		boton_sillon,
		boton_libros,
		boton_maceta,
		boton_chimenea,
		boton_navidad,
	]


func conectar_botones() -> void:
	var conexiones = [
		[boton_sillon, _on_botonsillon_pressed],
		[boton_repisa, _on_botonrepisa_pressed],
		[boton_libros, _on_botonlibros_pressed],
		[boton_maceta, _on_botonmaceta_pressed],
		[boton_chimenea, _on_botonadornochimenea_pressed],
		[boton_navidad, _on_botonnavidad_pressed],
	]
	for par in conexiones:
		var btn: Button = par[0]
		var accion: Callable = par[1]
		if btn == null:
			push_warning("Falta un botón, revisá los nombres de los nodos")
			continue
		if not btn.pressed.is_connected(accion):
			btn.pressed.connect(accion)

	if boton_cerrar != null and not boton_cerrar.pressed.is_connected(_on_cerrar_pressed):
		boton_cerrar.pressed.connect(_on_cerrar_pressed)


func crear_estilo(tinte: Color = Color.WHITE) -> StyleBoxTexture:
	var estilo = StyleBoxTexture.new()
	estilo.texture = TEXTURA_PRECIO
	# Márgenes bajos para no estirar ni duplicar visualmente el recuadro del PNG
	estilo.texture_margin_left = 8
	estilo.texture_margin_right = 8
	estilo.texture_margin_top = 8
	estilo.texture_margin_bottom = 8
	estilo.modulate_color = tinte
	return estilo


func aplicar_estilo_a_botones() -> void:
	for btn in obtener_botones():
		if btn == null:
			continue

		btn.custom_minimum_size = Vector2.ZERO
		btn.scale = Vector2.ONE
		btn.rotation = 0.0
		btn.size = TAMANO_CARTEL

		btn.z_index = 10
		btn.move_to_front()

		btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.clip_text = true

		btn.add_theme_font_size_override("font_size", 32)
		btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_color_override("font_hover_color", Color.WHITE)
		btn.add_theme_color_override("font_pressed_color", Color.WHITE)
		btn.add_theme_color_override("font_disabled_color", Color.WHITE)
		btn.add_theme_color_override("font_outline_color", Color.BLACK)
		btn.add_theme_constant_override("outline_size", 5)

		btn.add_theme_stylebox_override("normal", crear_estilo())
		btn.add_theme_stylebox_override("hover", crear_estilo(Color(1.15, 1.15, 1.15)))
		btn.add_theme_stylebox_override("pressed", crear_estilo(Color(0.85, 0.85, 0.85)))
		btn.add_theme_stylebox_override("disabled", crear_estilo())
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	_aplicar_ajuste_boton_navidad()


func _aplicar_ajuste_boton_navidad() -> void:
	if boton_navidad == null or not is_instance_valid(boton_navidad):
		return
	boton_navidad.icon = null
	if boton_navidad.text.strip_edges().is_empty():
		boton_navidad.text = "$100"
	boton_navidad.clip_text = false
	boton_navidad.alignment = HORIZONTAL_ALIGNMENT_CENTER
	boton_navidad.size = Vector2(300, 123)
	boton_navidad.position = POSICION_BOTON_NAVIDAD
	boton_navidad.add_theme_font_size_override("font_size", 32)

func actualizar_interfaz() -> void:
	var saldo := _obtener_monedas()
	if label_monedas:
		label_monedas.text = str(saldo)

	actualizar_estado_boton(boton_repisa, "repisa_casa", saldo)
	actualizar_estado_boton(boton_sillon, "sillon_casa", saldo)
	actualizar_estado_boton(boton_libros, "libros_casa", saldo)
	actualizar_estado_boton(boton_maceta, "macetas_casa", saldo)
	actualizar_estado_boton(boton_chimenea, "chimenea_casa", saldo)
	actualizar_estado_boton(boton_navidad, "navidad_casa", saldo)
	
	if visual_repisa:
		visual_repisa.visible = InventoryManager.esta_decoracion_desbloqueada("repisa_casa")
	
	if visual_sillon:
		visual_sillon.visible = InventoryManager.esta_decoracion_desbloqueada("sillon_casa")
	
	if visual_libros:
		visual_libros.visible = InventoryManager.esta_decoracion_desbloqueada("libros_casa")
	
	if visual_maceta:
		visual_maceta.visible = InventoryManager.esta_decoracion_desbloqueada("macetas_casa")
	
	if visual_chimenea:
		visual_chimenea.visible = InventoryManager.esta_decoracion_desbloqueada("chimenea_casa")

	var comprado_navidad: bool = InventoryManager.esta_decoracion_desbloqueada("navidad_casa")
	var mostrar_navidad: bool = MOSTRAR_NAVIDAD_SIEMPRE or comprado_navidad
	if visual_navidad != null:
		visual_navidad.visible = mostrar_navidad

	_actualizar_animacion_luces(mostrar_navidad)
	_aplicar_ajuste_boton_navidad()


func actualizar_estado_boton(boton: Button, clave_mejora: String, saldo: int, bloqueado_extra: bool = false) -> void:
	if not boton:
		return

	var precio_texto = boton.text.replace("$", "").replace("monedas", "").replace("moneda", "").strip_edges()
	var precio = precio_texto.to_int()

	var comprado = InventoryManager.esta_decoracion_desbloqueada(clave_mejora)
	var sin_monedas = saldo < precio

	boton.disabled = comprado or sin_monedas or bloqueado_extra

	if comprado:
		boton.self_modulate = Color(0.7, 0.7, 0.7, 1.0)
	elif bloqueado_extra or sin_monedas:
		boton.self_modulate = Color(0.8, 0.8, 0.8, 1.0)
	else:
		boton.self_modulate = Color.WHITE


func _on_botonsillon_pressed() -> void:
	comprar_item(boton_sillon, "sillon_casa")

func _on_botonrepisa_pressed() -> void:
	comprar_item(boton_repisa, "repisa_casa")

func _on_botonlibros_pressed() -> void:
	comprar_item(boton_libros, "libros_casa")

func _on_botonmaceta_pressed() -> void:
	comprar_item(boton_maceta, "macetas_casa")

func _on_botonadornochimenea_pressed() -> void:
	comprar_item(boton_chimenea, "chimenea_casa")

func _on_botonnavidad_pressed() -> void:
	comprar_item(boton_navidad, "navidad_casa")


func comprar_item(boton: Button, clave_mejora: String) -> void:
	if boton == null:
		return

	var precio = boton.text.replace("$", "").replace("monedas", "").replace("moneda", "").strip_edges().to_int()
	if InventoryManager.usar_tickets(precio):
		InventoryManager.desbloquear_decoracion(clave_mejora)
		actualizar_interfaz()


func _on_cerrar_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://menu/munu.tscn")




func _on_boton_anuncio_tickets_pressed() -> void:
	if boton_anuncio != null:
		boton_anuncio.disabled = true
	
	#anuncio simulado:
	var ad = escena_anuncio.instantiate()
	add_child(ad)
	await ad.anuncio_completado
	
	# suma 100 tickets:
	InventoryManager.agregar_tickets(100)
	
	# PopUp:
	var popup = GameManager.mostrar_desbloqueo(
		"¡RECOMPENSA OBTENIDA!", 
		"¡Ganaste 100 tickets de decoración!"
	)
	await popup.cerrado
	
	actualizar_interfaz()
	
	if boton_anuncio != null:
		boton_anuncio.disabled = false
