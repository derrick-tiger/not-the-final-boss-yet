extends Panel

@onready var label = $Label
@onready var icon = $Icon

var data : ItemData

var root : Node

func setup(item: ItemData, rt):
	var set_to = item.name
	root = rt
	if item.mana_gain > 0:
		set_to += "\nmana regen: " + str(item.mana_gain)
	if item.health_gain > 0:
		set_to += "\nhealth regen: " + str(item.health_gain)
	set_to += "\ncost: " + str(item.cost) +"G; "
	var owned = 0
	if PlayerData.inventory.has(item) == true:
		owned = PlayerData.inventory[item]
	set_to += "owned: " + str(owned) + "x"
	label.text = set_to
	icon.texture = item.image
	data = item

func update_text(item):
	var set_to = item.name
	if item.mana_gain > 0:
		set_to += "\nmana regen: " + str(item.mana_gain)
	if item.health_gain > 0:
		set_to += "\nhealth regen: " + str(item.health_gain)
	set_to += "\ncost: " + str(item.cost) +"G; "
	var owned = 0
	if PlayerData.inventory.has(item) == true:
		owned = PlayerData.inventory[item]
	set_to += "owned: " + str(owned) + "x"
	label.text = set_to

var buy = preload("res://Audio/buy.mp3")

func _on_button_pressed() -> void:
	if PlayerData.spend_gold(data.cost):
		MusicManager.play_sound_effect(buy)
		if PlayerData.inventory.has(data):
			PlayerData.inventory[data] += 1
		else:
			PlayerData.inventory[data] = 1
		root.update_gold()
		update_text(data)
		
