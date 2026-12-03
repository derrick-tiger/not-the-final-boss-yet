extends Button

@onready var panel = $Panel
@onready var label : Label = $Panel/Label

var defense : DefenseData
var root : Node

func setup(set_to:DefenseData,rt):
	panel.visible = false
	defense = set_to
	root = rt
	icon = set_to.frames.get_frame_texture(&"activated", 0)

func _on_pressed() -> void:
	root.equip_defense(defense)

func _on_mouse_entered() -> void:
	panel.visible = true
	var _text : String = ""
	_text += "phys dmg: " + str(defense.p_damage)
	_text += "\nmag dmg: " + str(defense.m_damage)
	_text += "\ncost: " + str(defense.cost) + "G"
	label.text = _text

func _on_mouse_exited() -> void:
	panel.visible = false
