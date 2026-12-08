class_name ZebraPuzzleLogic
extends RefCounted

## Headless constraint model for the Einstein Zebra Puzzle.
## Each category array stores the value assigned to house index 0..4.

signal state_changed(assignments: Dictionary)
signal puzzle_failed(reason: String)
signal puzzle_solved()

const HOUSE_COUNT := 5
const CATEGORIES: Array[String] = ["Color", "Nationality", "Pet", "Drink", "Cigarette"]
const VALUES := {
	"Color": ["Red", "Green", "Ivory", "Yellow", "Blue"],
	"Nationality": ["Englishman", "Spaniard", "Ukrainian", "Norwegian", "Japanese"],
	"Pet": ["Dog", "Snails", "Horse", "Fox", "Zebra"],
	"Drink": ["Coffee", "Tea", "Milk", "Orange juice", "Water"],
	"Cigarette": ["Old Gold", "Kools", "Chesterfields", "Lucky Strike", "Parliaments"],
}
const CLUES: Array[String] = [
	"The Englishman lives in the red house.",
	"The Spaniard owns the dog.",
	"Coffee is drunk in the green house.",
	"The Ukrainian drinks tea.",
	"The green house is immediately to the right of the ivory house.",
	"The Old Gold smoker owns snails.",
	"Kools are smoked in the yellow house.",
	"Milk is drunk in the middle house.",
	"The Norwegian lives in the first house.",
	"The man who smokes Chesterfields lives next to the man with the fox.",
	"Kools are smoked next to the house where the horse is kept.",
	"The Lucky Strike smoker drinks orange juice.",
	"The Japanese smokes Parliaments.",
	"The Norwegian lives next to the blue house.",
]

var assignments: Dictionary = {}
var is_solved := false

func _init() -> void:
	reset()

func reset() -> void:
	assignments.clear()
	for category in CATEGORIES:
		var blank: Array[String] = []
		for _house in HOUSE_COUNT:
			blank.append("")
		assignments[category] = blank
	is_solved = false
	state_changed.emit(get_assignments())

func set_house_value(category: String, house_index: int, value: String) -> bool:
	if is_solved or category not in CATEGORIES or house_index < 0 or house_index >= HOUSE_COUNT:
		return false
	if value != "" and value not in VALUES[category]:
		return false
	var row: Array = assignments[category].duplicate()
	if value != "":
		for i in HOUSE_COUNT:
			if i != house_index and row[i] == value:
				row[i] = ""
	row[house_index] = value
	assignments[category] = row
	state_changed.emit(get_assignments())
	return true

func get_assignments() -> Dictionary:
	var result := {}
	for category in CATEGORIES:
		result[category] = assignments[category].duplicate()
	return result

func submit() -> bool:
	if is_solved:
		return true
	for category in CATEGORIES:
		var row: Array = assignments[category]
		if row.size() != HOUSE_COUNT or "" in row or row.size() != _unique_count(row):
			puzzle_failed.emit("Place each %s exactly once across the five houses." % category.to_lower())
			return false
	if not is_valid_solution(assignments):
		puzzle_failed.emit("Those deductions conflict with at least one clue. Recheck the houses.")
		return false
	is_solved = true
	puzzle_solved.emit()
	return true

static func _unique_count(values: Array) -> int:
	var found: Dictionary = {}
	for value in values:
		found[value] = true
	return found.size()

static func is_valid_solution(candidate: Dictionary) -> bool:
	if candidate.is_empty():
		return false
	for category in CATEGORIES:
		if not candidate.has(category):
			return false
		var row: Array = candidate[category]
		if row.size() != HOUSE_COUNT or "" in row or _unique_count(row) != HOUSE_COUNT:
			return false
		for value in row:
			if value not in VALUES[category]:
				return false
	var color: Array = candidate["Color"]
	var nationality: Array = candidate["Nationality"]
	var pet: Array = candidate["Pet"]
	var drink: Array = candidate["Drink"]
	var cigarette: Array = candidate["Cigarette"]
	return (
		_position(nationality, "Englishman") == _position(color, "Red")
		and _position(nationality, "Spaniard") == _position(pet, "Dog")
		and _position(drink, "Coffee") == _position(color, "Green")
		and _position(nationality, "Ukrainian") == _position(drink, "Tea")
		and _position(color, "Green") == _position(color, "Ivory") + 1
		and _position(cigarette, "Old Gold") == _position(pet, "Snails")
		and _position(cigarette, "Kools") == _position(color, "Yellow")
		and _position(drink, "Milk") == 2
		and _position(nationality, "Norwegian") == 0
		and _adjacent(_position(cigarette, "Chesterfields"), _position(pet, "Fox"))
		and _adjacent(_position(cigarette, "Kools"), _position(pet, "Horse"))
		and _position(cigarette, "Lucky Strike") == _position(drink, "Orange juice")
		and _position(nationality, "Japanese") == _position(cigarette, "Parliaments")
		and _adjacent(_position(nationality, "Norwegian"), _position(color, "Blue"))
	)

static func _position(row: Array, value: String) -> int:
	return row.find(value)

static func _adjacent(a: int, b: int) -> bool:
	return a >= 0 and b >= 0 and abs(a - b) == 1

## Enumerate the canonical puzzle's solutions using category permutations and clue pruning.
static func solve_all() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var colors := _permutations(VALUES["Color"])
	var nationalities := _permutations(VALUES["Nationality"])
	var drinks := _permutations(VALUES["Drink"])
	var cigarettes := _permutations(VALUES["Cigarette"])
	var pets := _permutations(VALUES["Pet"])
	for color in colors:
		if _position(color, "Green") != _position(color, "Ivory") + 1:
			continue
		for nationality in nationalities:
			if _position(nationality, "Englishman") != _position(color, "Red"):
				continue
			if _position(nationality, "Norwegian") != 0 or not _adjacent(0, _position(color, "Blue")):
				continue
			for drink in drinks:
				if _position(drink, "Milk") != 2 or _position(drink, "Coffee") != _position(color, "Green"):
					continue
				if _position(drink, "Tea") != _position(nationality, "Ukrainian"):
					continue
				for cigarette in cigarettes:
					if _position(cigarette, "Kools") != _position(color, "Yellow"):
						continue
					if _position(cigarette, "Lucky Strike") != _position(drink, "Orange juice"):
						continue
					if _position(cigarette, "Parliaments") != _position(nationality, "Japanese"):
						continue
					for pet in pets:
						if _position(pet, "Dog") != _position(nationality, "Spaniard"):
							continue
						if _position(pet, "Snails") != _position(cigarette, "Old Gold"):
							continue
						if not _adjacent(_position(cigarette, "Chesterfields"), _position(pet, "Fox")):
							continue
						if not _adjacent(_position(cigarette, "Kools"), _position(pet, "Horse")):
							continue
						result.append({"Color": color.duplicate(), "Nationality": nationality.duplicate(), "Pet": pet.duplicate(), "Drink": drink.duplicate(), "Cigarette": cigarette.duplicate()})
	return result

static func _permutations(values: Array) -> Array:
	var result: Array = []
	_permute(values.duplicate(), 0, result)
	return result

static func _permute(values: Array, index: int, result: Array) -> void:
	if index == values.size():
		result.append(values.duplicate())
		return
	for i in range(index, values.size()):
		var swap_value = values[index]
		values[index] = values[i]
		values[i] = swap_value
		_permute(values, index + 1, result)
		swap_value = values[index]
		values[index] = values[i]
		values[i] = swap_value

static func value_at(solution: Dictionary, category: String, house_index: int) -> String:
	if not solution.has(category) or house_index < 0 or house_index >= HOUSE_COUNT:
		return ""
	return str(solution[category][house_index])
