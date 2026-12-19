class_name Balloon
extends Area2D
## 渡された設定に基づき表示・移動し、飛行中の接触で一度だけ得点を通知する風船。

signal popped(score: int)

@export var _pop_balloon_prefab: PackedScene

var score: int = 1
var _size_multiplier: float = 1.0
var _movement_velocity := Vector2.ZERO
var _color := Color(1.0, 0.4, 0.4)
var _movement_bounds := Rect2(0, 0, 720, 960)
var _base_sprite_scale := Vector2.ONE
var _base_radius: float = 28.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _collision_shape: CollisionShape2D = $CollisionShape2D
@onready var _score_label: Label = $ScoreLabel


## 基準サイズを保存し、この風船専用の形状へ設定を反映する。
func _ready() -> void:
	_base_sprite_scale = _sprite.scale
	_collision_shape.shape = _collision_shape.shape.duplicate()
	_base_radius = (_collision_shape.shape as CircleShape2D).radius
	_apply_configuration()
	body_entered.connect(_on_body_entered)


## 初期パラメーターを保存する。ツリー追加前の呼び出しでは子ノードに触れない。[br]
## [param balloon_score]: 正の得点。[br]
## [param size_multiplier]: 半径28pxを1.0とする正のサイズ倍率。[br]
## [param movement_velocity]: 水平移動速度（px/s）。[br]
## [param color]: 仮素材の色。[br]
## [param movement_bounds]: 退出判定に使う画面領域。
func configure(
	balloon_score: int,
	size_multiplier: float,
	movement_velocity: Vector2,
	color: Color,
	movement_bounds: Rect2,
) -> void:
	assert(balloon_score > 0 and size_multiplier > 0.0, "風船の得点とサイズ倍率は正の値が必要")
	score = balloon_score
	_size_multiplier = size_multiplier
	_movement_velocity = Vector2(movement_velocity.x, 0.0)
	_color = color
	_movement_bounds = movement_bounds
	if is_node_ready():
		_apply_configuration()


## 水平移動し、進行方向の画面端から完全に退出したら得点を与えず削除する。[br]
## [param delta]: 前回の物理更新からの経過秒数。
func _physics_process(delta: float) -> void:
	position += _movement_velocity * delta
	var radius := get_radius()
	if (
			(_movement_velocity.x > 0.0 and global_position.x - radius > _movement_bounds.end.x)
			or (_movement_velocity.x < 0.0 and global_position.x + radius < _movement_bounds.position.x)
	):
		queue_free()


## サイズ倍率を反映した当たり判定の半径を返す。
func get_radius() -> float:
	return (_collision_shape.shape as CircleShape2D).radius


## 保存したサイズ倍率を表示と当たり判定へ適用する。
func _apply_configuration() -> void:
	_sprite.scale = _base_sprite_scale * _size_multiplier
	_sprite.modulate = _color
	(_collision_shape.shape as CircleShape2D).radius = _base_radius * _size_multiplier
	var radius := get_radius()
	# ラベルを拡縮せず、小型の風船でも20pxの文字を保つ。
	_score_label.position = Vector2(-radius, -radius)
	_score_label.size = Vector2(radius, radius) * 2.0
	_score_label.text = str(score)


## 飛行中の接触に対して一度だけ得点を通知し、同じ位置に破裂演出を生成する。[br]
## [param body]: 風船の判定範囲に入った物理ボディ。
func _on_body_entered(body: Node2D) -> void:
	if is_queued_for_deletion():
		return
	if body is Character and body.is_flying:
		queue_free()
		var effect := _pop_balloon_prefab.instantiate() as BalloonPop
		effect.configure(_color, _sprite.scale)
		effect.position = position
		get_parent().add_child(effect)
		popped.emit(score)
