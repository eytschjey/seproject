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
	t.check(get_nodes_in_group("level08_garden_scenery").size() == 33, "Garden scene includes path, side fences, trees, bushes, and flowers")
	var residents: Array[Node] = get_nodes_in_group("level08_resident_models")
	var cube_pets: Array[Node] = get_nodes_in_group("level08_cube_pet_models")
	var residents_have_textures := true
	for resident in residents:
		residents_have_textures = residents_have_textures and _has_albedo_texture(resident)
	var pets_have_textures := true
	for pet_model in cube_pets:
		pets_have_textures = pets_have_textures and _has_albedo_texture(pet_model)
	t.check(residents.size() == 5 and residents_have_textures, "Five distinct textured Kenney blocky resident models are present")
	t.check(cube_pets.size() == 10 and pets_have_textures, "Textured Cube Pets dog and fox models are present in every house")
	t.check(scene.click_targets.size() == 25, "Five model categories in each of five houses have click targets")
	var target_counts: Dictionary = {}
	for target in scene.click_targets:
		var category: String = str(target.get_meta("zebra_category"))
		target_counts[category] = int(target_counts.get(category, 0)) + 1
	t.check(target_counts.size() == 5 and target_counts["Color"] == 5 and target_counts["Nationality"] == 5 and target_counts["Pet"] == 5 and target_counts["Drink"] == 5 and target_counts["Cigarette"] == 5, "Each clue category is attached to one clickable 3D model in every house")
	t.check(scene.get_node("House5/Person/BlockyResident") != null and scene.get_node("House5/Pet") != null, "Each house displays a blocky resident and pet model")
	t.check(is_equal_approx(scene.get_node("House1/Person/BlockyResident").scale.x, 0.62) and is_equal_approx(scene.pet_variants[0]["Dog"].get_node("CubePetModel").scale.x, 0.5), "Resident and pet models stay proportionate to the house greyboxes")
	t.check(scene.logic.CLUES.size() == 14, "Clue panel presents all 14 canonical statements")
	scene.clues_button.pressed.emit()
	t.check(scene.clue_panel.visible and scene.clues_button.text == "Hide Clues", "Clue panel opens from the HUD button")
	scene.clues_button.pressed.emit()
	scene.open_selection_for("Color", 0, Vector2(700, 300))
	t.check(scene.popup_panel.visible and scene.popup_title.text == "House 1 · Color", "Clicking a model opens a category-specific choice popup")
	scene.popup_items.get_child(1).pressed.emit()
	t.check(scene.logic.assignments["Color"][0] == "Red" and scene.house_labels[0].text.contains("Red"), "Choosing Red assigns and recolors the selected house")
	await physics_frame
	var pet_target: Area3D = scene.click_targets[6]
	var pet_screen_position: Vector2 = scene.camera.unproject_position(pet_target.global_position)
	var pet_clicked: bool = scene.handle_world_click(pet_screen_position)
	t.check(pet_clicked and scene.selected_category == "Pet" and scene.selected_house == 1, "Camera ray picking opens the popup for the clicked 3D pet")
	t.check(not scene.submit_answer(), "Incomplete player grid is rejected")
	var solution: Dictionary = Logic.solve_all()[0]
	scene.assign_answer(solution)
	var dog_house_index: int = solution["Pet"].find("Dog")
	var fox_house_index: int = solution["Pet"].find("Fox")
	t.check(scene.pet_variants[dog_house_index]["Dog"].visible, "Dog deduction displays the Cube Pets dog model")
	t.check(scene.pet_variants[fox_house_index]["Fox"].visible, "Fox deduction displays the Cube Pets fox model")
	t.check(scene.pet_variants[4]["Zebra"].visible, "Assigning Zebra displays the zebra greybox beside House 5")
	t.check(scene.flag_stripes[4][2].albedo_color == scene.NATIONALITY_FLAGS["Japanese"][2], "Japanese assignment updates the resident's flag shirt")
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

func _has_albedo_texture(node: Node) -> bool:
	if node is MeshInstance3D and node.mesh != null:
		var mesh_instance := node as MeshInstance3D
		for surface_index in mesh_instance.mesh.get_surface_count():
			var material := mesh_instance.get_active_material(surface_index)
			if material is StandardMaterial3D and material.albedo_texture != null:
				return true
	for child in node.get_children():
		if _has_albedo_texture(child):
			return true
	return false
