extends Control

@onready var icon = $Icon
@onready var label : Label = $Label

func setup(target:Node2D):
	var container : = target.get_child(0)
	var sprite := container.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null:
		return
	var frames := sprite.sprite_frames
	if frames.has_animation(&"idle") and frames.get_frame_count(&"idle") > 0:
		icon.texture = frames.get_frame_texture(&"idle", 0)
	var resource : CombatantResource = target.resource
	var set_text : String
	set_text = "lvl " + str(resource.level) +" "+ resource.combatant_name +"\n"
	set_text += "atk: "+str(resource.atk) + ", def: " + str(resource.def) +", res: "+ str(resource.res) + "\n"
	set_text += "attacks: "
	var first : bool = true
	for i in resource.attacks:
		if first != true:
			set_text += ", "
		else:
			first = false
		set_text += str(i.name)
	label.text = set_text
