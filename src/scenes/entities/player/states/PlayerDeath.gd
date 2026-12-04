extends State
class_name PlayerDeath

var player: PlayerMovement

const SPRITE_DEATH: String = "death"

@export_category("Sound")
#Izzy here: making player_death a variable
@export var sfx_player_death: AudioStreamPlayer2D

func _ready() -> void:
	player = owner

func enter() -> void:
	player.allow_input(false)
	
	# Turn off the hitbox so dead bodies block attacks
	player.hitbox_component.set_deferred("disabled", true)
	
	player.sprite_2d.play(SPRITE_DEATH)
	
	# sound
	if sfx_player_death:
		sfx_player_death.play()
	
	# Reload the game after 5 seconds, change later
	get_tree().create_timer(5).timeout.connect(reload_game)

func physics_update(delta: float) -> void:
	# Friction so player does not slide around on death
	var weight: float = 1.0 - exp(-4 * delta)
	player.velocity.x = lerp(player.velocity.x, 0.0, weight)

func reload_game() -> void:
	get_tree().reload_current_scene()
