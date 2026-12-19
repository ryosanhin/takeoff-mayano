class_name TextCutIn
extends Control
## 右から中央へフェードインする文字を表示する。

signal finished

## 文字が右から中央へ移動し、不透明になる時間（秒）。
@export_range(0.01, 2.0, 0.01) var enter_duration: float = 0.5
## 中央で文字を表示する時間（秒）。
@export_range(0.0, 3.0, 0.05) var hold_duration: float = 1.0
## 文字が消える時間（秒）。
@export_range(0.01, 2.0, 0.01) var exit_duration: float = 0.5
## 文字の開始位置と中央の距離（px）。
@export_range(0.0, 720.0, 1.0) var slide_distance: float = 120.0

var _tween: Tween

@onready var _text_container: CenterContainer = $CenterContainer
@onready var _label: Label = $CenterContainer/Label


## 文字列を設定し、文字の入場から退場までを再生する。[br]
## [param text]: 中央に表示する文字列。
func play(text: String) -> void:
	if _tween:
		_tween.kill()
	_label.text = text
	modulate.a = 1.0
	_text_container.position.x = slide_distance
	_text_container.modulate.a = 0.0
	show()
	_tween = create_tween()
	_tween.tween_property(_text_container, "position:x", 0.0, enter_duration).set_trans(
			Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_text_container, "modulate:a", 1.0, enter_duration)
	_tween.tween_interval(hold_duration)
	_tween.tween_property(self, "modulate:a", 0.0, exit_duration)
	_tween.tween_callback(_finish)


## 表示を隠した後で、演出の完了を通知する。
func _finish() -> void:
	hide()
	finished.emit()
