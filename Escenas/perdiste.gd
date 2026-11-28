extends Control
@onready var label_monedas_final: Label = $monedas
@onready var label_tomates_final: Label = $tomates
@onready var texto_derrota: Label = $Mensaje_derrota/texto_derrota
@onready var escena_anuncio = preload("res://Escenas/anuncio_simulado.tscn")

func _ready() -> void:
	label_monedas_final.text = str(GameManager.monedas)
	label_tomates_final.text = str(GameManager.frutos_cosechados_en_nivel)
	texto_derrota.text = GameManager.mensaje_derrota


func _on_volver_a_intentar_pressed() -> void:
	$volver_a_intentar.disabled = true
	var ad = escena_anuncio.instantiate()
	add_child(ad)
	await ad.anuncio_completado
	#ocultar cartel de perdiste:
	for hijo in get_children():
		if hijo.name != "Fondo":
			if "visible" in hijo:
				hijo.visible = false
	#Recompensa:
	GameManager.pociones_actuales(1)
	# popup:
	var popup = GameManager.mostrar_desbloqueo(
		"¡RECOMPENSA OBTENIDA!", 
		"¡Ganaste 1 pocion curativa!"
	)
	await popup.cerrado

	GameManager.resetear_para_nuevo_nivel()
	
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Escenas/nivel_" + str(GameManager.nivel_actual) + ".tscn")


func _on_ir_a_mapa_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenas/mapa.tscn")
