extends Control

@onready var name_label : = $Name
@onready var description_label : = $Description
@onready var image : = $Image
@onready var outline : = $Outline
@onready var button : = $Button

var assigned_data : CardData

var active : bool = true

signal selected(data:CardData,node)

func setup_card(data : CardData):
	image.texture = data.card_image
	name_label.text = data.card_name
	var set_text : String = ""
	if data.slime != null:
		set_text += "evolve into " + data.slime.combatant_name
	if data.atk_bonus > 0:
		set_text += ", gain " + str(data.atk_bonus) + " ATK"
	if data.def_bonus > 0:
		set_text += ", gain " + str(data.def_bonus) + " DEF"
	if data.res_bonus > 0:
		set_text += ", gain " + str(data.res_bonus) + " RES"
	if data.ally_list.is_empty() == false:
		set_text += ", gain ally " + str(data.ally_list[0].combatant_name) + " (" + str(len(data.ally_list)) + ")"
	if data.moves.is_empty() == false:
		for i in data.moves:
			set_text += ", learn " + str(i.name) 
	description_label.text = set_text
	assigned_data = data

func _on_button_pressed() -> void:
	active = false
	button.visible = false
	outline.visible = false
	selected.emit(assigned_data,self)
