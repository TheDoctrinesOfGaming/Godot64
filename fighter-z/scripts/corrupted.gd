class_name Corrupted extends CharacterBody2D

var move_speed := 36
var attack_damage := 24
var is_attack := false
var is_attack_player_range := false
var ya_murio := false # NUEVA VARIABLE: Protege contra el bug de doble conteo

@onready var player: Player = $"../Player"
@onready var sprite_animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_componentes: HealthComponentes = $Componentes/HealthComponentes

func _ready() -> void:
	health_componentes.death.connect(on_death)
	if player:
		player.attack_finished.connect(verify_receive_damage)

@warning_ignore("unused_parameter")
func _physics_process(delta: float) -> void:
	# Verificamos que el enemigo no esté atacando y que el jugador siga vivo
	if !is_attack and is_instance_valid(player):
		sprite_animation.play("run")
		
		# Calculamos la dirección usando la posición global exacta
		var move_direction = (player.global_position - global_position).normalized()
		if move_direction:
			velocity = move_direction * move_speed
			if move_direction.x != 0:
				sprite_animation.flip_h = move_direction.x < 0
				$AreaAttack.scale.x = -1 if move_direction.x < 0 else 1
				
		move_and_slide()

func attack():
	sprite_animation.play("attack")
	is_attack = true
	
func verify_receive_damage():
	# Si el mago ya está en proceso de muerte, no debe recibir más daño
	if ya_murio:
		return
	if is_attack_player_range and is_instance_valid(player):
		health_componentes.receive_damage(player.attack_damage)
		
func on_death():
	# Failsafe: Si ya se llamó a esta función, salimos inmediatamente
	if ya_murio:
		return
		
	ya_murio = true # Bloquea la función para futuros golpes
	
	set_physics_process(false) 
	
	# Avisamos al script principal para subir el marcador
	if get_parent().has_method("enemigo_derrotado"):
		get_parent().enemigo_derrotado()
		
	sprite_animation.play("rip")
	await sprite_animation.animation_finished
	queue_free()
	
# Comienza a atacar al detectar al jugador
func _on_area_attack_body_entered(body: Node2D) -> void:
	if body is Player and not ya_murio:
		attack()

# Deja de atacar al no detectar al jugador
func _on_area_attack_body_exited(body: Node2D) -> void:
	if body is Player:
		is_attack = false

# Cuando termine la animación al atacar
func _on_animated_sprite_2d_animation_finished() -> void:
	if sprite_animation.animation == "attack" and not ya_murio:
		if is_instance_valid(player):
			player.health_componentes.receive_damage(attack_damage)
		if is_attack:
			attack()
