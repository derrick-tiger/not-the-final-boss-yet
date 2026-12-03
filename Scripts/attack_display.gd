extends Panel

@onready var label : Label = $Label

func setup(attack : AttackResource):
	var set_text : String = attack.name
	if attack.attack_type == 0:
		set_text += "\nphysical"
	elif attack.attack_type == 1:
		set_text += "\nmagic"
	else:
		set_text += "\nhealing"
	set_text += "\nbase dmg: " + str(attack.damage)
	set_text += "\nmana cost: " + str(attack.mana_cost)
	label.text = set_text
