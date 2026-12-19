extends SceneTree
## 1発で得点が確定することを検証する。

const GAME_SCENE := preload("res://scenes/game_base.tscn")


## シーン追加が可能になってから実行する。
func _initialize() -> void:
	_run.call_deferred()


## 0点と全種類を割った場合を検証する。
func _run() -> void:
	for points in [0, 19]:
		var game := GAME_SCENE.instantiate()
		game.process_mode = Node.PROCESS_MODE_DISABLED
		root.add_child(game)
		var sling: Slingshot = game.get_node("Slingshot")
		assert(sling.state == Slingshot.State.LOCKED)
		game.get_node("UI/TextCutIn")._finish()
		assert(sling.state == Slingshot.State.SELECTING)
		sling.state = Slingshot.State.FLYING
		sling.shot_launched.emit()
		var sources := game.get_node("BalloonSpawners").get_children()
		assert(sources.size() == 4)
		for i in range(sources.size()):
			assert(sources[i]._score == [10, 6, 2, 1][i])
			if points > 0:
				sources[i].score_earned.emit(sources[i]._score)
		assert(game.get_node("UI/Score").text == "得点  %d" % points)
		sling.flight_finished.emit()
		assert(game.is_finished and game.get_node("UI/ResultCenter/Result").visible)
		sources[0].score_earned.emit(10)
		assert(game.total_score == points)
		game.free()
	print("game_base OK")
	quit()
