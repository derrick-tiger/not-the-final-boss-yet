extends CanvasLayer

@export_file("*.tscn") var initial_scene: String

var track = preload("res://Audio/MagicTemple.mp3")
var track2 = preload("res://Audio/GoofyMonster.mp3")

func _ready() -> void:
	$Screen/PlayButton.grab_focus()
	MusicManager.change_music(track)


func _on_play_button_pressed() -> void:
	$Screen/PlayButton.disabled = true
	MusicManager.change_music(track2)
	SceneLoader.load_scene(initial_scene)
