extends Node2D

var max_health : int
var health : int

var shield : int

var display : Node
var root : Node
var resource : CombatantResource
var animated : AnimatedSprite2D

var mana : int

signal finished_anim(atk:AttackResource,target:Node2D,attacker:Node)

@export var damage_popup : PackedScene

func setup(healthdisplay, combatant : CombatantResource, rt,animate):
	display = healthdisplay
	resource = combatant
	root = rt
	health = resource.max_health - resource.pretaken_damage
	display.setup(resource)
	max_health = resource.max_health
	animated = animate

func die():
	if is_instance_valid(display):
		display.queue_free()
	queue_free()

func attack_anim(atk_resource:AttackResource,targ:Node2D):
	if atk_resource.attack_type == 0:
		var original_pos = global_position
		var target_pos = original_pos.lerp(targ.position,0.8)
		var newtween : Tween = create_tween()
		newtween.set_trans(Tween.TRANS_CUBIC)
		newtween.tween_property(self,"global_position",target_pos,0.2)
		await newtween.finished
		if animated.sprite_frames.has_animation("attack"):
			animated.play("attack")
		finished_anim.emit(atk_resource,targ,self)
		await get_tree().create_timer(0.5).timeout
		animated.play("idle")
		newtween = create_tween()
		newtween.tween_property(self,"global_position",original_pos,0.2)
	else:
		if atk_resource.no_projectile == false:
			var new_projectile = Sprite2D.new()
			new_projectile.texture = atk_resource.projectile
			root.add_child(new_projectile)
			new_projectile.position = position + Vector2(0,-16)
			var newtween : Tween = create_tween()
			if animated.sprite_frames.has_animation("attack"):
				animated.play("attack")
			newtween.tween_property(new_projectile,"global_position",targ.position + Vector2(0,-16),0.2)
			await newtween.finished
			animated.play("idle")
			new_projectile.queue_free()
			finished_anim.emit(atk_resource,targ,self)
		else:
			await  get_tree().create_timer(0.1).timeout
			finished_anim.emit(atk_resource,targ,self)

var hit_sound = preload("res://Audio/8bithit.mp3")
var death_sound = preload("res://Audio/8bitdeathsound.mp3")

func take_damage(attack : AttackResource):
	if attack.attack_type == 2:
		var before = health
		health += attack.damage
		if health > max_health:
			health = max_health
		var final = health - before
		display.update_health(health)
		root.receive_heal_result(resource.combatant_name,final)
	else:
		var final_damage = 0
		final_damage += attack.damage
		final_damage += resource.atk
		if attack.attack_type == 0:
			final_damage -= resource.def
		else:
			final_damage -= resource.res
		if final_damage < 0:
			final_damage = 0
		if final_damage > 0:
			var camera := get_viewport().get_camera_2d()
			if camera != null and camera.has_method("shake"):
				camera.call("shake", 1.5, 0.18)
		var reduced = final_damage - shield
		shield = maxi(0, shield - final_damage)
		if reduced >= 0:	
			health -= reduced
		var popup = damage_popup.instantiate()
		add_child(popup)
		popup.position += Vector2(0,-32)
		popup.play(final_damage)
		display.update_health(health)
		display.update_shield(shield)
		var fatal = (health <= 0)
		if fatal:
			MusicManager.play_sound_effect(death_sound)
		else:
			MusicManager.play_sound_effect(hit_sound)
		root.receive_damage_result(attack.name, self, final_damage,fatal)
	if attack.fx_frames != null:
		var hit_effect : AnimatedSprite2D = AnimatedSprite2D.new()
		add_child(hit_effect)
		hit_effect.z_index = 3
		hit_effect.sprite_frames = attack.fx_frames
		hit_effect.play("default")
		hit_effect.position += Vector2(0,-32)
		await hit_effect.animation_finished
		hit_effect.queue_free()

func add_shield(amount : int):
	shield += amount
	display.update_shield(shield)

func heal(amount : int, start_next_turn:bool):
	var before : int = health
	health += amount
	if health > max_health:
		health = max_health
	var final_amount : int = health-before
	display.update_health(health)
	root.receive_heal_result(resource.combatant_name,final_amount,start_next_turn)

func restore_mana(amount : int):
	var before : int = mana
	mana += amount
	if mana > 5:
		mana = 5
	var final_amount : int = mana-before
	root.interface.update_mana()
	root.receive_mana_result(resource.combatant_name,final_amount)
