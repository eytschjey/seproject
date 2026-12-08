extends Node3D

## Level 08: inspect and assign each clue category by clicking its 3D greybox model.

const Logic = preload("res://scripts/logic/ZebraPuzzleLogic.gd")
const ProgressStore = preload("res://scripts/logic/ProgressStore.gd")
const PATH_SCENE = preload("res://scenes/props/NaturePath.tscn")
const FENCE_SCENE = preload("res://scenes/props/NatureFence.tscn")
const TREE_SCENE = preload("res://scenes/props/NatureOak.tscn")
const BUSH_SCENE = preload("res://scenes/props/NatureBush.tscn")
const RED_FLOWER_SCENE = preload("res://scenes/props/NatureRedFlower.tscn")
const YELLOW_FLOWER_SCENE = preload("res://scenes/props/NatureYellowFlower.tscn")
const CHARACTER_SCENES: Array[PackedScene] = [
	preload("res://scenes/props/BlockyResidentA.tscn"),
	preload("res://scenes/props/BlockyResidentC.tscn"),
	preload("res://scenes/props/BlockyResidentE.tscn"),
	preload("res://scenes/props/BlockyResidentI.tscn"),
	preload("res://scenes/props/BlockyResidentK.tscn"),
]
const DOG_PET_SCENE = preload("res://scenes/props/CubePetDog.tscn")
const FOX_PET_SCENE = preload("res://scenes/props/CubePetFox.tscn")

const HOUSE_SPACING := 3.7
const HOUSE_COLORS := {
	"Red": Color(0.72, 0.22, 0.19),
	"Green": Color(0.24, 0.52, 0.30),
	"Ivory": Color(0.82, 0.78, 0.65),
	"Yellow": Color(0.82, 0.68, 0.25),
	"Blue": Color(0.28, 0.44, 0.68),
}
const NATIONALITY_FLAGS := {
	"Englishman": [Color(0.12, 0.19, 0.43), Color(0.92, 0.91, 0.85), Color(0.72, 0.18, 0.20)],
	"Spaniard": [Color(0.68, 0.17, 0.16), Color(0.93, 0.74, 0.25), Color(0.68, 0.17, 0.16)],
	"Ukrainian": [Color(0.24, 0.47, 0.76), Color(0.91, 0.77, 0.28), Color(0.24, 0.47, 0.76)],
	"Norwegian": [Color(0.73, 0.17, 0.20), Color(0.92, 0.91, 0.85), Color(0.19, 0.31, 0.56)],
	"Japanese": [Color(0.93, 0.92, 0.87), Color(0.93, 0.92, 0.87), Color(0.75, 0.18, 0.20)],
}
const PET_COLORS := {
	"Dog": Color(0.62, 0.43, 0.25),
	"Snails": Color(0.52, 0.59, 0.35),
	"Horse": Color(0.39, 0.27, 0.20),
	"Fox": Color(0.79, 0.36, 0.15),
	"Zebra": Color(0.85, 0.84, 0.77),
}
const DRINK_COLORS := {
	"Coffee": Color(0.28, 0.15, 0.08),
	"Tea": Color(0.55, 0.30, 0.12),
	"Milk": Color(0.88, 0.86, 0.75),
	"Orange juice": Color(0.92, 0.43, 0.10),
	"Water": Color(0.24, 0.62, 0.77),
}
const BRAND_COLORS := {
	"Old Gold": Color(0.71, 0.56, 0.25),
	"Kools": Color(0.26, 0.48, 0.64),
	"Chesterfields": Color(0.53, 0.27, 0.22),
	"Lucky Strike": Color(0.67, 0.22, 0.20),
	"Parliaments": Color(0.34, 0.37, 0.44),
}

var logic: RefCounted
var status_label: Label
var submit_button: Button
var solved_banner: Label
var clues_button: Button
var clue_panel: PanelContainer
var popup_panel: PanelContainer
var popup_items: VBoxContainer
var popup_title: Label
var camera: Camera3D
var progress_save_path: String = ProgressStore.DEFAULT_SAVE_PATH

var click_targets: Array[Area3D] = []
var selected_category := ""
var selected_house := -1
var house_materials: Array[StandardMaterial3D] = []
var house_labels: Array[Label3D] = []
var shirt_materials: Array[StandardMaterial3D] = []
var flag_stripes: Array[Array] = []
var person_labels: Array[Label3D] = []
var pet_variants: Array[Dictionary] = []
var pet_labels: Array[Label3D] = []
var drink_materials: Array[StandardMaterial3D] = []
var drink_labels: Array[Label3D] = []
var brand_labels: Array[Label3D] = []
var brand_materials: Array[StandardMaterial3D] = []

func _ready() -> void:
	_build_houses()
	_build_ui()
	logic = Logic.new()
	logic.state_changed.connect(_on_state_changed)
	logic.puzzle_failed.connect(_on_puzzle_failed)
	logic.puzzle_solved.connect(_on_puzzle_solved)
	_on_state_changed(logic.get_assignments())
	BackToMenuButton.attach($CanvasLayer/Root, Color(0.52, 0.48, 0.35, 0.72))

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if handle_world_click(get_viewport().get_mouse_position()):
		get_viewport().set_input_as_handled()

func handle_world_click(mouse_position: Vector2) -> bool:
	var origin := camera.project_ray_origin(mouse_position)
	var direction := camera.project_ray_normal(mouse_position)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 100.0)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		hide_choice_popup()
		return false
	var collider: Object = hit.get("collider")
	if collider is Area3D and collider.has_meta("zebra_category"):
		open_selection_for(str(collider.get_meta("zebra_category")), int(collider.get_meta("zebra_house")), mouse_position)
		return true
	else:
		hide_choice_popup()
	return false

func _build_houses() -> void:
	var ground := CSGBox3D.new()
	ground.name = "GardenPlatform"
	ground.size = Vector3(20.0, 0.3, 8.0)
	ground.position = Vector3(0, -0.15, 1.1)
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.22, 0.27, 0.22)
	ground.material = ground_mat
	add_child(ground)
	_build_garden_scenery()
	for house_index in Logic.HOUSE_COUNT:
		var house := Node3D.new()
		house.name = "House%d" % (house_index + 1)
		house.position = Vector3((house_index - 2) * HOUSE_SPACING, 0, 0)
		add_child(house)
		_build_house_model(house, house_index)
		_build_person(house, house_index)
		_build_pet(house, house_index)
		_build_drink(house, house_index)
		_build_cigarette(house, house_index)
		_add_pick_target(house, "Color", house_index, Vector3(0, 0.9, 0.67), Vector3(2.35, 1.9, 1.0))
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -28, 0)
	light.light_energy = 1.25
	add_child(light)
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.52, 0.62)
	environment.ambient_light_energy = 0.55
	world.environment = environment
	add_child(world)
	camera = Camera3D.new()
	camera.position = Vector3(0, 6.8, 16.0)
	camera.fov = 50
	add_child(camera)
	camera.look_at(Vector3(0, 0.5, 0.8), Vector3.UP)
	camera.current = true

func _build_garden_scenery() -> void:
	# A tiled path gives the row a clear garden setting while leaving the puzzle
	# models and their raycast targets unobstructed.
	for tile_index in 19:
		var path_tile := PATH_SCENE.instantiate() as Node3D
		path_tile.position = Vector3(-9.0 + float(tile_index), 0.02, 3.25)
		path_tile.add_to_group("level08_garden_scenery")
		add_child(path_tile)
	for fence_side in [-1.0, 1.0]:
		for fence_index in 3:
			var fence := FENCE_SCENE.instantiate() as Node3D
			fence.position = Vector3(fence_side * 9.0, 0.02, -1.0 + float(fence_index))
			fence.rotation.y = PI / 2.0
			fence.add_to_group("level08_garden_scenery")
			add_child(fence)
	for tree_data in [
		{"position": Vector3(-9.6, 0.0, -0.8), "scale": 1.6},
		{"position": Vector3(9.6, 0.0, -0.8), "scale": 1.6},
	]:
		var tree := TREE_SCENE.instantiate() as Node3D
		tree.position = tree_data["position"]
		tree.scale = Vector3.ONE * float(tree_data["scale"])
		tree.add_to_group("level08_garden_scenery")
		add_child(tree)
	for decoration in [
		{"scene": BUSH_SCENE, "position": Vector3(-8.8, 0.0, 2.3), "scale": 1.8},
		{"scene": BUSH_SCENE, "position": Vector3(8.8, 0.0, 2.3), "scale": 1.8},
		{"scene": RED_FLOWER_SCENE, "position": Vector3(-8.2, 0.0, 3.2), "scale": 1.8},
		{"scene": YELLOW_FLOWER_SCENE, "position": Vector3(-7.7, 0.0, 2.4), "scale": 1.8},
		{"scene": YELLOW_FLOWER_SCENE, "position": Vector3(7.7, 0.0, 2.4), "scale": 1.8},
		{"scene": RED_FLOWER_SCENE, "position": Vector3(8.2, 0.0, 3.2), "scale": 1.8},
	]:
		var prop := (decoration["scene"] as PackedScene).instantiate() as Node3D
		prop.position = decoration["position"]
		prop.scale = Vector3.ONE * float(decoration["scale"])
		prop.add_to_group("level08_garden_scenery")
		add_child(prop)

func _build_house_model(house: Node3D, house_index: int) -> void:
	var body := CSGBox3D.new()
	body.name = "HouseBody"
	body.size = Vector3(2.15, 1.65, 1.45)
	body.position.y = 0.9
	var wall := StandardMaterial3D.new()
	wall.albedo_color = Color(0.52, 0.46, 0.35)
	body.material = wall
	house.add_child(body)
	house_materials.append(wall)
	var roof := CSGBox3D.new()
	roof.size = Vector3(2.45, 0.65, 1.7)
	roof.position.y = 2.08
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.28, 0.21, 0.17)
	roof.material = roof_mat
	house.add_child(roof)
	var label := _world_label("HOUSE %d · COLOR?" % (house_index + 1), Vector3(0, 2.85, 0), 30)
	house.add_child(label)
	house_labels.append(label)

func _build_person(house: Node3D, house_index: int) -> void:
	var person := Node3D.new()
	person.name = "Person"
	person.position = Vector3(-0.38, 0, 1.3)
	house.add_child(person)
	var character := CHARACTER_SCENES[house_index].instantiate() as Node3D
	character.name = "BlockyResident"
	character.scale = Vector3.ONE * 0.62
	character.add_to_group("level08_resident_models")
	person.add_child(character)
	var stripes: Array = []
	for stripe_index in 3:
		var stripe := CSGBox3D.new()
		stripe.size = Vector3(0.42, 0.09, 0.035)
		stripe.position = Vector3(0, 0.72 - stripe_index * 0.12, 0.22)
		var stripe_mat := StandardMaterial3D.new()
		stripe_mat.albedo_color = Color(0.37, 0.38, 0.39)
		stripe.material = stripe_mat
		person.add_child(stripe)
		stripes.append(stripe_mat)
	flag_stripes.append(stripes)
	var label := _world_label("RESIDENT?", Vector3(0, 1.38, 0.15), 22)
	person.add_child(label)
	person_labels.append(label)
	_add_pick_target(person, "Nationality", house_index, Vector3(0, 0.77, 0), Vector3(0.9, 1.75, 0.8))

func _build_pet(house: Node3D, house_index: int) -> void:
	var pet_root := Node3D.new()
	pet_root.name = "Pet"
	pet_root.position = Vector3(0.38, 0, 1.3)
	house.add_child(pet_root)
	var variants: Dictionary = {}
	for pet_name in Logic.VALUES["Pet"]:
		var variant := _create_pet_variant(pet_root, pet_name)
		variants[pet_name] = variant
	pet_variants.append(variants)
	var label := _world_label("PET?", Vector3(0, 1.45, 0), 22)
	pet_root.add_child(label)
	pet_labels.append(label)
	_add_pick_target(pet_root, "Pet", house_index, Vector3(0, 0.62, 0), Vector3(1.0, 1.3, 1.0))

func _create_pet_variant(parent: Node3D, pet_name: String) -> Node3D:
	var root := Node3D.new()
	root.name = pet_name
	parent.add_child(root)
	if pet_name == "Dog" or pet_name == "Fox":
		var pet_scene: PackedScene = DOG_PET_SCENE if pet_name == "Dog" else FOX_PET_SCENE
		var pet_model := pet_scene.instantiate() as Node3D
		pet_model.name = "CubePetModel"
		pet_model.scale = Vector3.ONE * 0.5
		pet_model.position.y = 0.03
		pet_model.add_to_group("level08_cube_pet_models")
		root.add_child(pet_model)
		return root
	var mat := StandardMaterial3D.new()
	mat.albedo_color = PET_COLORS[pet_name]
	mat.roughness = 0.88
	if pet_name == "Snails":
		var foot := CSGSphere3D.new()
		foot.radius = 0.27
		foot.scale = Vector3(1.5, 0.55, 0.8)
		foot.position.y = 0.24
		foot.material = mat
		root.add_child(foot)
		var shell := CSGSphere3D.new()
		shell.radius = 0.27
		shell.position = Vector3(0, 0.48, 0)
		var shell_mat := StandardMaterial3D.new()
		shell_mat.albedo_color = Color(0.48, 0.27, 0.13)
		shell.material = shell_mat
		root.add_child(shell)
		return root
	var body := CSGSphere3D.new()
	body.radius = 0.29 if pet_name == "Dog" else 0.34
	body.scale = Vector3(1.45, 0.78, 0.75)
	body.position = Vector3(0, 0.52, 0)
	body.material = mat
	root.add_child(body)
	var head := CSGSphere3D.new()
	head.radius = 0.2
	head.position = Vector3(0.38, 0.78, 0)
	head.material = mat
	root.add_child(head)
	for leg_x in [-0.23, 0.23]:
		for leg_z in [-0.18, 0.18]:
			var leg := CSGCylinder3D.new()
			leg.radius = 0.055
			leg.height = 0.42
			leg.position = Vector3(leg_x, 0.22, leg_z)
			leg.material = mat
			root.add_child(leg)
	if pet_name == "Zebra":
		for stripe_x in [-0.18, 0.0, 0.18]:
			var stripe := CSGBox3D.new()
			stripe.size = Vector3(0.065, 0.34, 0.38)
			stripe.position = Vector3(stripe_x, 0.54, 0.02)
			var black := StandardMaterial3D.new()
			black.albedo_color = Color(0.12, 0.13, 0.14)
			stripe.material = black
			root.add_child(stripe)
	if pet_name == "Fox":
		var tail := CSGSphere3D.new()
		tail.radius = 0.19
		tail.position = Vector3(-0.48, 0.62, 0)
		tail.material = mat
		root.add_child(tail)
	return root

func _build_drink(house: Node3D, house_index: int) -> void:
	var drink_root := Node3D.new()
	drink_root.name = "Drink"
	drink_root.position = Vector3(-1.12, 0, 2.25)
	house.add_child(drink_root)
	var cup := CSGCylinder3D.new()
	cup.radius = 0.19
	cup.height = 0.38
	cup.position.y = 0.3
	var cup_mat := StandardMaterial3D.new()
	cup_mat.albedo_color = Color(0.71, 0.68, 0.59)
	cup_mat.metallic = 0.15
	cup.material = cup_mat
	drink_root.add_child(cup)
	var liquid := CSGCylinder3D.new()
	liquid.radius = 0.145
	liquid.height = 0.06
	liquid.position.y = 0.49
	var liquid_mat := StandardMaterial3D.new()
	liquid_mat.albedo_color = Color(0.38, 0.29, 0.21)
	liquid.material = liquid_mat
	drink_root.add_child(liquid)
	drink_materials.append(liquid_mat)
	var label := _world_label("DRINK?", Vector3(0, 0.78, 0), 20)
	drink_root.add_child(label)
	drink_labels.append(label)
	_add_pick_target(drink_root, "Drink", house_index, Vector3(0, 0.38, 0), Vector3(0.75, 0.9, 0.75))

func _build_cigarette(house: Node3D, house_index: int) -> void:
	var brand_root := Node3D.new()
	brand_root.name = "CigaretteBrand"
	brand_root.position = Vector3(1.13, 0, 1.5)
	house.add_child(brand_root)
	var pack := CSGBox3D.new()
	pack.size = Vector3(0.34, 0.48, 0.2)
	pack.position.y = 0.27
	var pack_mat := StandardMaterial3D.new()
	pack_mat.albedo_color = Color(0.64, 0.60, 0.49)
	pack.material = pack_mat
	brand_materials.append(pack_mat)
	brand_root.add_child(pack)
	var cigarette := CSGCylinder3D.new()
	cigarette.radius = 0.045
	cigarette.height = 0.42
	cigarette.rotation_degrees.z = 90
	cigarette.position = Vector3(0.08, 0.56, 0.02)
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.86, 0.82, 0.67)
	cigarette.material = paper
	brand_root.add_child(cigarette)
	var label := _world_label("BRAND?", Vector3(0, 0.86, 0), 20)
	brand_root.add_child(label)
	brand_labels.append(label)
	_add_pick_target(brand_root, "Cigarette", house_index, Vector3(0, 0.45, 0), Vector3(0.8, 1.0, 0.7))

func _add_pick_target(parent: Node3D, category: String, house_index: int, local_position: Vector3, box_size: Vector3) -> Area3D:
	var area := Area3D.new()
	area.name = "Pick" + category.replace(" ", "")
	area.position = local_position
	area.set_meta("zebra_category", category)
	area.set_meta("zebra_house", house_index)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	collision.shape = shape
	area.add_child(collision)
	parent.add_child(area)
	click_targets.append(area)
	return area

func _world_label(text: String, local_position: Vector3, font_size: int) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = font_size
	label.pixel_size = 0.006
	label.position = local_position
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.96, 0.92, 0.80)
	return label

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CanvasLayer"
	add_child(layer)
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	var title := Label.new()
	title.text = "LEVEL 8  ·  EINSTEIN'S ZEBRA PUZZLE"
	title.position = Vector2(112, 14)
	title.size = Vector2(650, 38)
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.95, 0.88, 0.67))
	root.add_child(title)
	status_label = Label.new()
	status_label.text = "Click a house, resident, pet, drink, or cigarette to make an assignment."
	status_label.position = Vector2(112, 48)
	status_label.size = Vector2(760, 28)
	status_label.add_theme_color_override("font_color", Color(0.91, 0.91, 0.88))
	root.add_child(status_label)
	solved_banner = Label.new()
	solved_banner.text = "SOLVED · THE JAPANESE RESIDENT OWNS THE ZEBRA"
	solved_banner.position = Vector2(510, 55)
	solved_banner.size = Vector2(500, 28)
	solved_banner.visible = false
	solved_banner.add_theme_color_override("font_color", Color(0.55, 0.95, 0.62))
	solved_banner.add_theme_font_size_override("font_size", 17)
	root.add_child(solved_banner)
	clues_button = Button.new()
	clues_button.text = "Show Clues"
	clues_button.position = Vector2(870, 16)
	clues_button.size = Vector2(118, 38)
	clues_button.pressed.connect(_toggle_clues)
	root.add_child(clues_button)
	submit_button = Button.new()
	submit_button.text = "Check Deductions"
	submit_button.position = Vector2(996, 16)
	submit_button.size = Vector2(142, 38)
	submit_button.pressed.connect(submit_answer)
	root.add_child(submit_button)
	var reset_button := Button.new()
	reset_button.text = "Reset"
	reset_button.position = Vector2(1054, 58)
	reset_button.size = Vector2(84, 32)
	reset_button.pressed.connect(reset_level)
	root.add_child(reset_button)
	clue_panel = _make_panel(root, Rect2(Vector2(16, 94), Vector2(356, 530)))
	clue_panel.visible = false
	var clue_box := VBoxContainer.new()
	clue_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clue_box.add_theme_constant_override("separation", 8)
	clue_panel.add_child(clue_box)
	var clue_header := HBoxContainer.new()
	clue_box.add_child(clue_header)
	var clues_title := Label.new()
	clues_title.text = "THE CLUES"
	clues_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clues_title.add_theme_font_size_override("font_size", 18)
	clue_header.add_child(clues_title)
	var close_clues := Button.new()
	close_clues.text = "×"
	close_clues.pressed.connect(_toggle_clues)
	clue_header.add_child(close_clues)
	var intro := Label.new()
	intro.text = "Five houses are numbered left to right. Click the matching model to assign each clue category."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.custom_minimum_size.y = 52
	clue_box.add_child(intro)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	clue_box.add_child(scroll)
	var clue_list := VBoxContainer.new()
	clue_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(clue_list)
	for i in Logic.CLUES.size():
		var clue := Label.new()
		clue.text = "%02d. %s" % [i + 1, Logic.CLUES[i]]
		clue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		clue.custom_minimum_size.y = 38
		clue.add_theme_color_override("font_color", Color(0.88, 0.88, 0.84))
		clue_list.add_child(clue)
	popup_panel = _make_panel(root, Rect2(Vector2.ZERO, Vector2(290, 420)))
	popup_panel.visible = false
	popup_panel.z_index = 20
	var popup_box := VBoxContainer.new()
	popup_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup_box.add_theme_constant_override("separation", 4)
	popup_panel.add_child(popup_box)
	popup_title = Label.new()
	popup_title.add_theme_font_size_override("font_size", 17)
	popup_box.add_child(popup_title)
	popup_items = VBoxContainer.new()
	popup_items.add_theme_constant_override("separation", 3)
	popup_box.add_child(popup_items)

func _make_panel(parent: Control, rect: Rect2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = rect.position
	panel.size = rect.size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.10, 0.92)
	style.border_color = Color(0.48, 0.43, 0.32, 0.78)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _toggle_clues() -> void:
	clue_panel.visible = not clue_panel.visible
	clues_button.text = "Hide Clues" if clue_panel.visible else "Show Clues"

func open_selection_for(category: String, house_index: int, screen_position: Vector2 = Vector2(560, 320)) -> void:
	if category not in Logic.CATEGORIES or house_index < 0 or house_index >= Logic.HOUSE_COUNT:
		return
	selected_category = category
	selected_house = house_index
	popup_title.text = "House %d · %s" % [house_index + 1, category]
	for child in popup_items.get_children():
		popup_items.remove_child(child)
		child.queue_free()
	_add_popup_choice("Clear assignment", "")
	for value in Logic.VALUES[category]:
		_add_popup_choice(value, value)
	var view_size: Vector2 = get_viewport().get_visible_rect().size
	var popup_size := Vector2(290, 40 + (Logic.VALUES[category].size() + 1) * 38)
	popup_panel.size = popup_size
	popup_panel.position = Vector2(
		clampf(screen_position.x, 8.0, maxf(8.0, view_size.x - popup_size.x - 8.0)),
		clampf(screen_position.y, 72.0, maxf(72.0, view_size.y - popup_size.y - 8.0))
	)
	popup_panel.visible = true

func _add_popup_choice(label: String, value: String) -> void:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(260, 34)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(_select_popup_value.bind(value))
	popup_items.add_child(button)

func _select_popup_value(value: String) -> void:
	if selected_house >= 0 and not logic.is_solved:
		logic.set_house_value(selected_category, selected_house, value)
	hide_choice_popup()

func hide_choice_popup() -> void:
	if is_instance_valid(popup_panel):
		popup_panel.visible = false

func _on_state_changed(state: Dictionary) -> void:
	_refresh_models(state)

func _refresh_models(state: Dictionary) -> void:
	for house in Logic.HOUSE_COUNT:
		var color_name: String = state["Color"][house]
		var color: Color = HOUSE_COLORS.get(color_name, Color(0.52, 0.46, 0.35))
		house_materials[house].albedo_color = color
		house_labels[house].text = "HOUSE %d · %s" % [house + 1, color_name if not color_name.is_empty() else "COLOR?"]
		var nationality: String = state["Nationality"][house]
		person_labels[house].text = nationality if not nationality.is_empty() else "RESIDENT?"
		var flag_colors: Array = NATIONALITY_FLAGS.get(nationality, [Color(0.38, 0.39, 0.40), Color(0.52, 0.53, 0.54), Color(0.38, 0.39, 0.40)])
		for stripe_index in 3:
			(flag_stripes[house][stripe_index] as StandardMaterial3D).albedo_color = flag_colors[stripe_index]
		var pet: String = state["Pet"][house]
		pet_labels[house].text = pet if not pet.is_empty() else "PET?"
		for pet_name in Logic.VALUES["Pet"]:
			(pet_variants[house][pet_name] as Node3D).visible = pet == pet_name or (pet.is_empty() and pet_name == "Dog")
		var drink: String = state["Drink"][house]
		drink_labels[house].text = drink if not drink.is_empty() else "DRINK?"
		drink_materials[house].albedo_color = DRINK_COLORS.get(drink, Color(0.38, 0.34, 0.28))
		var cigarette: String = state["Cigarette"][house]
		brand_labels[house].text = cigarette if not cigarette.is_empty() else "BRAND?"
		brand_materials[house].albedo_color = BRAND_COLORS.get(cigarette, Color(0.64, 0.60, 0.49))

func _on_puzzle_failed(reason: String) -> void:
	status_label.text = reason

func _on_puzzle_solved() -> void:
	status_label.text = "Every clue agrees. The Japanese resident owns the zebra."
	solved_banner.visible = true
	submit_button.disabled = true
	ProgressStore.record_completion("level08", progress_save_path)

func submit_answer() -> bool:
	return logic.submit()

func reset_level() -> void:
	logic.reset()
	status_label.text = "Click a house, resident, pet, drink, or cigarette to make an assignment."
	solved_banner.visible = false
	submit_button.disabled = false
	hide_choice_popup()

## Convenience used by integration tests and accessibility tooling.
func assign_answer(solution: Dictionary) -> void:
	for category in Logic.CATEGORIES:
		for house in Logic.HOUSE_COUNT:
			logic.set_house_value(category, house, str(solution[category][house]))
