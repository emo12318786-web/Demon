extends RefCounted
class_name DemonSimulation

# Deterministic, offline-first simulation core. Visual actors are only a presentation layer.
const JOBS := ["farmer", "woodcutter", "builder", "guard", "scout"]
var day: int = 1
var season: int = 0
var hour: int = 6
var food: float = 120.0
var wood: float = 85.0
var stone: float = 40.0
var gold: float = 25.0
var population: int = 6
var morale: float = 75.0
var tech_level: int = 1
var dragon_count: int = 1
var dragon_eggs: int = 0
var has_dragon_nest: bool = false
var job_cursor: int = 0
const ERAS := ["Stone Age", "Iron Age", "Medieval", "Gunpowder", "Industrial", "Modern"]
var threat: float = 10.0
var diplomacy: Dictionary = {"Northhold": 50.0, "Ashvale": 50.0}
var people: Array[Dictionary] = []
var elapsed: float = 0.0
var event_log: Array[String] = []

func _init() -> void:
    for i in range(population):
        people.append({
            "id": i + 1,
            "name": "Settler %d" % (i + 1),
            "job": JOBS[i % JOBS.size()],
            "hunger": 0.0,
            "fatigue": 0.0,
            "health": 100.0,
            "mood": 70.0,
            "goal": "work",
            "alive": true
        })

func tick(delta: float) -> void:
    elapsed += delta
    if elapsed < 5.0:
        return
    elapsed = 0.0
    hour += 1
    if hour >= 24:
        hour = 0
        _new_day()
    _simulate_people()
    _simulate_economy()
    _simulate_diplomacy()
    _simulate_dragons()
    _simulate_threat()

func _new_day() -> void:
    day += 1
    if day % 8 == 0:
        season = (season + 1) % 4
        _log("Season changed: %s" % ["Spring", "Summer", "Autumn", "Winter"][season])
    if food >= population * 2.0:
        food -= population * 2.0
        morale = minf(100.0, morale + 1.0)
    else:
        morale = maxf(0.0, morale - 8.0)
        for person in people:
            if person.alive:
                person.hunger = minf(100.0, person.hunger + 18.0)
        _log("Food shortage! Villagers are hungry.")
    if day % 12 == 0 and population < 40 and food > population * 5.0 and morale > 55.0:
        population += 1
        people.append({"id": people.size() + 1, "name": "New settler", "job": "farmer", "hunger": 0.0, "fatigue": 0.0, "health": 100.0, "mood": morale, "goal": "work", "alive": true})
        food -= 5.0
        _log("A new resident joined the settlement.")

func _simulate_people() -> void:
    for person in people:
        if not person.alive:
            continue
        person.hunger = minf(100.0, person.hunger + 0.8)
        person.fatigue = minf(100.0, person.fatigue + (0.7 if hour >= 7 and hour <= 18 else -2.0))
        if person.fatigue < 0:
            person.fatigue = 0.0
        if person.hunger > 75.0:
            person.mood = maxf(0.0, person.mood - 1.0)
            person.goal = "find_food"
        elif person.fatigue > 85.0:
            person.goal = "rest"
        else:
            person.goal = "work"
        if person.health <= 0.0:
            person.alive = false
    var living := 0
    for person in people:
        if person.alive:
            living += 1
    population = living

func _simulate_economy() -> void:
    for person in people:
        if not person.alive or person.goal != "work":
            continue
        match person.job:
            "farmer":
                food += 1.1 if season != 3 else 0.45
            "woodcutter":
                wood += 0.75
            "builder":
                if wood >= 0.2 and stone >= 0.1:
                    wood -= 0.2
                    stone -= 0.1
            "guard":
                threat = maxf(0.0, threat - 0.08)
            "scout":
                if randf() < 0.08:
                    gold += 1.0
                    _log("Scout returned with a small trade find.")

func _simulate_diplomacy() -> void:
    for faction in diplomacy.keys():
        diplomacy[faction] = clampf(float(diplomacy[faction]) + randf_range(-0.15, 0.15), 0.0, 100.0)

func _simulate_dragons() -> void:
    if has_dragon_nest and dragon_count < 4 and dragon_eggs == 0 and day % 20 == 0 and food > 20.0:
        dragon_eggs = 1
        _log("A dragon laid an egg in its nest.")
    if dragon_eggs > 0 and day % 28 == 0:
        dragon_eggs -= 1
        dragon_count += 1
        _log("A dragon hatchling emerged.")

func _simulate_threat() -> void:
    if randf() < 0.015:
        threat = minf(100.0, threat + randf_range(3.0, 10.0))
        _log("Scouts reported movement near the border.")
    if threat > 65.0 and randf() < 0.08:
        if wood >= 5.0:
            wood -= 5.0
            threat = maxf(0.0, threat - 12.0)
            _log("The guards reinforced the outer defenses.")
        else:
            morale = maxf(0.0, morale - 5.0)
            _log("Raiders threatened the settlement; defenses are short on wood.")

func build(building: String) -> bool:
    match building:
        "house":
            if wood < 15.0 or stone < 5.0:
                return false
            wood -= 15.0
            stone -= 5.0
        "farm":
            if wood < 10.0:
                return false
            wood -= 10.0
        "tower":
            if wood < 12.0 or stone < 12.0:
                return false
            wood -= 12.0
            stone -= 12.0
        "dragon_nest":
            if wood < 20.0 or stone < 15.0:
                return false
            wood -= 20.0
            stone -= 15.0
        _:
            return false
    _log("Construction completed: %s" % building)
    return true

func research() -> bool:
    var cost := 20.0 * float(tech_level)
    if gold < cost or wood < cost * 0.5:
        return false
    gold -= cost
    wood -= cost * 0.5
    tech_level += 1
    _log("Technology advanced: %s." % era_name())
    return true

func trade(give: String, amount: float, receive: String) -> bool:
    if amount <= 0.0:
        return false
    if not has_variable_resource(give) or not has_variable_resource(receive):
        return false
    if float(get(give)) < amount:
        return false
    set(give, float(get(give)) - amount)
    set(receive, float(get(receive)) + amount * 0.5)
    _log("Trade completed: %s for %s." % [give, receive])
    return true

func cycle_job() -> void:
    if people.is_empty():
        return
    job_cursor = (job_cursor + 1) % JOBS.size()
    for i in range(people.size()):
        if people[i].alive:
            people[i].job = JOBS[(i + job_cursor) % JOBS.size()]
    _log("Work roles reassigned.")

func negotiate() -> void:
    for faction in diplomacy.keys():
        diplomacy[faction] = clampf(float(diplomacy[faction]) + randf_range(3.0, 8.0), 0.0, 100.0)
    gold = maxf(0.0, gold - 2.0)
    _log("Envoys negotiated with neighboring factions.")

func diplomacy_summary() -> String:
    var parts: Array[String] = []
    for faction in diplomacy.keys():
        parts.append("%s %d%%" % [faction, int(diplomacy[faction])])
    return " | ".join(parts)

func era_name() -> String:
    return ERAS[mini(maxi(tech_level - 1, 0), ERAS.size() - 1)]

func has_variable_resource(resource: String) -> bool:
    return resource in ["food", "wood", "stone", "gold"]

func summary() -> String:
    return "Day %d | Pop %d | Food %.0f | Wood %.0f | Stone %.0f | Gold %.0f | Tech %d | Dragons %d" % [day, population, food, wood, stone, gold, tech_level, dragon_count]

func _log(message: String) -> void:
    event_log.append("Day %d: %s" % [day, message])
    if event_log.size() > 30:
        event_log.pop_front()
