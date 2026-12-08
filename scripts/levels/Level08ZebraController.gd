extends Node3D

## Level 08: Einstein's Zebra Puzzle. Clues and deductions are presented in a five-house grid.

const Logic = preload("res://scripts/logic/ZebraPuzzleLogic.gd")
const ProgressStore = preload("res://scripts/logic/ProgressStore.gd")

var logic: RefCounted
var choices: Dictionary = {}
var status_label: Label
var submit_button: Button
var solved_banner: Label
var progress_save_path: String = ProgressStore.DEFAULT_SAVE_PATH

func _ready() -> void:
	_build_houses()
	_build_ui()
	logic = Logic.new()
	logic.state_changed.connect(_on_state_changed)
	logic.puzzle_failed.connect(_on_puzzle_failed)
	logic.puzzle_solved.connect(_on_puzzle_solved)
	_on_state_changed(logic.get_assignments())
	BackToMenuButton.attach($CanvasLayer/Root, Color(0.52, 0.48, 0.35, 0.72))

func _build_houses() -> void:
	var ground := CSGBox3D.new()
	ground.name = "GardenPlatform"
	ground.size = Vector3(15.0, 0.3, 5.0)
	ground.position = Vector3(0, -0.15, 0)
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.22, 0.25, 0.22)
	ground.material = ground_mat
	add_child(ground)
	for i in Logic.HOUSE_COUNT:
		var house := Node3D.new()
		house.name = "House%d" % (i + 1)
		house.position = Vector3((i - 2) * 2.7, 0, 0)
		var body := CSGBox3D.new()
		body.size = Vector3(1.7, 1.65, 1.2)
		body.position.y = 0.9
		var wall_mat := StandardMaterial3D.new()
		wall_mat.albedo_color = Color(0.55, 0.48, 0.37)
		body.material = wall_mat
		house.add_child(body)
		var roof := CSGBox3D.new()
		roof.size = Vector3(2.0, 0.75, 1.5)
		roof.position.y = 2.15
		var roof_mat := StandardMaterial3D.new()
		roof_mat.albedo_color = Color(0.28, 0.22, 0.18)
		roof.material = roof_mat
		house.add_child(roof)
		var label := Label3D.new()
		label.text = "HOUSE %d" % (i + 1)
		label.font_size = 56
		label.pixel_size = 0.006
		label.position = Vector3(0, 3.05, 0)
		house.add_child(label)
		add_child(house)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 9.0, 16.0)
	camera.rotation_degrees = Vector3(-28, 0, 0)
	camera.fov = 48
	add_child(camera)
	camera.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -28, 0)
	light.light_energy = 1.2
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

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CanvasLayer"
	add_child(layer)
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var title := Label.new()
	title.text = "LEVEL 8  ·  EINSTEIN'S ZEBRA PUZZLE"
	title.position = Vector2(112, 16)
	title.size = Vector2(650, 38)
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.95, 0.88, 0.67))
	root.add_child(title)
	status_label = Label.new()
	status_label.text = "Match every person, pet, drink, color, and cigarette brand to a house."
	status_label.position = Vector2(112, 49)
	status_label.size = Vector2(900, 28)
	status_label.add_theme_color_override("font_color", Color(0.91, 0.91, 0.88))
	root.add_child(status_label)
	var left := _panel(root, Vector2(16, 94), Vector2(360, -78))
	var left_box := VBoxContainer.new()
	left_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	left_box.add_theme_constant_override("separation", 8)
	left.add_child(left_box)
	var clues_title := Label.new()
	clues_title.text = "THE CLUES"
	clues_title.add_theme_font_size_override("font_size", 18)
	left_box.add_child(clues_title)
	var intro := Label.new()
	intro.text = "Five houses stand in a row, numbered left to right. Use the clues to complete the grid. Which resident owns the zebra?"
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.custom_minimum_size.y = 64
	left_box.add_child(intro)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_box.add_child(scroll)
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
	var right := _panel(root, Vector2(394, 94), Vector2(-18, -78))
	var right_box := VBoxContainer.new()
	right_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	right_box.add_theme_constant_override("separation", 10)
	right.add_child(right_box)
	var grid_title := Label.new()
	grid_title.text = "HOUSE DEDUCTION GRID  ·  LEFT TO RIGHT"
	grid_title.add_theme_font_size_override("font_size", 18)
	right_box.add_child(grid_title)
	var grid := GridContainer.new()
	grid.columns = Logic.HOUSE_COUNT
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	right_box.add_child(grid)
	for house in Logic.HOUSE_COUNT:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(column)
		var house_title := Label.new()
		house_title.text = "HOUSE %d" % (house + 1)
		house_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		house_title.add_theme_color_override("font_color", Color(0.91, 0.79, 0.49))
		column.add_child(house_title)
		for category in Logic.CATEGORIES:
			var category_label := Label.new()
			category_label.text = category
			category_label.add_theme_font_size_override("font_size", 13)
			category_label.add_theme_color_override("font_color", Color(0.78, 0.79, 0.80))
			column.add_child(category_label)
			var option := OptionButton.new()
			option.custom_minimum_size = Vector2(126, 40)
			option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			option.add_item("—")
			for value in Logic.VALUES[category]:
				option.add_item(value)
			option.item_selected.connect(_on_choice_selected.bind(category, house))
			column.add_child(option)
			choices[_choice_key(category, house)] = option
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	right_box.add_child(footer)
	submit_button = Button.new()
	submit_button.text = "Check deductions"
	submit_button.custom_minimum_size = Vector2(190, 42)
	submit_button.pressed.connect(submit_answer)
	footer.add_child(submit_button)
	var reset_button := Button.new()
	reset_button.text = "Reset grid"
	reset_button.custom_minimum_size = Vector2(120, 42)
	reset_button.pressed.connect(reset_level)
	footer.add_child(reset_button)
	solved_banner = Label.new()
	solved_banner.text = "Solved! The Japanese owns the zebra."
	solved_banner.visible = false
	solved_banner.add_theme_color_override("font_color", Color(0.55, 0.95, 0.62))
	solved_banner.add_theme_font_size_override("font_size", 20)
	footer.add_child(solved_banner)

func _panel(parent: Control, pos: Vector2, end_offset: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.anchor_right = 0.0 if pos.x < 100.0 else 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = pos.x
	panel.offset_top = pos.y
	panel.offset_right = end_offset.x
	panel.offset_bottom = end_offset.y
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.10, 0.91)
	style.border_color = Color(0.48, 0.43, 0.32, 0.72)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _choice_key(category: String, house: int) -> String:
	return "%s:%d" % [category, house]

func _on_choice_selected(item_index: int, category: String, house: int) -> void:
	var value := "" if item_index == 0 else str(Logic.VALUES[category][item_index - 1])
	logic.set_house_value(category, house, value)

func _on_state_changed(state: Dictionary) -> void:
	for category in Logic.CATEGORIES:
		for house in Logic.HOUSE_COUNT:
			var option: OptionButton = choices.get(_choice_key(category, house))
			if option == null:
				continue
			var value: String = state[category][house]
			option.select(0 if value.is_empty() else Logic.VALUES[category].find(value) + 1)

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
	status_label.text = "Match every person, pet, drink, color, and cigarette brand to a house."
	solved_banner.visible = false
	submit_button.disabled = false

## Convenience used by integration tests and accessibility tooling.
func assign_answer(solution: Dictionary) -> void:
	for category in Logic.CATEGORIES:
		for house in Logic.HOUSE_COUNT:
			logic.set_house_value(category, house, str(solution[category][house]))
