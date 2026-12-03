extends CanvasLayer

@onready var DisplayLabel : = $Panel/DisplayLabel
@onready var Actions : = $Panel/Actions
@onready var Attack : = $Panel/Actions/Attack
@onready var AttacksFlow : = $Panel/Attacks
@onready var ReturnButton : = $Panel/Attacks/Return
@onready var Targets : = $Panel/Targets
@onready var CancelButton : = $Panel/Targets/Cancel
@onready var ResultLabel : = $Panel/ResultLabel
@onready var ContinueLabel : = $Panel/ContinueLabel
@onready var InventoryPanel : = $InventoryPanel
@onready var InventoryGrid : = $InventoryPanel/GridContainer
@onready var MainPanel : = $Panel
@onready var mana_label : Label = $Panel/ManaLabel
@onready var PartyPanel : = $PartyPanel
@onready var PartyVBox : = $PartyPanel/PartyVBox
@onready var AttackVBox : = $PartyPanel/AttackVBox
@onready var InfoLabel : = $InventoryPanel/InfoPanel/InfoLabel
@onready var pop = $Popup

@export var subaction_button : PackedScene
@export var target_button : PackedScene
@export var inventory_button : PackedScene
@export var member_display : PackedScene
@export var attack_display : PackedScene

var root : Node2D

var selected_attack : AttackResource

var awaiting_continue : bool
var selected_ally : Node2D

func update_mana():
	mana_label.text = "mana : " + str(root.all_combatants[root.turn_index].mana) + "/5"

func _ready() -> void:
	if PlayerData.encounter_ind == 0:
		pop.visible = true

func display_actions():
	mana_label.visible = true
	update_mana()
	Actions.visible = true
	DisplayLabel.text = "Select action"

func _on_attack_pressed() -> void:
	Actions.visible = false
	display_attacks()

func display_attacks():
	DisplayLabel.text = "Select attack"
	AttacksFlow.visible = true
	for i in selected_ally.resource.attacks:
		if i == null:
			return
		var new_button = subaction_button.instantiate()
		new_button.text = i.name
		new_button.setup_attack(i,self)
		AttacksFlow.add_child(new_button)
	AttacksFlow.move_child(ReturnButton,-1)

func display_targets(mode:bool):
	DisplayLabel.text = "Choose target"
	Targets.visible = true
	for i in root.enemies:
		var new_targetbutton = target_button.instantiate()
		Targets.add_child(new_targetbutton)
		new_targetbutton.setup_target(i, self, mode)
	Targets.move_child(CancelButton,-1)

func confirm_observation(target):
	clean_targets()
	ResultLabel.text = ""
	var resource : CombatantResource = target.resource
	var text =  resource.combatant_name + ", Lvl" + str(resource.level) + "; atk: " + str(resource.atk)
	text += ", def: " + str(resource.def) + ", res: " + str(resource.res)
	Targets.visible = false
	ResultLabel.visible = true
	var tween = type_text(ResultLabel,text)
	await tween.finished
	ContinueLabel.visible = true
	awaiting_continue = true
	ready_continue = false

func confirm_target(target):
	clean_targets()
	var mana = root.all_combatants[root.turn_index].mana
	if mana >= selected_attack.mana_cost:
		root.all_combatants[root.turn_index].mana = root.all_combatants[root.turn_index].mana - selected_attack.mana_cost
		root.process_attack(selected_attack,target,root.all_combatants[root.turn_index])
	else:
		display_actions()
		return
	Targets.visible = false

func receive_attack(attack : AttackResource):
	var combatant = root.all_combatants[root.turn_index]
	selected_attack = attack
	clean_attacks()
	AttacksFlow.visible = false
	display_targets(true)

func clean_attacks():
	AttacksFlow.visible = false
	for i in AttacksFlow.get_children():
		if i.name != "Return":
			i.queue_free()

func clean_targets():
	Targets.visible = false
	for i in Targets.get_children():
		if i.name != "Cancel":
			i.queue_free()

@export var chars_per_second: float = 30.0

var _tween: Tween

func type_text(label : Label, text: String) -> Tween:
	DisplayLabel.text = ""
	label.text = text
	label.visible_characters = 0
	
	if _tween and _tween.is_valid():
		_tween.kill()
	
	var total_chars := label.get_total_character_count()
	var duration = total_chars / max(chars_per_second, 0.01)
	
	_tween = create_tween()
	_tween.tween_property(label, "visible_characters", total_chars, duration)
	return _tween

func display_one():
	clean_targets()
	clean_attacks()
	ResultLabel.visible = true
	ContinueLabel.visible = false
	var tween = type_text(ResultLabel,root.display_queue[0])
	root.display_queue.pop_at(0)
	await tween.finished
	ContinueLabel.visible = true
	awaiting_continue = true

func _on_return_pressed() -> void:
	clean_attacks()
	clean_targets()
	AttacksFlow.visible = false
	display_actions()

func display_inventory():
	InventoryPanel.visible = true
	MainPanel.visible = false
	for i in PlayerData.inventory:
		var new_button = inventory_button.instantiate()
		new_button.setup(i,PlayerData.inventory[i],self)
		InventoryGrid.add_child(new_button)


func clean_inventory():
	for i in InventoryGrid.get_children():
		i.queue_free()
	InventoryPanel.visible = false
	MainPanel.visible = true

func confirm_item_use(data : ItemData):
	PlayerData.inventory[data] -= 1
	if PlayerData.inventory[data] <= 0:
		PlayerData.inventory.erase(data)
	root.process_item_use(data)
	Actions.visible = false
	clean_inventory()

var ready_continue : bool = true

func _unhandled_input(event: InputEvent) -> void:
	if awaiting_continue == false : return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			ResultLabel.visible = false
			ContinueLabel.visible = false
			if ready_continue:
				root.cont()
			else:
				ready_continue = true
				display_actions()
			awaiting_continue = false

func _on_cancel_pressed() -> void:
	clean_targets()
	display_actions()

func _on_item_pressed() -> void:
	display_inventory()

func _on_inventory_close_pressed() -> void:
	clean_inventory()

func _on_defend_pressed() -> void:
	root.request_shield()

func _on_observe_pressed() -> void:
	Actions.visible = false
	display_targets(false)

func display_party():
	PartyPanel.visible = true
	for i in root.allies:
		var new_display = member_display.instantiate()
		PartyVBox.add_child(new_display)
		new_display.setup(i)
	var attack_list : Array[AttackResource]
	for i in root.allies:
		for j in i.resource.attacks:
			if !attack_list.has(j):
				attack_list.append(j)
	for i in attack_list:
		var new_display = attack_display.instantiate()
		AttackVBox.add_child(new_display)
		new_display.setup(i)

func _on_party_button_pressed() -> void:
	MainPanel.visible = false
	if PartyPanel.visible == true:
		return
	display_party()
	
func _on_party_close_pressed() -> void:
	MainPanel.visible = true
	for i in PartyVBox.get_children():
		i.queue_free()
	for i in AttackVBox.get_children():
		i.queue_free()
	PartyPanel.visible = false

func update_info_panel(item : ItemData):
	var set_text : String  = ""
	if item.health_gain > 0:
		set_text += "restore " + str(item.health_gain) + " health "
	if item.mana_gain > 0:
		set_text += "restore " + str(item.mana_gain) + " mana"
	set_text += "\n(using this will not consume your turn)"
	InfoLabel.text = set_text

func _on_button_pressed() -> void:
	pop.visible = false

func _on_members_pressed() -> void:
	PartyVBox.visible = true
	AttackVBox.visible = false

func _on_attacks_pressed() -> void:
	PartyVBox.visible = false
	AttackVBox.visible = true
