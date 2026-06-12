extends Node2D

const Corrupted = preload("res://scenes/corrupted.tscn")
@onready var player: Player = $Player
@onready var timer_spawn_corrupted: Timer = $TimerSpawnCorrupted
@onready var contador_label = $InterfazJuego/ContadorEnemigos
@onready var interfaz_game_over = $InterfazGameOver
@onready var menu_game_over = $InterfazGameOver/MenuGameOver

# Interfaz de Bienvenida
@onready var interfaz_bienvenida = $InterfazBienvenida

var timer_spawn_maligno := 3
var enemigos_eliminados : int = 0
var juego_iniciado := false

func _ready() -> void:
	# Obligamos a este script a procesar la entrada de teclado aunque el juego esté pausado
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# El juego arranca pausado esperando a que presiones Enter
	get_tree().paused = true
	
	if interfaz_game_over:
		interfaz_game_over.hide()
		
	if interfaz_bienvenida:
		interfaz_bienvenida.show()
		
	if contador_label:
		contador_label.text = "Enemigos eliminados: " + str(enemigos_eliminados)
		
	if player:
		player.jugador_murio.connect(activar_game_over)
		
	timer_spawn_corrupted.timeout.connect(spawn_corrupted)
	timer_spawn_corrupted.wait_time = timer_spawn_maligno

# --- CONTROLADOR DE INICIO ---
func iniciar_partida():
	juego_iniciado = true
	get_tree().paused = false
	
	if interfaz_bienvenida:
		interfaz_bienvenida.hide()
		
	timer_spawn_corrupted.start()

func spawn_corrupted():
	var corrupted = Corrupted.instantiate()
	var random_angle : float = randf() * PI * 2
	var spawn_distance: float = randf_range(60, 150)
	var spawn_offset: Vector2 = Vector2(cos(random_angle), sin(random_angle)) * spawn_distance
	
	if is_instance_valid(player):
		corrupted.global_position = player.global_position + spawn_offset
	
	add_child(corrupted)

# --- SISTEMA DE LOGROS Y DERROTA ---
func enemigo_derrotado():
	enemigos_eliminados += 1
	if contador_label:
		contador_label.text = "Enemigos eliminados: " + str(enemigos_eliminados)

func activar_game_over():
	# 1. Aplicamos la pausa del motor de juego
	get_tree().paused = true
	
	# 2. Escondemos al caballero inmediatamente
	if is_instance_valid(player):
		player.hide()
	
	# 3. Apagamos el reloj generador
	if timer_spawn_corrupted:
		timer_spawn_corrupted.stop()
		
	# 4. ¡SOLUCIÓN DEFINITIVA!: Buscamos a cada villano en el mapa y le congelamos las físicas y animaciones por completo
	for nodo in get_children():
		if nodo is CharacterBody2D and nodo != player:
			nodo.set_physics_process(false) # Apaga por completo su movimiento físico
			nodo.set_process(false)         # Apaga sus scripts internos
			if nodo.has_node("AnimatedSprite2D"):
				nodo.get_node("AnimatedSprite2D").stop() # Congela su sprite en el cuadro actual
	
	# 5. Mostramos el menú de Game Over
	if interfaz_game_over:
		interfaz_game_over.show()

func _on_button_pressed() -> void:
	get_tree().paused = false
	if interfaz_game_over:
		interfaz_game_over.hide()
	get_tree().reload_current_scene()

func _on_boton_retry_pressed() -> void:
	_on_button_pressed()

# --- CONTROL DE TECLADO ---
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if not juego_iniciado:
			iniciar_partida()
		elif juego_iniciado and interfaz_game_over and interfaz_game_over.visible:
			_on_button_pressed()
