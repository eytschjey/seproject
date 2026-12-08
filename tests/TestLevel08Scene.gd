extends SceneTree

const Logic = preload("res://scripts/logic/ZebraPuzzleLogic.gd")
const ProgressStore = preload("res://scripts/logic/ProgressStore.gd")
const Runner = preload("res://tests/TestRunner.gd")
const TEST_SAVE_PATH := "user://test_level08_zebra.cfg"

func _init() -> void:
	var t = Runner.new("TestLevel08Scene (Zebra Puzzle UI & Completion)")
	_cleanup_save()
	var scene = load("res://scenes/levels/Level08_ZebraPuzzle.tscn").instantiate()
	scene.progress_save_path = TEST_SAVE_PATH
	root.add_child(scene)
	current_scene = scene
	await process_frame
	t.check(scene.logic != null, "Level creates its headless logic model")
	t.check(scene.choices.size() == 25, "Grid creates five categories for each of five houses")
	t.check(scene.get_node("House5") != null, "3D room displays all five houses")
	t.check(scene.logic.CLUES.size() == 14, "Clue panel presents all 14 canonical statements")
	t.check(not scene.submit_answer(), "Incomplete player grid is rejected")
	var solution: Dictionary = Logic.solve_all()[0]
	scene.assign_answer(solution)
	t.check(scene.submit_answer(), "Submitting all correct deductions solves the level")
	var stored = ProgressStore.new(TEST_SAVE_PATH)
	t.check(stored.is_completed("level08"), "Victory persists Level 8 completion")
	t.check(scene.solved_banner.visible, "Victory banner identifies the zebra owner")
	scene.queue_free()
	await process_frame
	_cleanup_save()
	t.finish(self)

func _cleanup_save() -> void:
	var path: String = ProjectSettings.globalize_path(TEST_SAVE_PATH)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
