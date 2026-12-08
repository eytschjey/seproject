extends SceneTree

const Logic = preload("res://scripts/logic/ZebraPuzzleLogic.gd")
const Runner = preload("res://tests/TestRunner.gd")

var t: RefCounted

func _init() -> void:
	t = Runner.new("TestZebraPuzzle (Level 8 Logic)")
	t.section("Canonical constraints and unique solution")
	var solutions := Logic.solve_all()
	t.check(solutions.size() == 1, "The 14 canonical clues have exactly one solution")
	if solutions.size() == 1:
		var solution: Dictionary = solutions[0]
		t.check(Logic.value_at(solution, "Nationality", 9) == "", "Value lookup rejects an invalid house position")
		var zebra_house: int = solution["Pet"].find("Zebra")
		t.check(solution["Nationality"][zebra_house] == "Japanese", "The Japanese resident owns the zebra")
		t.check(solution["Drink"][solution["Nationality"].find("Norwegian")] == "Water", "The Norwegian drinks water")
		t.check(Logic.is_valid_solution(solution), "Computed arrangement satisfies every clue")

	t.section("Player assignment validation")
	var model = Logic.new()
	t.check(not model.submit(), "An incomplete grid cannot be submitted")
	var bad_value := model.set_house_value("Color", 0, "Purple")
	t.check(not bad_value, "Rejects values outside the category")
	model.set_house_value("Color", 0, "Red")
	model.set_house_value("Color", 1, "Red")
	t.check(model.assignments["Color"][0] == "" and model.assignments["Color"][1] == "Red", "A category value can only be assigned to one house")
	if solutions.size() == 1:
		var wrong: Dictionary = solutions[0].duplicate(true)
		wrong["Drink"][0] = "Milk"
		wrong["Drink"][2] = "Water"
		var invalid := Logic.new()
		for category in Logic.CATEGORIES:
			for house in Logic.HOUSE_COUNT:
				invalid.set_house_value(category, house, wrong[category][house])
		t.check(not invalid.submit(), "Rejects a complete but clue-inconsistent arrangement")
		for category in Logic.CATEGORIES:
			for house in Logic.HOUSE_COUNT:
				model.set_house_value(category, house, solutions[0][category][house])
		t.check(model.submit() and model.is_solved, "Accepts the uniquely deduced arrangement")
	t.finish(self)
