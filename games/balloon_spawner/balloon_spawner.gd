class_name BalloonSpawner
extends Node2D
## 指定された1種類の風船を生成し、得点通知を進行側へ中継する。

signal score_earned(score: int)

@export var ballon_prefab: PackedScene

@export_range(1, 100, 1, "or_greater") var _score: int = 1
## 半径28pxを1.0とするサイズ倍率。得点とは独立して調整する。
@export_range(0.05, 3.0, 0.05, "or_greater") var _size_multiplier: float = 1.0
@export_range(0.1, 5.0, 0.05, "or_greater") var _spawn_interval: float = 3.25
## start()から初回の定期生成までの秒数。以後は_spawn_interval間隔で生成する。
@export_range(0.0, 5.0, 0.05, "or_greater") var _first_spawn_delay: float = 0.65
@export_range(0, 50, 1, "or_greater") var _initial_balloon_count: int = 2
@export var _speed_range := Vector2(55, 95)
@export var _balloon_color := Color(1.0, 0.4, 0.4)
## 0ならランダム、それ以外なら再現可能な乱数列を使う。
@export var random_seed: int = 0

var _rng := RandomNumberGenerator.new()
var _elapsed: float = 0.0
var _movement_bounds: Rect2

@onready var _spawn_region: ReferenceRect = $SpawnRegion


## 設定を検証し、表示ウィンドウに依存しない基準画面領域を取得する。
func _ready() -> void:
	assert(_score > 0 and _size_multiplier > 0.0, "得点とサイズ倍率は正の値が必要")
	assert(_spawn_interval > 0.0 and _first_spawn_delay >= 0.0, "生成間隔と初回待ち時間が不正")
	assert(_speed_range.x >= 0.0 and _speed_range.y >= _speed_range.x, "移動速度の範囲が不正")
	_movement_bounds = Rect2(Vector2.ZERO, Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height"),
	))
	if random_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = random_seed
	set_physics_process(false)


## 一定間隔で画面の左右から風船を生成する。[br]
## [param delta]: 前回の物理更新からの経過秒数。
func _physics_process(delta: float) -> void:
	_elapsed += delta
	while _elapsed >= _spawn_interval:
		_elapsed -= _spawn_interval
		spawn_balloon()


## 領域内に初期風船を生成し、設定された初回待ち時間で定期生成を開始する。
func start() -> void:
	_elapsed = _spawn_interval - _first_spawn_delay
	for index in _initial_balloon_count:
		spawn_balloon(true)
	set_physics_process(true)


## 定期生成と既存風船の移動を停止する。生成領域ノードは対象にしない。
func stop() -> void:
	set_physics_process(false)
	for child in get_children():
		if child is Balloon:
			child.set_physics_process(false)


## 固定得点・サイズ倍率・色とランダムな高さ・速度・左右で風船を生成する。[br]
## [param start_inside]: trueなら生成領域内へ中心を配置する。
func spawn_balloon(start_inside: bool = false) -> Balloon:
	var region := _spawn_region.get_global_rect()
	var spawn_y := _rng.randf_range(region.position.y, region.end.y)
	var direction := -1.0 if _rng.randf() < 0.5 else 1.0
	var speed := _rng.randf_range(_speed_range.x, _speed_range.y)
	var balloon := ballon_prefab.instantiate() as Balloon
	balloon.configure(_score, _size_multiplier, Vector2(direction * speed, 0), _balloon_color, _movement_bounds)
	balloon.popped.connect(_on_balloon_popped)
	add_child(balloon)
	var margin := balloon.get_radius() + 4.0
	var spawn_x := _movement_bounds.position.x - margin if direction > 0.0 else _movement_bounds.end.x + margin
	if start_inside:
		spawn_x = _rng.randf_range(region.position.x, region.end.x)
	balloon.global_position = Vector2(spawn_x, spawn_y)
	return balloon


## 得点だけをゲーム進行側へ通知する。[br]
## [param points]: 割れた風船の得点。
func _on_balloon_popped(points: int) -> void:
	score_earned.emit(points)
