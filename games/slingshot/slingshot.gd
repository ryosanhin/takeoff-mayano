class_name Slingshot
extends Node2D
## 発射位置の選択、ゴムの操作、発射、再装填を管理する。

signal shot_launched
signal flight_finished

enum State { SELECTING, PULLING, FLYING, DISABLED, LOCKED }

## 中央の待機位置から引っ張れる最大距離（px）。
@export_range(1.0, 240.0, 1.0, "or_greater") var max_pull_distance: float = 120.0
## 引っ張った距離から発射速度を求める係数（1/s）。
@export_range(0.1, 20.0, 0.1, "or_greater") var launch_speed_multiplier: float = 9.5
## 発射台の中心が移動できるX座標の範囲。
@export var horizontal_limits := Vector2(64, 656)

var state: State = State.SELECTING
var _drag_start := Vector2.ZERO

@onready var _left_anchor: Marker2D = $LeftAnchor
@onready var _right_anchor: Marker2D = $RightAnchor
@onready var _rest_position: Marker2D = $RestPosition
@onready var _rubber: Line2D = $Rubber
@onready var _character: Character = $Character


## 飛行終了の通知を接続し、キャラクターとゴムを待機位置に配置する。
func _ready() -> void:
	_character.flight_finished.connect(_on_flight_finished)
	reload()


## マウス移動による発射位置選択と、クリック位置を基準にしたドラッグを処理する。[br]
## [param event]: ビューポートから渡された入力イベント。
func _unhandled_input(event: InputEvent) -> void:
	if state != State.SELECTING and state != State.PULLING:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_position: Vector2 = get_canvas_transform().affine_inverse() * event.position
		if event.pressed and state == State.SELECTING:
			_follow_mouse(mouse_position.x)
			_drag_start = mouse_position
			state = State.PULLING
		elif not event.pressed and state == State.PULLING:
			_update_drag_position(mouse_position)
			var pull := _rest_position.position - _character.position
			if pull.is_zero_approx():
				reload()
			else:
				state = State.FLYING
				_character.launch(pull * launch_speed_multiplier)
				_update_rubber(_rest_position.position)
				shot_launched.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var mouse_position: Vector2 = get_canvas_transform().affine_inverse() * event.position
		if state == State.SELECTING:
			_follow_mouse(mouse_position.x)
		elif state == State.PULLING:
			_update_drag_position(mouse_position)
		get_viewport().set_input_as_handled()


## フォーカスを失った場合は発射せずにドラッグを取り消す。[br]
## [param what]: Godotから通知された種類。
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == State.PULLING:
		reload()


## キャラクター・ゴム・操作状態を再装填する。発射台の位置は維持する。[br]
## [param input_enabled]: 再装填直後から操作を許可するか。
func reload(input_enabled: bool = true) -> void:
	_character.reset_flight()
	_character.visible = true
	_character.position = _rest_position.position
	_drag_start = Vector2.ZERO
	state = State.SELECTING if input_enabled else State.LOCKED
	_update_rubber(_rest_position.position)


## カットイン待ちの操作を解放する。
func enable_input() -> void:
	if state == State.LOCKED:
		state = State.SELECTING


## ゲーム終了後の操作と接触判定を無効にする。
func disable() -> void:
	_character.reset_flight()
	_character.visible = false
	state = State.DISABLED
	_update_rubber(_rest_position.position)


## Y座標を変えず、移動範囲内で発射台をマウスに追従させる。[br]
## [param mouse_x]: マウスのグローバルX座標。
func _follow_mouse(mouse_x: float) -> void:
	global_position.x = clampf(mouse_x, horizontal_limits.x, horizontal_limits.y)


## クリック時点からの移動量で、キャラクターとゴムを最大距離内で移動する。[br]
## [param mouse_position]: マウスのグローバル座標。
func _update_drag_position(mouse_position: Vector2) -> void:
	var offset := (mouse_position - _drag_start).limit_length(max_pull_distance)
	_character.position = _rest_position.position + offset
	_update_rubber(_character.position)


## 左右の固定点と指定された中央位置でゴムの3点を更新する。[br]
## [param center]: パチンコ内のローカル座標で表した中央位置。
func _update_rubber(center: Vector2) -> void:
	_rubber.points = PackedVector2Array([_left_anchor.position, center, _right_anchor.position])


## 再装填するか終了するかをゲーム進行側に委ねる。
func _on_flight_finished() -> void:
	state = State.DISABLED
	flight_finished.emit()
