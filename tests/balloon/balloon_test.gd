extends SceneTree
## 接触通知からの加点が一度だけ行われることを検証する。

const TestHelper := preload("res://tests/supports/test_helper.gd")
const BALLOON_SCENE := preload("res://games/balloon/balloon.tscn")

var _helper := TestHelper.new(true)


## ツリーの準備後にテストを開始する。
func _initialize() -> void:
	_run_tests.call_deferred()


## 得点通知を検証し、結果を集計する。
func _run_tests() -> void:
	_test_score_notification()
	await _helper.finish(self, "balloon")


## 待機中は加点せず、飛行中の同一風船からは設定得点を一度だけ通知する。
func _test_score_notification() -> void:
	_helper.change_test_name("score_notification")
	var balloon := BALLOON_SCENE.instantiate() as Balloon
	balloon.configure(30, 1.0, Vector2.ZERO, Color.WHITE, Rect2(0, 0, 720, 960))
	root.add_child(balloon)
	balloon.set_physics_process(false)
	var character := Character.new()
	var scores: Array[int] = []
	balloon.popped.connect(func(score: int) -> void: scores.append(score))
	# 物理接触そのものは手動確認し、ここでは接触後の得点処理だけを検証する。
	balloon.body_entered.emit(character)
	_helper.assert_true(scores.is_empty(), "待機中は得点を通知しない")
	character.is_flying = true
	balloon.body_entered.emit(character)
	balloon.body_entered.emit(character)
	_helper.assert_array(scores, [30], "同じ風船の接触通知を重複加点しない")
	balloon.free()
	character.free()
