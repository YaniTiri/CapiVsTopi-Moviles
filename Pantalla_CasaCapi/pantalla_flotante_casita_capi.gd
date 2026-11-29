extends CanvasLayer

# Imagen del cartel (verificá la ruta: clic derecho en el archivo -> Copiar ruta)
const TEXTURA_PRECIO = preload("res://Escenas/assets/Pantalla_Flotante/Boton_precios.png")

# Tamaño único para todos los carteles de precio
const TAMANO_CARTEL = Vector2(300, 120)

# Dejalo en true si querés que la mesa y su botón sigan ocultos
const OCULTAR_MESA = true

@onready var label_monedas: Label = find_child("Label", true, false) as Label

# Buscamos los botones por nombre, así no importa en qué parte del árbol estén
# (los nombres tienen que ser EXACTAMENTE estos, con sus mayúsculas)
@onready var boton_repisa: Button = find_child("Boton_repisa", true, false) as Button
@onready var boton_sillon: Button = find_child("Boton_sillon", true, false) as Button
@onready var boton_libros: Button = find_child("Boton_libros", true, false) as Button
@onready var boton_maceta: Button = find_child("Boton_Maceta", true, false) as Button
@onready var boton_chimenea: Button = find_child("Boton_adornochimenea", true, false) as Button
@onready var boton_mesa: Button = find_child("Boton_mesa1", true, false) as Button
@onready var boton_navidad: Button = find_child("Boton_navidad", true, false) as Button

@onready var visual_mesa: CanvasItem = find_child("Mesa1", true, false) as CanvasItem
@onready var visual_navidad: CanvasItem = find_child("Navidad", true, false) as CanvasItem

# Referencia al botón de cerrar
@onready var boton_cerrar: Button = find_child("Cerrar", true, false) as Button


func _obtener_monedas() -> int:
	if "monedas" in GameManager:
		return int(GameManager.monedas)
	if "tickets" in GameManager:
		return int(GameManager.tickets)
	return 0


func _asignar_monedas(valor: int) -> void:
	if "monedas" in GameManager:
		GameManager.monedas = valor
	elif "tickets" in GameManager:
		GameManager.tickets = valor


func _ready() -> void:
	# Valor de prueba solo si querés probar sin depender del saldo previo
	# _asignar_monedas(300)

	conectar_botones()
	aplicar_estilo_a_botones()
	actualizar_interfaz()

	# Esperamos un frame y volvemos a fijar el tamaño para que nada lo pise
	await get_tree().process_frame
	for btn in obtener_botones():
		if is_instance_valid(btn):
			btn.size = TAMANO_CARTEL


func obtener_botones() -> Array:
	return [
		boton_repisa,
		boton_sillon,
		boton_libros,
		boton_maceta,
		boton_chimenea,
		boton_mesa,
		boton_navidad,
	]


func conectar_botones() -> void:
	var conexiones = [
		[boton_sillon, _on_botonsillon_pressed],
		[boton_repisa, _on_botonrepisa_pressed],
		[boton_libros, _on_botonlibros_pressed],
		[boton_maceta, _on_botonmaceta_pressed],
		[boton_chimenea, _on_botonadornochimenea_pressed],
		[boton_mesa, _on_botonmesa1_pressed],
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
	estilo.texture_margin_left = 20
	estilo.texture_margin_right = 20
	estilo.texture_margin_top = 20
	estilo.texture_margin_bottom = 20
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
		btn.clip_text = false

		btn.add_theme_font_size_override("font_size", 40)
		btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_color_override("font_hover_color", Color.WHITE)
		btn.add_theme_color_override("font_pressed_color", Color.WHITE)
		btn.add_theme_color_override("font_disabled_color", Color.WHITE)
		btn.add_theme_color_override("font_outline_color", Color.BLACK)
		btn.add_theme_constant_override("outline_size", 6)

		btn.add_theme_stylebox_override("normal", crear_estilo())
		btn.add_theme_stylebox_override("hover", crear_estilo(Color(1.2, 1.2, 1.2)))
		btn.add_theme_stylebox_override("pressed", crear_estilo(Color(0.8, 0.8, 0.8)))
		btn.add_theme_stylebox_override("disabled", crear_estilo())
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


func actualizar_interfaz() -> void:
	var saldo := _obtener_monedas()
	if label_monedas:
		label_monedas.text = str(saldo)

	actualizar_estado_boton(boton_repisa, "repisa_casa", saldo)
	actualizar_estado_boton(boton_sillon, "sillon_casa", saldo)
	actualizar_estado_boton(boton_libros, "libros_casa", saldo)
	actualizar_estado_boton(boton_maceta, "macetas_casa", saldo)
	actualizar_estado_boton(boton_chimenea, "chimenea_casa", saldo)

	var tiene_mesa: bool = bool(GameManager.mejoras_desbloqueadas.get("mesa_casa", false))
	var tiene_navidad: bool = bool(GameManager.mejoras_desbloqueadas.get("navidad_casa", false))

	# Elección excluyente entre mesa y navidad
	actualizar_estado_boton(boton_mesa, "mesa_casa", saldo, tiene_navidad)
	actualizar_estado_boton(boton_navidad, "navidad_casa", saldo, tiene_mesa)

	if OCULTAR_MESA:
		if boton_mesa != null:
			boton_mesa.visible = false
		if visual_mesa != null:
			visual_mesa.visible = false
	else:
		if boton_mesa != null:
			boton_mesa.visible = true
		if visual_mesa != null:
			visual_mesa.visible = tiene_mesa

	if visual_navidad != null:
		visual_navidad.visible = tiene_navidad


func actualizar_estado_boton(boton: Button, clave_mejora: String, saldo: int, bloqueado_extra: bool = false) -> void:
	if not boton:
		return

	var precio_texto = boton.text.replace("$", "").replace("monedas", "").replace("moneda", "").strip_edges()
	var precio = precio_texto.to_int()

	var comprado = GameManager.mejoras_desbloqueadas.get(clave_mejora, false)
	var sin_monedas = saldo < precio

	boton.disabled = comprado or sin_monedas or bloqueado_extra

	if comprado:
		boton.self_modulate = Color(1, 1, 1, 0.4)
	elif bloqueado_extra or sin_monedas:
		boton.self_modulate = Color(0.8, 0.8, 0.8, 0.7)
	else:
		boton.self_modulate = Color(1, 1, 1, 1)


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

func _on_botonmesa1_pressed() -> void:
	if bool(GameManager.mejoras_desbloqueadas.get("navidad_casa", false)):
		return
	comprar_item(boton_mesa, "mesa_casa")
	GameManager.mejoras_desbloqueadas["navidad_casa"] = false
	actualizar_interfaz()

func _on_botonnavidad_pressed() -> void:
	if bool(GameManager.mejoras_desbloqueadas.get("mesa_casa", false)):
		return
	comprar_item(boton_navidad, "navidad_casa")
	GameManager.mejoras_desbloqueadas["mesa_casa"] = false
	actualizar_interfaz()


func comprar_item(boton: Button, clave_mejora: String) -> void:
	if boton == null:
		return

	var precio = boton.text.replace("$", "").replace("monedas", "").replace("moneda", "").strip_edges().to_int()
	var saldo := _obtener_monedas()

	if saldo >= precio:
		_asignar_monedas(saldo - precio)
		GameManager.mejoras_desbloqueadas[clave_mejora] = true
		actualizar_interfaz()


func _on_cerrar_pressed() -> void:
	queue_free()
