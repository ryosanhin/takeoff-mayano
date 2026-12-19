extends Node
## 設定済みの雲画像を最初に並べ替え、同じ並びで左へ循環させる。

## 雲が左へ移動する速度（px/秒）。
@export_range(0.0, 180.0, 1.0, "or_greater") var scroll_speed: float = 90.0

var _clouds: Array[Sprite2D] = []
var _cycle_width: float = 0.0


## 子の雲を一度だけ並べ替え、表示幅に合わせて隙間なく配置する。
func _ready() -> void:
	for cloud: Sprite2D in get_children():
		_clouds.append(cloud)
	_clouds.shuffle()
	for cloud in _clouds:
		cloud.position.x = _cycle_width
		_cycle_width += cloud.texture.get_width() * cloud.scale.x


## 左へ移動し、全体が退出した画像を移動の超過分を保って最後尾へ戻す。[br]
## [param delta]: 前回の描画更新からの経過秒数。
func _process(delta: float) -> void:
	for cloud in _clouds:
		cloud.position.x -= scroll_speed * delta
		var width := cloud.texture.get_width() * cloud.scale.x
		while cloud.position.x + width <= 0.0:
			cloud.position.x += _cycle_width
