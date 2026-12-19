class_name Character
extends CharacterBody2D
## パチンコから発射され、重力を受けて飛行するキャラクター。

signal flight_finished

enum DisplayState { LOADED, ASCENDING, TURNING, DESCENDING }

@export_group("mayano textures")
@export var pulling_texture: Texture2D
@export var ascending_texture:Texture2D
@export var descending_texture:Texture2D
@export_group("")

## 下向きの加速度（px/s²）。
@export_range(0.0, 2000.0, 1.0, "or_greater") var gravity: float = 650.0
## 円形判定全体が上下左右のいずれかへ退出したら飛行を終了する。
@export var flight_bounds := Rect2(0, 0, 720, 960)
## 調整時に重力を0にした場合などにも進行を止めないための上限（秒）。
@export_range(1.0, 30.0, 0.1, "or_greater") var max_flight_duration: float = 10.0

## 頂点で縦に潰してから広げる演出の全体時間（秒）。
@export_range(0.02, 1.0, 0.01) var turn_duration: float = 0.2

var _display_state: DisplayState = DisplayState.LOADED
var _turn_elapsed: float = 0.0
var is_flying: bool = false
var _flight_duration: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _base_sprite_scale: Vector2 = _sprite.scale

@onready var _collision_shape: CollisionShape2D = $CollisionShape2D


## 重力と速度で飛行し、画面外への退出または時間上限で終了する。[br]
## [param delta]: 前回の物理更新からの経過秒数。
func _physics_process(delta: float) -> void:
	if not is_flying:
		return

	_flight_duration += delta
	velocity.y += gravity * delta
	_update_display(delta)
	move_and_slide()
	var shape_bounds := (
			_collision_shape.global_transform * _collision_shape.shape.get_rect()
	)
	var fully_outside := (
			shape_bounds.end.x < flight_bounds.position.x
			or shape_bounds.position.x > flight_bounds.end.x
			or shape_bounds.end.y < flight_bounds.position.y
			or shape_bounds.position.y > flight_bounds.end.y
	)
	if fully_outside or _flight_duration >= max_flight_duration:
		reset_flight()
		flight_finished.emit()


## 初速度を設定し、風船への接触判定と飛行を開始する。[br]
## [param initial_velocity]: 発射時の速度（px/s）。
func launch(initial_velocity: Vector2) -> void:
	if is_flying:
		return

	velocity = initial_velocity
	is_flying = true
	_flight_duration = 0.0
	set_collision_layer_value(1, true)
	_set_display(DisplayState.ASCENDING if velocity.y < 0.0 else DisplayState.DESCENDING)


## 速度・飛行状態・風船への接触判定を待機状態に戻す。
func reset_flight() -> void:
	velocity = Vector2.ZERO
	is_flying = false
	_flight_duration = 0.0
	set_collision_layer_value(1, false)
	_set_display(DisplayState.LOADED)


## 表示状態を変更し、演出経過と拡縮を復元する。[br]
## [param state]: 切り替え先の表示状態。
func _set_display(state: DisplayState) -> void:
	_display_state = state
	_turn_elapsed = 0.0
	_sprite.scale = _base_sprite_scale
	match state:
		DisplayState.LOADED:
			_sprite.texture = pulling_texture
		DisplayState.ASCENDING, DisplayState.TURNING:
			_sprite.texture = ascending_texture
		DisplayState.DESCENDING:
			_sprite.texture = descending_texture


## 頂点通過時に上昇画像を潰し、下降画像へ差し替えて広げる。[br]
## [param delta]: 前回の物理更新からの経過秒数。
func _update_display(delta: float) -> void:
	if _display_state == DisplayState.ASCENDING and velocity.y >= 0.0:
		_set_display(DisplayState.TURNING)
	if _display_state != DisplayState.TURNING:
		return

	_turn_elapsed += delta
	var progress := clampf(_turn_elapsed / turn_duration, 0.0, 1.0)
	_sprite.texture = ascending_texture if progress < 0.5 else descending_texture
	_sprite.scale.y = _base_sprite_scale.y * absf(1.0 - 2.0 * progress)
	if progress >= 1.0:
		_set_display(DisplayState.DESCENDING)
