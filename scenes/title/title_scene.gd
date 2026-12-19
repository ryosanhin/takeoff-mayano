extends Node

signal start_requested

@export var copyright_viewer: PackedScene

@onready var _start_button: Button = %StartButton
@onready var _copyright_button: Button = %CopyrightButton


## タイトルの風船を生成し、メニュー操作を接続する。
func _ready() -> void:
	$BalloonSpawner0.start()
	$BalloonSpawner1.start()
	_start_button.pressed.connect(start_requested.emit)
	_copyright_button.pressed.connect(_show_copyright)


## 権利表記を閉じるまで背面のボタンを無効にする。
func _show_copyright() -> void:
	var viewer := copyright_viewer.instantiate()
	_start_button.disabled = true
	_copyright_button.disabled = true
	viewer.tree_exited.connect(_restore_menu)
	add_child(viewer)


## 権利表記を閉じた後に操作を戻す。
func _restore_menu() -> void:
	_start_button.disabled = false
	_copyright_button.disabled = false
	_copyright_button.grab_focus()
