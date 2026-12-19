extends Node
## 1回の発射と得点を含むゲーム進行を管理する。

signal shot_launched
signal balloon_popped
signal restart_requested
signal title_requested
signal result_revealed

var total_score: int = 0
var is_finished: bool = false

@onready var _slingshot: Slingshot = $Slingshot
@onready var _spawners: Node = $BalloonSpawners
@onready var _ui: GameUI = $UI


## 通知を接続して初期風船とUIを準備する。
func _ready() -> void:
	_ui.result_revealed.connect(result_revealed.emit)
	_ui.restart_requested.connect(_restart)
	_ui.title_requested.connect(title_requested.emit)
	_ui.cut_in_finished.connect(_on_cut_in_finished)
	_slingshot.shot_launched.connect(_on_shot_launched)
	_slingshot.flight_finished.connect(_on_flight_finished)
	for child in _spawners.get_children():
		if child is BalloonSpawner:
			child.score_earned.connect(_on_score_earned)
			child.start()
	_update_ui()
	_prepare_attempt()


## Rキーでシーンを読み直し、全要素を初期状態へ戻す。[br]
## [param event]: ビューポートから渡された入力イベント。
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"reset"):
		get_viewport().set_input_as_handled()
		_restart()


## ボタンとRキーからゲームをやり直す。
func _restart() -> void:
	if get_tree().current_scene == self:
		get_tree().reload_current_scene()
	else:
		restart_requested.emit()


## 発射音のために発射成立を通知する。
func _on_shot_launched() -> void:
	shot_launched.emit()


## 1回の飛行終了で得点を確定し、風船と発射台を停止する。
func _on_flight_finished() -> void:
	if is_finished:
		return
	is_finished = true
	_slingshot.disable()
	for child in _spawners.get_children():
		if child is BalloonSpawner:
			child.stop()
	_update_ui()


## 飛行中の得点を上限なしで加算する。[br]
## [param score]: 風船から通知された得点。
func _on_score_earned(score: int) -> void:
	if is_finished or _slingshot.state != Slingshot.State.FLYING:
		return
	total_score += score
	balloon_popped.emit()
	_update_ui()


## 操作を止めて装填し、開始の合図を表示する。
func _prepare_attempt() -> void:
	_slingshot.reload(false)
	_ui.show_start()


## カットインが消えてから発射台の操作を解放する。
func _on_cut_in_finished() -> void:
	_slingshot.enable_input()


## UIへ必要な表示値だけを渡す。
func _update_ui() -> void:
	_ui.update_status(total_score, is_finished)


## 明転中はUI演出を止め、風船の生成と移動を継続する。[br]
## [param active]: シーン遷移中ならtrue。
func set_transition_active(active: bool) -> void:
	_ui.process_mode = Node.PROCESS_MODE_DISABLED if active else Node.PROCESS_MODE_INHERIT
