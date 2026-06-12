class_name Player extends CharacterBody2D

signal attack_finished
signal jugador_murio # SEÑAL NUEVA: Avisa al universo que el jugador ha muerto

@onready var sprite_animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_componentes: HealthComponentes = $Componentes/HealthComponentes

var move_speed := 64
var attack_damage := 50
var is_attacks := false

func _ready() -> void:
	health_componentes.death.connect(on_death)
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				attack()

@warning_ignore("unused_parameter")
func _physics_process(delta: float) -> void:
	if !is_attacks:
		var move_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		
		if move_direction:
			velocity = move_direction * move_speed
			sprite_animation.play("run")
			if move_direction.x != 0:
				sprite_animation.flip_h = move_direction.x < 0
				$AreaAttack.scale.x = -1 if move_direction.x < 0 else 1
		else:
			velocity = velocity.move_toward(Vector2.ZERO, move_speed)
			sprite_animation.play("idle")
			
		move_and_slide()

func attack():
	sprite_animation.play("attack")
	is_attacks = true
	
func on_death():
	print("Game over")
	set_physics_process(false) 
	sprite_animation.play("rip")
	await sprite_animation.animation_finished
	
	# Emitimos la señal para activar de forma segura el Game Over en el script principal
	jugador_murio.emit()
	
# Finaliza la animacion del ataque
func _on_animated_sprite_2d_animation_finished() -> void:
	if sprite_animation.animation == "attack":
		is_attacks = false
		attack_finished.emit()

# El enemigo esta en la zona de ataque
func _on_area_attack_body_entered(body: Node2D) -> void:
	if body is Corrupted:
		body.is_attack_player_range = true
	
# El enemigo no esta en la zona de ataque
func _on_area_attack_body_exited(body: Node2D) -> void:
	if body is Corrupted:
		body.is_attack_player_range = false
