extends CanvasLayer

var track = preload("res://Audio/CaveTheme.ogg")
var track2 = preload("res://Audio/LivelyCity.mp3")

@onready var waiting_label = $Awaiting
@onready var display = $Display
@onready var main_label = $Label
@onready var character_holder = $Node2D

@export var chars_per_second: float = 15

var _tween: Tween


var waiting = false

var queue : Array[String]

signal finished

func next():
	var text = type_text(main_label,queue[0])
	queue.pop_at(0)
	await text.finished
	if len(queue) == 1:
		var tween = tween_character()
		await tween.finished
	await  get_tree().create_timer(0.5).timeout
	if !queue.is_empty():
		waiting_label.visible = true
		waiting = true
	else:
		finished.emit()

func tween_character() -> Tween:
	character_holder.visible = true
	var original_pos : Vector2 = character_holder.position
	character_holder.position = Vector2(160,260)
	var newtween : Tween
	newtween = create_tween()
	newtween.tween_property(character_holder,"position",original_pos,1.5)
	return newtween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	MusicManager.change_music(track)
	queue.append("and so the adventurers failed to defeat the final boss")
	queue.append("The king of slimes continued to reign supreme over the dungeon")
	queue.append("They lost this battle . . .")
	queue.append("But somehow they returned.")
	queue.append("This time they will come prepared . . .")
	next()
	await finished
	await get_tree().create_timer(2).timeout
	var tween : Tween = create_tween()
	tween.tween_property(main_label,"modulate:a",0.0,0.5)
	await tween.finished
	var tween2 : Tween = create_tween()
	var tween3 : Tween = create_tween()
	display.visible = true
	MusicManager.change_music(track2)
	display.modulate.a = 0
	tween2.tween_property(display,"modulate:a",1,0.5)
	tween3.tween_property(character_holder,"modulate:a",0,0.5)
	
 
func _input(event: InputEvent) -> void:
	if waiting == false : return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			waiting = false
			waiting_label.visible = false
			next()

func type_text(label : Label, text: String) -> Tween:
	label.text = text
	label.visible_characters = 0
	
	if _tween and _tween.is_valid():
		_tween.kill()
	
	var total_chars := label.get_total_character_count()
	var duration = total_chars / max(chars_per_second, 0.01)
	
	_tween = create_tween()
	_tween.tween_property(label, "visible_characters", total_chars, duration)
	return _tween
