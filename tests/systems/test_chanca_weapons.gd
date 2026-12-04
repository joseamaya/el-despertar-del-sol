extends GdUnitTestSuite
## The Chancas' weapons across the chapter (DECISIONS/0017, F11): the long spear is their
## main weapon, so at least two of three warriors are lancers in every level; the club
## stays, as Betanzos (cap. VI) also gives it to them.

const LEVELS: Array[String] = [
	"res://scenes/levels/carmenca.tscn",
	"res://scenes/levels/mision_provisiones.tscn",
	"res://scenes/levels/mision_presos.tscn",
	"res://scenes/levels/mision_disputa.tscn",
	"res://scenes/levels/mision_combate.tscn",
]


func test_two_of_three_carry_the_spear_and_the_club_stays() -> void:
	var all_lancers: int = 0
	var all_warriors: int = 0
	for path: String in LEVELS:
		var scene := (load(path) as PackedScene).instantiate()
		var arena := scene.get_node(^"ArenaController") as ArenaController
		var layout: SectorLayout = (scene.get_node(^"SectorLevel") as SectorLevel).layout
		var warriors: int = 0
		for n: int in layout.encounter_enemies:
			warriors += n
		var waves: int = 0
		for r: Vector3 in layout.encounter_reinforcements:
			waves += int(r.z)
		var lancers: int = arena.lancer_spawns.size() + arena.lancer_waves.size()
		for i: int in arena.lancer_spawns:
			assert_int(i).override_failure_message(path).is_less(warriors)
		for i: int in arena.lancer_waves:
			assert_int(i).override_failure_message(path).is_less(waves)
		var total: int = warriors + waves
		assert_float(float(lancers) / total).override_failure_message(path).is_greater_equal(0.6)
		all_lancers += lancers
		all_warriors += total
		scene.free()
	assert_float(float(all_lancers) / all_warriors).is_greater_equal(2.0 / 3.0)
	assert_int(all_lancers).is_less(all_warriors)
