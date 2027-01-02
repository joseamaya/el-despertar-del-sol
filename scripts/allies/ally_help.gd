class_name AllyHelp
extends RefCounted
## Who helps Cusi with his own chanca (F15, DECISIONS/0034): of the men without one, the
## nearest to it, up to a number; whoever is already helping keeps on. The chanca keeps
## going for Cusi.

var helpers: Array[EnemyController] = []


## Sends the helpers among `idle` at `prey` and calls the others off. Null: nobody helps.
func update(idle: Array[EnemyController], prey: EnemyController, most: int) -> void:
	helpers = helpers.filter(func(a: EnemyController) -> bool: return prey != null and idle.has(a))
	if prey != null and helpers.size() < most:
		var at: Vector3 = prey.global_position
		idle.sort_custom(
			func(a: EnemyController, b: EnemyController) -> bool:
				return a.distance_to(at) < b.distance_to(at)
		)
		for ally: EnemyController in idle:
			if helpers.size() < most and not helpers.has(ally):
				helpers.append(ally)
	for ally: EnemyController in idle:
		var target: EnemyController = prey if helpers.has(ally) else null
		if ally.perception.target == target:
			continue
		ally.perception.target = target
		if target != null:
			ally.perception.alert_to(target.global_position)
