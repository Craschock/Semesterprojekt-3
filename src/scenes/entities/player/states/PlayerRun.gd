extends State
class_name PlayerRun

var player: PlayerMovement
#Izzy here:made player_run a variable
@export var sfx_player_run: AudioStreamPlayer2D

func _ready() -> void:
	player = owner

func enter() -> void:
	# Play sprite animation
	if player.unlocked_digging:
		player.get_node("AnimatedSprite2D").play("run_claw")
	else:
		player.get_node("AnimatedSprite2D").play("run")
	
	# Izzy ich habe es gefixt (siehe zeile 67 bis 69)
	# sound
	if sfx_player_run:
		sfx_player_run.play()

func physics_update(delta: float) -> void:
	
	if not player.is_input_allowed:
		transitioned.emit(self, "idle")
		pass
	
	var direction := Input.get_axis("move_left", "move_right")
	
	# Flip Sprite
	player.update_facing(direction)
	
	# Apply movement
	if direction != 0:
		player.velocity.x = move_toward(player.velocity.x, direction * player.speed, player.acceleration * delta)
	else:
		transitioned.emit(self, "idle")
	
	
	# Other Transitions
	if player.jump_input_buffer_timer > 0.0 and player.can_jump():
		player.jump_input_buffer_timer = 0.0
		transitioned.emit(self, "jumpcharge")
		
		return
	
	if player.action_input_buffer_timer > 0.0:
		player.action_input_buffer_timer = 0.0
		transitioned.emit(self, "action")
	
	
	if player.block_input_buffer_timer > 0.0:
		player.block_input_buffer_timer = 0.0
		transitioned.emit(self, "block")
	
	if player.dig_input_buffer_timer > 0.0 and player.unlocked_digging:
		var target = player.get_dig_target()
		
		if target != Vector2.INF: # If digging possible
			player.dig_target_position = target
			player.dig_input_buffer_timer = 0.0
			transitioned.emit(self, "dig_in")
		else:
			player.dig_input_buffer_timer = 0.0
			# For izzy in the future: kannst ja einen "not possible" sound abspielen
		

func exit() -> void:
	if sfx_player_run:
		sfx_player_run.stop()
