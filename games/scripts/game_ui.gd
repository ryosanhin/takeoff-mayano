class_name GameUI
extends CanvasLayer
## ゲーム進行側から受け取った値と開始のカットインを表示する。

signal restart_requested
signal title_requested
signal result_revealed
signal cut_in_finished

@onready var _score_label: Label = $Score
@onready var _result: GameResult = $ResultCenter/Result
@onready var _cut_in: TextCutIn = $TextCutIn


## カットインの完了をゲーム進行側へ中継する。
func _ready() -> void:
	_result.result_revealed.connect(result_revealed.emit)
	_result.restart_requested.connect(restart_requested.emit)
	_result.title_requested.connect(title_requested.emit)
	_cut_in.finished.connect(_on_cut_in_finished)


## 発射前に開始の合図を表示する。
func show_start() -> void:
	_cut_in.play("スタート！")


## 得点と終了結果を表示する。[br]
## [param score]: 上限なしの合計得点。[br]
## [param finished]: 結果が確定したか。
func update_status(score: int, finished: bool) -> void:
	_score_label.text = "得点  %d" % score
	if finished and not _result.visible:
		_score_label.hide()
		_result.view_result(score)


## 開始の合図が消えたことを通知する。
func _on_cut_in_finished() -> void:
	cut_in_finished.emit()
