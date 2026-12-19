extends SceneTree
## 得点表示とボタンの解禁を検証する。

const RESULT := preload("res://games/hud/result.tscn")
var _count: int = 0


## シーン追加が可能になってから実行する。
func _initialize() -> void:
	_run.call_deferred()


## 得点表示時に両ボタンが使え、通知が計2回になることを確認する。
func _run() -> void:
	var panel: GameResult = RESULT.instantiate()
	root.add_child(panel)
	panel.score_delay = 0.0
	panel.result_revealed.connect(func() -> void: _count += 1)
	panel.view_result(123)
	assert(_count == 1 and panel._retry_button.disabled and panel._back_button.disabled)
	await panel._tween.finished
	assert(_count == 2 and panel._score_label.text == "得点：123点")
	assert(not panel._retry_button.disabled and not panel._back_button.disabled)
	panel.free()
	print("result OK")
	quit()
