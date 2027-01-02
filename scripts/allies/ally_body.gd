class_name AllyBody
extends RefCounted
## Makes a man of Cusi's side out of the chanca warrior scene (F4 task 6): the player's
## faction, his own data and clothes, and none of the signs an enemy shows.

const HITBOX_PATH: NodePath = ^"Visual/Model/Armature/GeneralSkeleton/RightHandSocket/Mace/Hitbox"


## Before he enters the tree.
static func make(scene: PackedScene, data: EnemyData, look: CharacterLook) -> EnemyController:
	var ally := scene.instantiate() as EnemyController
	ally.data = data
	(ally.get_node(^"Perception") as PerceptionComponent).data = data
	(ally.get_node(^"Guard") as EnemyGuard).data = data
	var combat := ally.get_node(^"Combat") as EnemyCombat
	combat.data = data
	combat.telegraphs = []
	(ally.get_node(^"AttackTelegraph") as Node3D).visible = false
	(ally.get_node(^"Health") as HealthComponent).tuning = data.health
	(ally.get_node(^"Hurtbox") as Hurtbox).faction = HitRules.Faction.PLAYER
	(ally.get_node(HITBOX_PATH) as Hitbox).faction = HitRules.Faction.PLAYER
	# No "!" over the player's side.
	(ally.get_node(^"AlertMarker") as Node3D).visible = false
	ally.alert_marker = null
	# The warrior scene dresses as a Chanka when it enters the tree: give it this look instead.
	if look != null:
		(ally.get_node(^"Outfit") as CharacterOutfit).look = look
	ally.director = null
	return ally


## Once he is in the tree: not a lock-on target (its own _ready sets the layer), and he and
## `player` walk through each other, so he never shuts Cusi in on a narrow path.
static func settle(ally: EnemyController, player: PlayerController) -> void:
	(ally.get_node(^"LockOnTarget") as Area3D).collision_layer = 0
	ally.add_collision_exception_with(player)
	player.add_collision_exception_with(ally)
