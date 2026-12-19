class_name BalloonPop
extends Sprite2D
## 元の風船と同じ色と大きさで破裂画像を一時表示する。

const POP_DURATION := 0.15


## 破裂した風船の見た目を引き継ぐ。[br]
## [param color]: 風船の色。[br]
## [param sprite_scale]: 風船本体の表示倍率。
func configure(color: Color, sprite_scale: Vector2) -> void:
	modulate = color
	scale = sprite_scale


## 表示時間が経過したら演出を削除する。
func _ready() -> void:
	await get_tree().create_timer(POP_DURATION, false).timeout
	queue_free()
