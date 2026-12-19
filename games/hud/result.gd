class_name GameResult
extends PanelContainer
## 見出しの後に得点とボタンを表示する。

signal restart_requested
signal title_requested
signal result_revealed

## パネルが出てから得点を表示するまでの時間（秒）。
@export_range(0.0, 3.0, 0.05) var score_delay: float = 0.5

var _tween: Tween

@onready var _score_label: Label = %Score
@onready var _retry_button: Button = %Retry
@onready var _back_button: Button = %Back


## ボタン操作を画面遷移の要求として通知する。
func _ready() -> void:
	_retry_button.pressed.connect(restart_requested.emit)
	_back_button.pressed.connect(title_requested.emit)


## 見出しの後に得点と操作ボタンを表示する。[br]
## [param score]: 今回の合計得点。
func view_result(score: int) -> void:
	if _tween:
		_tween.kill()
	_score_label.text = "得点：%d点" % score
	_set_details_visible(false)
	show()
	result_revealed.emit()
	_tween = create_tween()
	_tween.tween_interval(score_delay)
	_tween.tween_callback(_reveal_score)


## 得点とボタンを同時に表示し、効果音用に通知する。
func _reveal_score() -> void:
	_set_details_visible(true)
	result_revealed.emit()


## レイアウトを維持しながら表示と入力を切り替える。[br]
## [param active]: 得点を表示してボタン操作を許可するか。
func _set_details_visible(active: bool) -> void:
	_score_label.modulate.a = 1.0 if active else 0.0
	for button: Button in [_retry_button, _back_button]:
		button.modulate.a = _score_label.modulate.a
		button.disabled = not active
