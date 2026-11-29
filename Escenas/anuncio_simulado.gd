extends CanvasLayer

signal anuncio_completado

@onready var texto_video: Label = $TextoVideo
@onready var contador_label: Label = $ContadorLabel
@onready var boton_cerrar: Button = $BotonCerrar
@onready var timer: Timer = $TimerCuentaRegresiva

var segundos_restantes: int = 5

func _ready() -> void:
	boton_cerrar.hide()
	actualizar_texto_contador()
	timer.timeout.connect(_on_timer_timeout)

func _on_timer_timeout() -> void:
	segundos_restantes -= 1
	actualizar_texto_contador()
	
	if segundos_restantes <= 0:
		timer.stop()
		texto_video.text = "¡ANUNCIO COMPLETADO!"
		contador_label.text = "¡Recompensa desbloqueada!"
		boton_cerrar.show()

func actualizar_texto_contador() -> void:
	if segundos_restantes > 0:
		contador_label.text = "Recompensa en: " + str(segundos_restantes) + "s"

func _on_boton_cerrar_pressed() -> void:
	anuncio_completado.emit()
	queue_free()
