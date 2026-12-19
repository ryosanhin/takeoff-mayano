extends SceneTree
## 生成間隔と生成元からの得点通知の中継を検証する。

const TestHelper := preload("res://tests/supports/test_helper.gd")
const SPAWNER_SCENE := preload("res://games/balloon_spawner/balloon_spawner.tscn")

var _helper := TestHelper.new(true)


## ツリーの準備後にテストを開始する。
func _initialize() -> void:
	_run_tests.call_deferred()


## 生成時計と得点を検証し、結果を集計する。
func _run_tests() -> void:
	_test_spawn_timing()
	_test_score_relay()
	await _helper.finish(self, "balloon_spawner")


## 初期生成、初回待ち時間、以降の生成間隔を手動で進めた時間で確認する。
func _test_spawn_timing() -> void:
	_helper.change_test_name("spawn_timing")
	var spawner := _make_spawner()
	spawner.start()
	spawner.set_physics_process(false)
	_helper.assert_equal(_balloons(spawner).size(), 2, "開始時に設定個数を生成する")
	spawner._physics_process(0.25)
	_helper.assert_equal(_balloons(spawner).size(), 2, "初回待ち時間の途中では生成しない")
	spawner._physics_process(0.25)
	_helper.assert_equal(_balloons(spawner).size(), 3, "初回待ち時間で一個生成する")
	spawner._physics_process(1.0)
	_helper.assert_equal(_balloons(spawner).size(), 3, "次の生成間隔の途中では生成しない")
	spawner._physics_process(1.0)
	_helper.assert_equal(_balloons(spawner).size(), 4, "以降は設定間隔で一個生成する")
	spawner.free()


## 生成した風船の設定得点を変更せず中継する。
func _test_score_relay() -> void:
	_helper.change_test_name("score_relay")
	var spawner := _make_spawner()
	var scores: Array[int] = []
	spawner.score_earned.connect(func(score: int) -> void: scores.append(score))
	var balloon := spawner.spawn_balloon(true)
	_helper.assert_equal(balloon.score, 20, "生成元の設定得点を渡す")
	balloon.popped.emit(balloon.score)
	_helper.assert_array(scores, [20], "風船の得点通知を中継する")
	spawner.free()


## 実シーンから固定設定のスポナーを生成する。
func _make_spawner() -> BalloonSpawner:
	var spawner := SPAWNER_SCENE.instantiate() as BalloonSpawner
	spawner.random_seed = 12345
	spawner._score = 20
	spawner._initial_balloon_count = 2
	spawner._first_spawn_delay = 0.5
	spawner._spawn_interval = 2.0
	root.add_child(spawner)
	return spawner


## 生成済みの風船だけを取得する。[br]
## [param spawner]: 生成元。
func _balloons(spawner: BalloonSpawner) -> Array[Balloon]:
	var balloons: Array[Balloon] = []
	for child in spawner.get_children():
		if child is Balloon:
			balloons.append(child)
	return balloons
