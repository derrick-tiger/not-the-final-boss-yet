extends Resource
class_name AttackResource

@export var name : String
@export var damage : int
@export var mana_cost : int
enum type {MELEE, MAGIC, HEALING}
@export var attack_type : type
@export var fx_frames : SpriteFrames
@export var projectile : Texture2D
@export var no_projectile : bool
