extends Node
class_name SquashStretchComponent

@export_category("References")
## Sprite to squash and stretch
@export var target_sprite: AnimatedSprite2D

@export_category("Presets")
## Stretch tall on jump takeoff
@export var jump_stretch_ratio: Vector2 = Vector2(0.82, 1.22)
## Squash wide on landing
@export var land_squash_ratio: Vector2 = Vector2(1.24, 0.78)
## Pop on parry or attack
@export var pop_ratio: Vector2 = Vector2(1.18, 1.18)
## Default recovery time back to normal scale
@export var default_return_duration: float = 0.14

var _base_scale: Vector2 = Vector2.ONE
var _tween: Tween = null

func _ready() -> void:
	if target_sprite:
		_base_scale = target_sprite.scale

func trigger(ratio: Vector2, return_duration: float = default_return_duration) -> void:
	if not target_sprite:
		return
		
	if _tween and _tween.is_valid():
		_tween.kill()
		
	target_sprite.scale = Vector2(_base_scale.x * ratio.x, _base_scale.y * ratio.y)
	_tween = create_tween()
	_tween.tween_property(target_sprite, "scale", _base_scale, return_duration) \
		.set_trans(Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)

func play_jump() -> void:
	trigger(jump_stretch_ratio)

func play_land() -> void:
	trigger(land_squash_ratio)

func play_pop() -> void:
	trigger(pop_ratio, 0.12)
