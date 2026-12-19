extends Node

const TITLE_PATH := "res://scenes/title/title_scene.tscn"
const GAME_BASE_PATH := "res://scenes/game_base.tscn"
const TRANSITION_EFFECT_PATH := "res://utils/transition_management/fade_up_to_down.tscn"

@export var _background_music: AudioCue
@export var _shot_launched_sound: AudioCue
@export var _balloon_popped_sound: AudioCue
@export var _result_revealed_sound: AudioCue

var _suspended_scene: Node
var _previous_process_mode: ProcessMode

@onready var _audio: AudioController = $AudioController
@onready var _controller: SceneController = $SceneController


## タイトルの開始要求と画面遷移の通知を接続する。
func _ready() -> void:
	_audio.play_async(_background_music)
	_audio.cache_async(_shot_launched_sound)
	_audio.cache_async(_balloon_popped_sound)
	_audio.cache_async(_result_revealed_sound)
	$MainSceneRoot/TitleScene.start_requested.connect(_change_scene.bind(GAME_BASE_PATH), CONNECT_DEFERRED)
	_controller.scene_change_started.connect(_suspend_main_scene)
	_controller.main_scene_added.connect(_on_main_scene_added)
	_controller.scene_change_completed.connect(_on_scene_change_completed)


## フェードを挟んでメインシーンを切り替える。[br]
## [param path]: 遷移先のシーンパス。
func _change_scene(path: String) -> void:
	if _controller.is_changing:
		return
	var result := await _controller.change_main_scene_async(path, TRANSITION_EFFECT_PATH, true)
	if is_instance_valid(_suspended_scene):
		_suspended_scene.process_mode = _previous_process_mode
	_suspended_scene = null
	if result != SceneController.ChangeResult.SUCCESS:
		push_error("画面を指定したシーンに切り替えられませんでした: %s" % result)


## 暗転中の旧シーンの入力とゲーム進行を止める。[br]
## [param _scene_reference]: 切り替え先のパス。
func _suspend_main_scene(_scene_reference: String) -> void:
	_suspended_scene = $MainSceneRoot.get_child(0)
	_previous_process_mode = _suspended_scene.process_mode
	_suspended_scene.process_mode = Node.PROCESS_MODE_DISABLED


## 追加した画面のボタンを接続する。背景と風船は明転中も動かす。[br]
## [param scene_reference]: 追加されたシーンのパス。
func _on_main_scene_added(scene_reference: String) -> void:
	var scene := $MainSceneRoot.get_child(0)
	if scene_reference == TITLE_PATH:
		scene.start_requested.connect(_change_scene.bind(GAME_BASE_PATH), CONNECT_DEFERRED)
	else:
		scene.shot_launched.connect(_audio.play_async.bind(_shot_launched_sound))
		scene.balloon_popped.connect(_audio.play_async.bind(_balloon_popped_sound))
		scene.result_revealed.connect(_audio.play_async.bind(_result_revealed_sound))
		scene.restart_requested.connect(_change_scene.bind(GAME_BASE_PATH), CONNECT_DEFERRED)
		scene.title_requested.connect(_change_scene.bind(TITLE_PATH), CONNECT_DEFERRED)
		scene.set_transition_active(true)


## 明転完了後にゲーム開始のカットインを進める。[br]
## [param scene_reference]: 表示を完了したシーンのパス。
func _on_scene_change_completed(scene_reference: String) -> void:
	if scene_reference == GAME_BASE_PATH:
		$MainSceneRoot.get_child(0).set_transition_active(false)
