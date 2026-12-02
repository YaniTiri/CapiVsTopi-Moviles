extends TextureButton

@export var id_item: String = "azucar" # Cambiar en el Inspector: "mora", "azucar", "agua", "frasco", "tomate", "aceite"
@export var icono_arrastre: Texture2D # Opcional: si querés que al arrastrar se vea solo la fruta sin el marco

func _get_drag_data(_at_position: Vector2) -> Variant:
	# El frasco vacío siempre se puede arrastrar para envasar:
	if id_item != "frasco":
		var stock_disponible := 0
		var zona_olla = get_tree().current_scene.find_child("ZonaOlla", true, false)
		
		if zona_olla != null:
			if id_item in ["agua", "azucar", "aceite"]:
				stock_disponible = zona_olla._obtener_stock_insumo(id_item)
			else:
				stock_disponible = zona_olla._obtener_stock_real(id_item)
		
		# Si no hay stock, no se arrastra el ingrediente:
		if stock_disponible <= 0:
			GameManager.mostrar_desbloqueo("¡INGREDIENTE AGOTADO!", "No tienes suficiente stock de " + id_item.capitalize() + " para cocinar.")
			return null
			
	var textura_a_usar = icono_arrastre if icono_arrastre != null else texture_normal
	
	# 1. Creamos la imagen temporal que sigue el dedo/mouse
	var preview = TextureRect.new()
	preview.texture = textura_a_usar
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.custom_minimum_size = Vector2(90, 90)
	
	# Centramos el ícono en el dedo/cursor
	var contenedor_preview = Control.new()
	contenedor_preview.add_child(preview)
	preview.position = -preview.custom_minimum_size / 2
	set_drag_preview(contenedor_preview)
	
	# 2. Devolvemos los datos del objeto que estamos arrastrando
	return {
		"tipo": "frasco" if id_item == "frasco" else "ingrediente",
		"id": id_item,
		"textura": textura_a_usar
	}
