extends Marker2D

#Señal para eliminar todos los topos al ganar el nivel:
signal  eliminar_topos_restantes
#CREAMOS LA FABRICA DE ENEMIGOS
var fabrica = FactoryEnemigos.new()
#NIVEL DE DIFICULTAD
@export var dificultad_actual = 1
@export var tiempo_min_topos: float = 4.0
@export var tiempo_max_topos: float = 5.5

func _ready() -> void:
	#CONECTAMOS EL TIMER
	$TimerOleada.timeout.connect(_on_timer_timeout)

func _on_timer_timeout() -> void:
	generar_topo()
	#GENERAR ALEATORIEDAD PARA EL TIMER
	var nuevo_tiempo = randf_range(tiempo_min_topos, tiempo_max_topos)
	#ASIGNAR EL NUEVO TIEMPO AL RELOJ:
	$TimerOleada.wait_time = nuevo_tiempo
	
func generar_topo() -> void:
	#LE INDICAMOS A LA FABRICA QUE CREE UN ENEMIGO
	var nuevo_enemigo = fabrica.crear_enemigo(1)
	
	#SI SE CREO UN ENEMIGO LO UBICAMOS EN LA ESCENA:
	if nuevo_enemigo != null:
		# Selección de topos según la dificultad configurada en el Inspector:
		match dificultad_actual:
			1:
				# topo comun
				nuevo_enemigo.tipo_color = "normal"
			2:
				# topos comunes y rápidos
				var colores_dif_2 = ["normal", "amarillo"]
				nuevo_enemigo.tipo_color = colores_dif_2.pick_random()
			3:
				# topos comunes, rápidos y verdes
				var colores_dif_3 = ["normal", "amarillo", "verde"]
				nuevo_enemigo.tipo_color = colores_dif_3.pick_random()
			4:
				# topos comunes, rápidos y verdes y bazooka:
				var colores_dif_4 = ["normal", "amarillo", "verde", "especial"]
				nuevo_enemigo.tipo_color = colores_dif_4.pick_random()
			_:
				nuevo_enemigo.tipo_color = "normal"

		nuevo_enemigo.global_position = global_position
		eliminar_topos_restantes.connect(nuevo_enemigo.eliminar_todos_los_topos)
		get_parent().add_child(nuevo_enemigo)
