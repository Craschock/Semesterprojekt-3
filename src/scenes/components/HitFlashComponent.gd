extends Node
class_name HitFlashComponent

const BLINK_PARAM: String = "blink_intensity"
const COLOR_PARAM: String = "blink_color"

@export_category("References")
## The AnimatedSprite2D that should flash
@export var target_sprite: AnimatedSprite2D
## HitboxComponent to listen to
@export var hitbox_component: HitboxComponent
## hit flash shader
@export var flash_shader: Shader

@export_category("Flash Settings")
## How long white flash takes to fade back to normal
@export var flash_duration: float = 0.18
## Color of hit flash
@export var flash_color: Color = Color.RED

var _flash_material: ShaderMaterial = null
var _active_tween: Tween = null

func _ready() -> void:
	if target_sprite and flash_shader:
		_flash_material = ShaderMaterial.new()
		_flash_material.shader = flash_shader
		target_sprite.material = _flash_material
		_flash_material.set_shader_parameter(COLOR_PARAM, flash_color)
	
	
	if hitbox_component:
		hitbox_component.hit_received.connect(_on_hit_received)

func _on_hit_received(_attack: AttackComponent) -> void:
	flash()

func flash(duration: float = flash_duration) -> void:
	if not _flash_material:
		return
		
	if _active_tween and _active_tween.is_valid():
		_active_tween.kill()
		
	_set_blink_intensity(1.0)
	_active_tween = create_tween()
	_active_tween.tween_method(_set_blink_intensity, 1.0, 0.0, duration)


func _set_blink_intensity(value: float) -> void:
	_flash_material.set_shader_parameter(BLINK_PARAM, value)
