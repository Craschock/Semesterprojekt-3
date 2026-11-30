extends Camera2D
class_name GameCamera

const NOISE_SPEED_MULTIPLIER: float = 100.0
const NOISE_OFFSET_Y: float = 100.0
const NOISE_OFFSET_ROT: float = 200.0
const MAX_TRAUMA: float = 1.0
const MIN_TRAUMA: float = 0.0

@export_category("Follow Settings")
## Offset to player head
@export var follow_offset: Vector2 = Vector2(0.0, -8.0)
## How fast the camera catches up to the player
@export var follow_smoothing: float = 8.0

@export_category("Trauma Shake Settings")
## How fast trauma decays back to 0 per second
@export var trauma_decay: float = 2.2
## Maximum pixel displacement at full trauma
@export var max_shake_offset: Vector2 = Vector2(6.7, 6.7)
## Maximum rotation in degrees at full trauma
@export var max_shake_roll_deg: float = 1.5
## Noise frequency for smooth organic rumble
@export var noise_frequency: float = 0.5

# TODO: Remove on build
@export_category("Debug Zoom")
@export var allow_debug_zoom: bool = true
@export var zoom_step: float = 0.1
@export var min_zoom: float = 0.2
@export var max_zoom: float = 5.0

var trauma: float = 0.0
var noise_time: float = 0.0
var _noise: FastNoiseLite = FastNoiseLite.new()

func _ready() -> void:
	EffectManager.active_camera = self
	make_current()
	
	# Seed for camera shake
	_noise.seed = randi()
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_noise.frequency = noise_frequency

func _process(delta: float) -> void:
	_follow_player(delta)
	_process_shake(delta)

func _follow_player(delta: float) -> void:
	var target: Node2D = PlayerManager.player
	if target == null or not is_instance_valid(target):
		return
		
	var desired_pos: Vector2 = target.global_position + follow_offset
	var weight: float = 1.0 - exp(-follow_smoothing * delta)
	global_position = global_position.lerp(desired_pos, weight)

func _process_shake(delta: float) -> void:
	if trauma > MIN_TRAUMA:
		trauma = maxf(trauma - trauma_decay * delta, MIN_TRAUMA)
		var shake_power: float = trauma * trauma
		noise_time += delta * NOISE_SPEED_MULTIPLIER
		
		offset.x = max_shake_offset.x * shake_power * _noise.get_noise_2d(noise_time, 0.0)
		offset.y = max_shake_offset.y * shake_power * _noise.get_noise_2d(noise_time, NOISE_OFFSET_Y)
		rotation_degrees = max_shake_roll_deg * shake_power * _noise.get_noise_2d(noise_time, NOISE_OFFSET_ROT)
	else:
		offset = Vector2.ZERO
		rotation_degrees = 0.0

func add_trauma(amount: float) -> void:
	trauma = clampf(trauma + amount, MIN_TRAUMA, MAX_TRAUMA)

func snap_to_target(world_pos: Vector2) -> void:
	global_position = world_pos + follow_offset

func _unhandled_input(event: InputEvent) -> void:
	if not allow_debug_zoom:
		return
	if event is InputEventMouseButton and event.is_pressed():
		var step := Vector2(zoom_step, zoom_step)
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom += step
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom -= step
		zoom = zoom.clamp(Vector2(min_zoom, min_zoom), Vector2(max_zoom, max_zoom))
