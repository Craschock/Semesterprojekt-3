extends Node

const DEFAULT_TIME_SCALE: float = 1.0
const DEFAULT_HITSTOP_SCALE: float = 0.05

var active_camera: GameCamera = null
var _hitstop_token: int = 0


## Sparks that fly when attacking
var spark_burst_scene: PackedScene = preload("res://src/scenes/vfx/spark_burst/spark_burst.tscn")

## Hit stzop effect
func hit_stop(duration: float = 0.05, time_scale: float = DEFAULT_HITSTOP_SCALE) -> void:
	# Token system if several hits happen
	_hitstop_token += 1
	var my_token: int = _hitstop_token
	
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	
	if _hitstop_token == my_token:
		Engine.time_scale = DEFAULT_TIME_SCALE

## Camera shake effect
func shake_camera(trauma_amount: float) -> void:
	if active_camera and is_instance_valid(active_camera):
		active_camera.add_trauma(trauma_amount)

func spawn_sparks(world_pos: Vector2, spark_color: Color, particle_amount: int = 14) -> void:
	if not spark_burst_scene:
		return
	var sparks = spark_burst_scene.instantiate()
	sparks.global_position = world_pos
	get_tree().current_scene.add_child(sparks)
	sparks.burst(spark_color, particle_amount)


# Old stuff

# Load scene into memory
var damage_number_scene: PackedScene = preload("res://src/scenes/ui/text labels/damage_number.tscn")

func spawn_damage_number(spawn_position: Vector2, amount: int) -> void:
	var dmg = damage_number_scene.instantiate()
	
	# Add to game tree so it doesn't move
	get_tree().current_scene.add_child(dmg)
	
	dmg.global_position = spawn_position
	dmg.start(amount)
