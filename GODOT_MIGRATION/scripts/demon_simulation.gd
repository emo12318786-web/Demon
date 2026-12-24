extends RefCounted
class_name DemonSimulation

# Deterministic, offline-first simulation core. Visual actors are only a presentation layer.
const JOBS := ["farmer", "woodcutter", "builder", "guard", "scout", "miner", "merchant", "soldier", "hunter", "healer"]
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
var faction_state: Dictionary = {
    "Northhold": {"food": 90.0, "wood": 60.0, "stone": 35.0, "army": 8, "population": 22, "at_war": false},
    "Ashvale": {"food": 75.0, "wood": 80.0, "stone": 25.0, "army": 6, "population": 18, "at_war": false}
}
var military: Array[Dictionary] = []
var territory_count: int = 1
var house_count: int = 2
var farm_count: int = 1
var tower_count: int = 0
var mine_count: int = 0
var barracks_count: int = 0
var ruler_power_multiplier: float = 10.0
var dragon_hunger: float = 15.0
var weather: String = "Clear"
var siege_damage: float = 0.0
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
            "age": 18 + (i % 35),
            "personality": ["brave", "curious", "kind", "ambitious", "patient"][i % 5],
            "social": 60.0 + float(i % 30),
            "family_id": int(i / 2),
            "memory": "settlement founded",
            "inventory": {"food": 1.0, "wood": 0.0},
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
    dragon_hunger = minf(100.0, dragon_hunger + 1.5)
    _simulate_diplomacy()
    _simulate_dragons()
    _simulate_threat()

func _new_day() -> void:
    day += 1
    _simulate_factions_daily()
    _simulate_weather()
    _simulate_births_and_aging()
    _simulate_military()
    _simulate_siege()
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
        _add_resident("New settler", "farmer", 18, "patient")
        food -= 5.0
        _log("A new resident joined the settlement.")


func _add_resident(resident_name: String, resident_job: String, resident_age: int, resident_personality: String) -> void:
    var resident_id: int = people.size() + 1
    people.append({
        "id": resident_id,
        "name": resident_name,
        "job": resident_job,
        "age": resident_age,
        "personality": resident_personality,
        "family_id": resident_id,
        "social": 65.0,
        "memory": "arrived in the realm",
        "inventory": {"food": 1.0, "wood": 0.0},
        "hunger": 0.0,
        "fatigue": 0.0,
        "health": 100.0,
        "mood": morale,
        "goal": "work",
        "alive": true
    })

func _simulate_births_and_aging() -> void:
    if day % 30 != 0:
        return
    if population < 60 and food > population * 4.0 and morale >= 60.0:
        _add_resident("Young settler", "unassigned", 0, "curious")
        population += 1
        _log("A child was born into the settlement.")
    for person in people:
        if person.alive:
            person["age"] = int(person.get("age", 18)) + 1
            if int(person["age"]) >= 85 and randf() < 0.2:
                person["alive"] = false
                _log("%s died of old age." % person.get("name", "A resident"))

func _simulate_weather() -> void:
    if day % 3 == 0:
        weather = ["Clear", "Rain", "Wind", "Fog", "Storm"][randi_range(0, 4)]
        if weather == "Storm":
            morale = maxf(0.0, morale - 1.0)
            _log("Storm weather slows the settlement.")
        elif weather == "Rain":
            food += 2.0
            _log("Rain improved the harvest.")
        elif weather == "Fog":
            threat = minf(100.0, threat + 2.0)
            _log("Fog reduces visibility near the borders.")

func _simulate_factions_daily() -> void:
    for faction in faction_state.keys():
        var state: Dictionary = faction_state[faction]
        state["food"] = maxf(0.0, float(state["food"]) + float(state["population"]) * 0.25 - float(state["population"]) * 0.18)
        state["wood"] = maxf(0.0, float(state["wood"]) + 1.0)
        state["army"] = mini(30, int(state["army"]) + (1 if day % 10 == 0 and float(diplomacy[faction]) < 30.0 else 0))
        if float(diplomacy[faction]) < 15.0 and not bool(state["at_war"]):
            state["at_war"] = true
            _log("%s declared war on our realm." % faction)
        elif float(diplomacy[faction]) > 65.0 and bool(state["at_war"]):
            state["at_war"] = false
            _log("A peace agreement was reached with %s." % faction)
        faction_state[faction] = state

func _simulate_military() -> void:
    for soldier in military:
        if soldier.get("alive", true):
            soldier["fatigue"] = maxf(0.0, float(soldier.get("fatigue", 0.0)) - 0.5)
            soldier["state"] = "defending" if threat > 50.0 else "patrolling"

func _simulate_siege() -> void:
    var at_war := false
    for faction in faction_state.values():
        if bool(faction.get("at_war", false)):
            at_war = true
    if at_war and randf() < 0.12:
        siege_damage = minf(100.0, siege_damage + randf_range(2.0, 7.0))
        threat = minf(100.0, threat + 5.0)
        _log("Enemy siege damaged the outer walls.")
    elif siege_damage > 0.0 and wood >= 2.0 and stone >= 1.0 and randf() < 0.2:
        wood -= 2.0
        stone -= 1.0
        siege_damage = maxf(0.0, siege_damage - 3.0)
        _log("Workers repaired damaged walls.")

func _simulate_people() -> void:
    for person in people:
        if not bool(person.get("alive", true)):
            continue
        person["hunger"] = minf(100.0, float(person.get("hunger", 0.0)) + 0.8)
        person["fatigue"] = clampf(float(person.get("fatigue", 0.0)) + (0.7 if hour >= 7 and hour <= 18 else -2.0), 0.0, 100.0)
        person["social"] = clampf(float(person.get("social", 60.0)) - 0.15, 0.0, 100.0)
        var hunger_value: float = float(person["hunger"])
        var fatigue_value: float = float(person["fatigue"])
        var health_value: float = float(person.get("health", 100.0))
        var social_value: float = float(person["social"])
        if hunger_value > 78.0:
            person["mood"] = maxf(0.0, float(person.get("mood", 70.0)) - 1.0)
            person["goal"] = "find_food"
            person["memory"] = "food shortage"
        elif health_value < 45.0:
            person["goal"] = "seek_healer"
        elif fatigue_value > 85.0 or hour < 6 or hour > 21:
            person["goal"] = "rest"
        elif social_value < 20.0:
            person["goal"] = "socialize"
        elif str(person.get("personality", "")) == "curious" and randf() < 0.08:
            person["goal"] = "explore"
        else:
            person["goal"] = "work"
        if hunger_value > 35.0 and food > 0.5:
            var meal: float = minf(1.0, food)
            food -= meal
            person["hunger"] = maxf(0.0, hunger_value - meal * 38.0)
            person["memory"] = "ate at settlement"
        if str(person["goal"]) == "socialize":
            person["social"] = minf(100.0, social_value + 12.0)
            person["mood"] = minf(100.0, float(person.get("mood", 70.0)) + 0.5)
        if health_value <= 0.0:
            person["alive"] = false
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
                if farm_count > 0:
                    food += (1.1 if season != 3 else 0.45) * float(farm_count)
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
            "miner":
                if mine_count > 0:
                    stone += 0.8 * float(mine_count)
            "merchant":
                if wood >= 2.0:
                    wood -= 2.0
                    gold += 1.2
            "soldier":
                threat = maxf(0.0, threat - 0.12)
            "hunter":
                if randf() < 0.2:
                    food += 1.5
            "healer":
                for resident in people:
                    if resident.alive and float(resident.get("health", 100.0)) < 100.0:
                        resident["health"] = minf(100.0, float(resident["health"]) + 0.5)
                        break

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
            house_count += 1
        "farm":
            if wood < 10.0:
                return false
            wood -= 10.0
            farm_count += 1
        "tower":
            if wood < 12.0 or stone < 12.0:
                return false
            wood -= 12.0
            stone -= 12.0
            tower_count += 1
        "dragon_nest":
            if wood < 20.0 or stone < 15.0:
                return false
            wood -= 20.0
            stone -= 15.0
        "mine":
            if wood < 12.0 or stone < 8.0:
                return false
            wood -= 12.0
            stone -= 8.0
            mine_count += 1
        "barracks":
            if wood < 18.0 or stone < 15.0:
                return false
            wood -= 18.0
            stone -= 15.0
            barracks_count += 1
            military.append({"id": military.size() + 1, "type": "guard", "health": 100.0, "fatigue": 0.0, "state": "patrolling", "alive": true})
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
    tech_level = mini(tech_level + 1, ERAS.size())
    if tech_level >= 3:
        for person in people:
            if person.get("job", "") == "builder":
                person["job"] = "miner"
    if tech_level >= 4:
        for person in people:
            if person.get("job", "") == "guard":
                person["job"] = "soldier"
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

func conquer_faction(faction: String) -> bool:
    if not faction_state.has(faction):
        return false
    var state: Dictionary = faction_state[faction]
    if int(state["army"]) >= 12 or float(diplomacy[faction]) > 45.0:
        return false
    territory_count += 1
    food += float(state["food"]) * 0.25
    wood += float(state["wood"]) * 0.25
    gold += 10.0
    faction_state.erase(faction)
    diplomacy.erase(faction)
    _log("The realm conquered %s and expanded its territory." % faction)
    return true

func dragon_attack() -> bool:
    if dragon_count <= 0 or dragon_hunger < 20.0:
        return false
    dragon_hunger = maxf(0.0, dragon_hunger - 20.0)
    threat = maxf(0.0, threat - 18.0)
    for faction in faction_state.keys():
        var state: Dictionary = faction_state[faction]
        state["army"] = maxi(0, int(state["army"]) - 2)
        faction_state[faction] = state
    _log("The dragon attacked hostile forces across the border.")
    return true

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
    return "Day %d | Pop %d | Food %.0f | Wood %.0f | Stone %.0f | Gold %.0f | %s | Dragons %d | Land %d | Farms %d | Mines %d | Weather %s" % [day, population, food, wood, stone, gold, era_name(), dragon_count, territory_count, farm_count, mine_count, weather]

func _log(message: String) -> void:
    event_log.append("Day %d: %s" % [day, message])
    if event_log.size() > 30:
        event_log.pop_front()

func to_save_data() -> Dictionary:
    return {
        "save_version": 3,
        "day": day, "season": season, "hour": hour,
        "food": food, "wood": wood, "stone": stone, "gold": gold,
        "population": population, "morale": morale, "tech_level": tech_level,
        "dragon_count": dragon_count, "dragon_eggs": dragon_eggs,
        "has_dragon_nest": has_dragon_nest, "job_cursor": job_cursor,
        "threat": threat, "diplomacy": diplomacy.duplicate(true),
        "faction_state": faction_state.duplicate(true),
        "military": military.duplicate(true), "territory_count": territory_count,
        "ruler_power_multiplier": ruler_power_multiplier, "dragon_hunger": dragon_hunger,
        "house_count": house_count, "farm_count": farm_count, "tower_count": tower_count,
        "mine_count": mine_count, "barracks_count": barracks_count,
        "weather": weather, "siege_damage": siege_damage,
        "people": people.duplicate(true), "elapsed": elapsed,
        "event_log": event_log.duplicate()
    }

func load_save_data(data: Dictionary) -> bool:
    if int(data.get("save_version", 0)) < 1:
        return false
    var numeric_fields := ["day", "season", "hour", "food", "wood", "stone", "gold", "population", "morale", "tech_level", "dragon_count", "dragon_eggs", "job_cursor", "threat", "territory_count", "ruler_power_multiplier", "dragon_hunger", "house_count", "farm_count", "tower_count", "mine_count", "barracks_count", "siege_damage", "elapsed"]
    for key in numeric_fields:
        if data.has(key):
            set(key, data[key])
    for key in ["has_dragon_nest", "weather"]:
        if data.has(key):
            set(key, data[key])
    for key in ["diplomacy", "faction_state"]:
        if data.has(key) and data[key] is Dictionary:
            set(key, data[key].duplicate(true))
    for key in ["military", "people"]:
        if not data.has(key) or not data[key] is Array:
            continue
        var restored: Array[Dictionary] = []
        for entry in data[key]:
            if entry is Dictionary:
                restored.append(entry.duplicate(true))
        set(key, restored)
    if data.has("event_log") and data["event_log"] is Array:
        event_log.clear()
        for entry in data["event_log"]:
            event_log.append(str(entry))
    population = 0
    for person in people:
        if bool(person.get("alive", true)):
            population += 1
    return true
