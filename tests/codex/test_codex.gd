extends GdUnitTestSuite
## Unit: Codex unlocks each entry of its book once, tells when it does, and lists the
## unlocked ones in book order. The game's book has unique ids and translated texts.

const BOOK: String = "res://resources/codex/codex_book.tres"
const CARMENCA_RITE: String = "res://resources/tuning/huaca_rite.tres"
const CSV: String = "res://localization/ui.csv"

var _codex: Codex


func before_test() -> void:
	_codex = auto_free(Codex.new()) as Codex
	_codex.book = _book([&"a", &"b", &"c"])
	add_child(_codex)


func _book(ids: Array[StringName]) -> CodexBook:
	var book := CodexBook.new()
	for id: StringName in ids:
		var entry := CodexEntry.new()
		entry.id = id
		entry.title = id
		book.entries.append(entry)
	return book


func test_unlocks_once_and_tells() -> void:
	var told: Array[StringName] = []
	_codex.entry_unlocked.connect(func(e: CodexEntry) -> void: told.append(e.id))
	assert_bool(_codex.is_unlocked(&"b")).is_false()
	assert_bool(_codex.unlock(&"b")).is_true()
	assert_bool(_codex.unlock(&"b")).is_false()
	assert_bool(_codex.is_unlocked(&"b")).is_true()
	assert_array(told).is_equal([&"b"])


func test_lists_unlocked_in_book_order() -> void:
	assert_array(_codex.unlocked_entries()).is_empty()
	_codex.unlock(&"c")
	_codex.unlock(&"a")
	var ids: Array[StringName] = []
	for entry: CodexEntry in _codex.unlocked_entries():
		ids.append(entry.id)
	assert_array(ids).is_equal([&"a", &"c"])


func test_game_book_ids_are_unique_and_texts_translated() -> void:
	var keys: Dictionary = {}
	var file := FileAccess.open(CSV, FileAccess.READ)
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() >= 3:
			keys[row[0]] = row[1] != "" and row[2] != ""
	var book := load(BOOK) as CodexBook
	assert_array(book.entries).is_not_empty()
	var seen: Dictionary = {}
	for entry: CodexEntry in book.entries:
		assert_bool(seen.has(entry.id)).override_failure_message(String(entry.id)).is_false()
		seen[entry.id] = true
		assert_object(book.find(entry.id)).is_same(entry)
		for key: StringName in [entry.title, entry.body, entry.tag_key()]:
			assert_bool(keys.get(String(key), false)).override_failure_message(key).is_true()
		for key: StringName in [entry.source, entry.note]:
			if key != &"":
				assert_bool(keys.get(String(key), false)).override_failure_message(key).is_true()
	assert_object(book.find(&"nope")).is_null()


func test_huaca_rite_unlocks_a_book_entry() -> void:
	var tuning := load(CARMENCA_RITE) as HuacaRiteTuning
	assert_object((load(BOOK) as CodexBook).find(tuning.codex_entry)).is_not_null()


## F11 task 5: one entry for each thing done, unlocked as it is done. Each mission's
## sequence and the war stone name an entry of the book, and no entry is named twice.
func test_each_mission_and_the_war_stone_unlock_their_entry() -> void:
	var book := load(BOOK) as CodexBook
	assert_int(book.entries.size()).is_equal(8)
	var named: Array[StringName] = []
	for path: String in [
		"res://resources/slice/carmenca_slice.tres",
		"res://resources/slice/mision_provisiones.tres",
		"res://resources/slice/mision_presos.tres",
		"res://resources/slice/mision_disputa.tres",
		"res://resources/slice/mision_combate.tres",
		"res://resources/slice/susurpuquio.tres",
	]:
		var ids: Array[StringName] = []
		for step: SliceStep in (load(path) as SliceSequence).steps:
			if step.codex_entry != &"":
				ids.append(step.codex_entry)
				# A step every playthrough reaches: no condition on it.
				assert_str(String(step.only_if)).override_failure_message(path).is_empty()
				assert_str(String(step.unless)).override_failure_message(path).is_empty()
		assert_int(ids.size()).override_failure_message(path).is_equal(1)
		assert_object(book.find(ids[0])).override_failure_message(path).is_not_null()
		named.append(ids[0])
	var stone := load("res://resources/tuning/huaca_piedra_guerra.tres") as HuacaRiteTuning
	named.append(stone.codex_entry)
	named.append((load(CARMENCA_RITE) as HuacaRiteTuning).codex_entry)
	for entry: CodexEntry in book.entries:
		assert_int(named.count(entry.id)).override_failure_message(entry.id).is_equal(1)


## The level unlocks the entry of a step as the step completes (LevelEntry).
func test_a_completed_step_unlocks_its_entry() -> void:
	var runner := scene_runner("res://scenes/levels/mision_provisiones.tscn")
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await runner.simulate_frames(3)
	var codex := runner.find_child("Codex") as Codex
	var step := SliceStep.new()
	step.codex_entry = &"depositos"
	(runner.find_child("SliceDirector") as SliceDirector).step_completed.emit(step)
	assert_bool(codex.is_unlocked(&"depositos")).is_true()
