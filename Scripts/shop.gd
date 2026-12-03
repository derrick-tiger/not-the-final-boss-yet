extends CanvasLayer

@onready var Vbox : = $Panel2/ScrollContainer/VBoxContainer

@export var shop_control : PackedScene

var root : Node

func setup(rt):
	root = rt
	for i in PlayerData.shop_items:
		var new_control = shop_control.instantiate()
		Vbox.add_child(new_control)
		new_control.setup(i,root)


func _on_inventory_close_pressed() -> void:
	visible = false
