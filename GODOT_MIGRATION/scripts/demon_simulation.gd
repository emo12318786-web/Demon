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
const ERAS := ["عصر سنگ", "عصر آهن", "قرون وسطی", "باروت", "صنعتی", "مدرن"]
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

# Expanded realm simulation systems
var reputation: float = 50.0
var culture: float = 10.0
var education: float = 5.0
var disease_risk: float = 3.0
var sanitation: float = 20.0
var crime: float = 2.0
var loyalty: float = 70.0
var stability: float = 70.0
var happiness: float = 65.0
var housing_capacity: int = 12
var livestock: int = 4
var fish_stock: float = 30.0
var trade_routes: int = 0
var road_quality: float = 25.0
var fortification: float = 10.0
var trap_count: int = 0
var scout_intel: float = 0.0
var quest_progress: int = 0
var active_quest_index: int = 0
var quest_completed: bool = false
var quest_reward_claimed: bool = false
var achievement_points: int = 0
var dragon_bond: float = 45.0
var dragon_health: float = 100.0
var dragon_age: int = 5
var dragon_maturity: float = 10.0
var dragon_treasure: float = 0.0
var army_morale: float = 65.0
var training: float = 0.0
var weapon_level: int = 1
var armor_level: int = 1
var siege_engines: int = 0
var patrol_strength: float = 10.0
var treaties: int = 0
var espionage: float = 0.0
var festival_days: int = 0
var library_level: int = 0
var hospital_level: int = 0
var granary_level: int = 0
var blacksmith_level: int = 0
var market_level: int = 0
var harbor_level: int = 0
var irrigation_level: int = 0
var fertility: float = 50.0
var migration_pressure: float = 0.0
var plague_days: int = 0
var fire_risk: float = 3.0
var bandit_risk: float = 5.0
var law_level: int = 1
var tax_rate: float = 10.0
var unrest: float = 5.0
var artifacts: int = 0
var wonder_progress: float = 0.0
var realm_tick_count: int = 0

# Ported from the original LibGDX DemonAdvancedSystems.kt
var water: float = 80.0
var forest_health: float = 82.0
# Persistent ecology state for the Godot engine (saved with the realm).
var soil_moisture: float = 62.0
var wildfire_risk: float = 0.0
var wildfire_events: int = 0
var dragon_temperament: float = 64.0
var enemy_adaptation: float = 0.0
var advanced_system_timer: float = 0.0
var welfare_timer: float = 0.0
var last_offline_unix: int = 0
const IDEA_SYSTEMS_SCRIPT = preload("res://scripts/demon_idea_systems.gd")
var idea_systems = IDEA_SYSTEMS_SCRIPT.new()


func _init() -> void:
    for i in range(population):
        people.append({
            "id": i + 1,
            "name": "ساکن %d" % (i + 1),
            "job": JOBS[i % JOBS.size()],
            "hunger": 0.0,
            "fatigue": 0.0,
            "health": 100.0,
            "mood": 70.0,
            "age": 18 + (i % 35),
            "personality": ["شجاع", "کنجکاو", "مهربان", "جاه‌طلب", "صبور"][i % 5],
            "social": 60.0 + float(i % 30),
            "family_id": int(i / 2),
            "memory": "آبادی بنیان گذاشته شد",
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
    _simulate_realm_systems()
    _simulate_original_demon_systems(5.0)
    idea_systems.tick(self)
    _simulate_autonomous_labor()
    _update_quest()


# Autonomous workforce management: villagers change jobs when the realm has urgent needs.
# Runs once per simulated day and avoids repeatedly shuffling the same workers.
func _simulate_autonomous_labor() -> void:
    if realm_tick_count % 24 != 0:
        return

    var alive_count := 0
    var job_counts: Dictionary = {}
    for job in JOBS:
        job_counts[job] = 0
    for person in people:
        if not bool(person.get("alive", true)):
            continue
        alive_count += 1
        var current_job := str(person.get("job", "unassigned"))
        if job_counts.has(current_job):
            job_counts[current_job] = int(job_counts[current_job]) + 1

    if alive_count == 0:
        return

    var desired_job := ""
    if food < maxf(12.0, float(population) * 2.0) and int(job_counts.get("farmer", 0)) < maxi(2, int(ceil(float(alive_count) * 0.35))):
        desired_job = "farmer"
    elif wood < 12.0 and int(job_counts.get("woodcutter", 0)) < 1:
        desired_job = "woodcutter"
    elif threat > 45.0 and int(job_counts.get("guard", 0)) + int(job_counts.get("soldier", 0)) < maxi(2, int(ceil(float(alive_count) * 0.25))):
        desired_job = "guard"
    elif mine_count > 0 and stone < 8.0 and int(job_counts.get("miner", 0)) < 1:
        desired_job = "miner"

    if desired_job == "":
        return

    # Reassign a non-critical worker first; preserve essential farmers and guards.
    var donor_priority := ["merchant", "scout", "hunter", "healer", "builder", "miner", "woodcutter", "guard", "soldier", "farmer"]
    for donor_job in donor_priority:
        if donor_job == desired_job or int(job_counts.get(donor_job, 0)) <= 0:
            continue
        if donor_job == "farmer" and (desired_job != "farmer" or int(job_counts.get("farmer", 0)) <= 1):
            continue
        if donor_job == "guard" and desired_job != "guard" and threat > 45.0 and int(job_counts.get("guard", 0)) <= 1:
            continue
        for person in people:
            if bool(person.get("alive", true)) and str(person.get("job", "")) == donor_job:
                person["job"] = desired_job
                person["goal"] = "work"
                person["memory"] = "reassigned to help the settlement"
                _log("%s برای رفع نیاز قلمرو شغلش را تغییر داد: %s ← %s" % [str(person.get("name", "ساکن")), _job_fa(donor_job), _job_fa(desired_job)])
                return

func _simulate_realm_systems() -> void:
    realm_tick_count += 1
    disease_risk = clampf(disease_risk + (0.18 if sanitation < 35.0 else -0.12) - float(hospital_level) * 0.04, 0.0, 100.0)
    crime = clampf(crime + (0.08 if unrest > 35.0 else -0.03) - float(law_level) * 0.015, 0.0, 100.0)
    happiness = clampf(50.0 + morale * 0.35 + loyalty * 0.15 - unrest * 0.3 - disease_risk * 0.2, 0.0, 100.0)
    stability = clampf(100.0 - unrest - crime * 0.5 - disease_risk * 0.2, 0.0, 100.0)
    loyalty = clampf(loyalty + (0.08 if food > population * 3.0 and happiness > 55.0 else -0.12), 0.0, 100.0)
    reputation = clampf(reputation + (0.03 if treaties > 0 else -0.01) + (0.02 if morale > 70.0 else -0.02), 0.0, 100.0)
    culture = clampf(culture + 0.015 + float(library_level) * 0.01 + (0.08 if festival_days > 0 else 0.0), 0.0, 100.0)
    education = clampf(education + float(library_level) * 0.025 + float(tech_level) * 0.005, 0.0, 100.0)
    fertility = clampf(50.0 + morale * 0.2 + food * 0.02 - disease_risk * 0.25, 0.0, 100.0)
    migration_pressure = clampf(float(population - housing_capacity) * 4.0 + unrest * 0.4 - reputation * 0.2, 0.0, 100.0)
    fish_stock = clampf(fish_stock + 0.08, 0.0, 100.0)
    if realm_tick_count % 288 == 0:
        dragon_age += 1
    dragon_maturity = clampf(float(dragon_age) * 3.0, 0.0, 100.0)
    dragon_bond = clampf(dragon_bond + (0.04 if food > 0.0 else -0.15), 0.0, 100.0)
    dragon_health = clampf(dragon_health - (0.1 if dragon_hunger > 80.0 else 0.0) + (0.12 if dragon_hunger < 30.0 else 0.0), 0.0, 100.0)
    army_morale = clampf(army_morale + (0.05 if threat < 35.0 else -0.12), 0.0, 100.0)
    training = clampf(training + float(military.size()) * 0.015, 0.0, 100.0)
    patrol_strength = clampf(float(tower_count) * 8.0 + float(military.size()) * 3.0 + float(law_level) * 2.0, 0.0, 100.0)
    scout_intel = clampf(scout_intel + (0.15 if randf() < 0.2 else 0.0), 0.0, 100.0)
    espionage = clampf(espionage + (0.08 if randf() < 0.12 else 0.0), 0.0, 100.0)
    road_quality = clampf(road_quality + (0.015 if wood >= 5.0 else -0.005), 0.0, 100.0)
    fortification = clampf(fortification + float(tower_count) * 0.004 - siege_damage * 0.003, 0.0, 100.0)
    fire_risk = clampf(fire_risk + (0.08 if weather == "Wind" or weather == "Storm" else -0.03) - float(law_level) * 0.005, 0.0, 100.0)
    bandit_risk = clampf(threat * 0.25 + crime * 0.3 - patrol_strength * 0.2, 0.0, 100.0)
    unrest = clampf(unrest + (0.15 if food < population * 2.0 else -0.06) + (0.05 if tax_rate > 20.0 else 0.0), 0.0, 100.0)
    dragon_treasure = maxf(0.0, dragon_treasure + (0.1 if dragon_bond > 60.0 and randf() < 0.03 else 0.0))
    wonder_progress = clampf(wonder_progress + (0.02 if wood > 20.0 and stone > 20.0 else 0.0), 0.0, 100.0)
    if festival_days > 0:
        festival_days -= 1
    if plague_days > 0:
        plague_days -= 1
    if realm_tick_count % 24 == 0:
        if food > 0.0 and granary_level > 0:
            food = maxf(0.0, food - 0.2 * float(granary_level))
        if randf() < fire_risk / 1000.0:
            wood = maxf(0.0, wood - 2.0)
            morale = maxf(0.0, morale - 1.0)
            _log("آتش‌سوزی کوچکی به چوب‌های انبار آسیب زد.")
        if randf() < bandit_risk / 1200.0:
            var stolen: float = minf(3.0, gold)
            gold -= stolen
            _log("راهزنان %.0f طلا از بازار دزدیدند." % stolen)
        if disease_risk > 60.0 and randf() < disease_risk / 500.0:
            plague_days = maxi(plague_days, 3)
            morale = maxf(0.0, morale - 2.0)
            _log("بیماری در خانه‌های شلوغ گسترش یافت؛ بهداشت و درمان را تقویت کنید.")
        if plague_days > 0:
            for person in people:
                if bool(person.get("alive", true)):
                    person["health"] = maxf(0.0, float(person.get("health", 100.0)) - 0.1 * (1.0 + disease_risk / 50.0))
        if quest_progress < day and randf() < 0.12:
            quest_progress = day
            achievement_points += 1
            _log("مأموریت قلمرو به‌روزرسانی شد: آبادی را تقویت و از مردم محافظت کنید.")
        if wonder_progress >= 100.0 and artifacts < 5:
            artifacts += 1
            wonder_progress = 0.0
            reputation = minf(100.0, reputation + 3.0)
            _log("بنای فرهنگی شگفت‌انگیز کامل شد و اثری باستانی پیدا شد.")


# Direct Godot port of the stateful systems in the original LibGDX game.
# Unlike the old event-only pulses, these values directly alter production and combat.
func _simulate_original_demon_systems(delta: float) -> void:
    var dt: float = clampf(delta, 0.0, 0.25)
    welfare_timer += dt
    if welfare_timer >= 8.0:
        welfare_timer = 0.0
        if population > 0 and (food < float(population) * 0.5 or water < float(population) * 0.5):
            dragon_temperament = maxf(0.0, dragon_temperament - 1.0)
        elif food > population and water > population:
            dragon_temperament = minf(100.0, dragon_temperament + 1.0)

    advanced_system_timer += dt
    if advanced_system_timer < 24.0:
        return
    advanced_system_timer = 0.0

    var season_name: String = ["Spring", "Summer", "Autumn", "Winter"][posmod(season, 4)]
    var forest_delta: float = 1.0
    if season_name == "Spring" and (weather == "Rain" or weather == "Clear"):
        forest_delta = 4.0
    elif season_name == "Summer" and weather == "Rain":
        forest_delta = 3.0
    elif season_name == "Winter":
        forest_delta = -2.0
    elif weather == "Storm":
        forest_delta = -3.0
    forest_health = clampf(forest_health + forest_delta, 8.0, 100.0)

    # Climate-driven soil moisture: rainfall replenishes the ground; summer heat dries it.
    if weather == "Rain":
        soil_moisture += 9.0
    elif weather == "Storm":
        soil_moisture += 5.0
    elif season_name == "Summer":
        soil_moisture -= 6.0
    elif season_name == "Winter":
        soil_moisture += 1.5
    else:
        soil_moisture -= 1.0
    soil_moisture = clampf(soil_moisture, 0.0, 100.0)

    # Workers and water actively reduce wildfire risk in the settlement's forest.
    var ecology_workers := 0
    for worker in people:
        if bool(worker.get("alive", true)) and str(worker.get("job", "")) in ["woodcutter", "builder", "guard"]:
            ecology_workers += 1
    if season_name == "Summer" and soil_moisture < 30.0:
        wildfire_risk += 8.0
    elif season_name == "Summer" and soil_moisture < 50.0:
        wildfire_risk += 3.0
    if weather == "Wind":
        wildfire_risk += 3.0
    elif weather == "Rain" or weather == "Storm":
        wildfire_risk -= 12.0
    if ecology_workers >= 3 and water >= 5.0:
        wildfire_risk -= 4.0
    wildfire_risk = clampf(wildfire_risk, 0.0, 100.0)

    if soil_moisture < 15.0:
        forest_health = maxf(8.0, forest_health - 2.0)
        food = maxf(0.0, food - 1.0)
        _log("خشکسالی: خشکی خاک سلامت جنگل و برداشت محصول را کاهش می‌دهد.")
    elif soil_moisture >= 60.0 and season_name in ["Spring", "Summer"]:
        food += 1.0

    if wildfire_risk >= 70.0 and forest_health > 8.0:
        wildfire_events += 1
        if ecology_workers >= 3 and water >= 8.0:
            water = maxf(0.0, water - 8.0)
            forest_health = maxf(8.0, forest_health - 3.0)
            wildfire_risk = 18.0
            _log("کارگران آتش جنگل را مهار کردند؛ ۸ واحد آب مصرف شد.")
        else:
            forest_health = maxf(8.0, forest_health - 16.0)
            wildfire_risk = 25.0
            morale = maxf(0.0, morale - 3.0)
            _log("آتش در جنگل خشک گسترش یافت و به درختان آسیب زد.")
    elif wildfire_risk >= 45.0:
        _log("هشدار آتش‌سوزی: خشکی هوا خطر آتش‌گرفتن جنگل را بالا برده است.")

    var forest_factor: float = 1.0
    if forest_health < 30.0:
        forest_factor = 0.1
    elif forest_health < 50.0:
        forest_factor = 0.35
    elif forest_health < 75.0:
        forest_factor = 0.65
    var woodcutters: int = 0
    for person in people:
        if bool(person.get("alive", true)) and str(person.get("job", "")) == "woodcutter":
            woodcutters += 1
    var wood_yield: float = 0.0
    if woodcutters >= 4:
        wood_yield = maxf(1.0, float(woodcutters) / 10.0 * forest_factor)
    wood += wood_yield

    var shortage: bool = food < maxf(8.0, float(population) * 0.5) or water < maxf(8.0, float(population) * 0.5)
    if shortage:
        happiness = maxf(0.0, happiness - 3.0)
        morale = maxf(0.0, morale - 1.0)
    elif food > population and water > population:
        happiness = minf(100.0, happiness + 2.0)

    var enemies_near: bool = threat > 15.0
    if food < maxf(5.0, float(population) / 3.0):
        dragon_temperament = maxf(0.0, dragon_temperament - 5.0)
    elif enemies_near and food > 10.0:
        dragon_temperament = minf(100.0, dragon_temperament + 4.0)
    elif season_name == "Spring":
        dragon_temperament = minf(100.0, dragon_temperament + 1.0)

    if threat > 0.0 and tower_count >= 3:
        enemy_adaptation = minf(100.0, enemy_adaptation + 2.0)
    else:
        enemy_adaptation = maxf(0.0, enemy_adaptation - 1.0)

    if enemies_near and dragon_temperament >= 45.0 and dragon_count > 0:
        threat = maxf(0.0, threat - (2.0 + dragon_temperament / 30.0))
    if enemies_near and enemy_adaptation >= 35.0 and tower_count >= 3:
        siege_damage = minf(100.0, siege_damage + 1.0)

    if realm_tick_count % 24 == 0:
        water = maxf(0.0, water - float(population) * 0.25)
    if forest_health < 30.0 and realm_tick_count % 12 == 0:
        _log("جنگل زنده: تولید چوب کم شده؛ قطع درختان را کاهش دهید تا جنگل احیا شود.")
    elif wood_yield > 0.0 and forest_health >= 75.0:
        _log("جنگل زنده: بازده پایدار چوب %.1f واحد افزایش یافت." % wood_yield)
    if enemy_adaptation >= 35.0 and enemies_near:
        _log("دشمن سازگار شد و برای مقابله با برج‌های دفاعی تاکتیکش را تغییر داد.")
    if dragon_temperament >= 70.0 and enemies_near:
        _log("خلق‌وخوی اژدها: اژدها جسور شده و به مهاجمان نزدیک فشار می‌آورد.")

func _new_day() -> void:
    day += 1
    _simulate_factions_daily()
    _simulate_weather()
    _simulate_births_and_aging()
    _simulate_military()
    _simulate_siege()
    if day % 8 == 0:
        season = (season + 1) % 4
        _log("فصل تغییر کرد: " + ["بهار", "تابستان", "پاییز", "زمستان"][season])
    if food >= population * 2.0:
        food -= population * 2.0
        morale = minf(100.0, morale + 1.0)
    else:
        morale = maxf(0.0, morale - 8.0)
        for person in people:
            if person.alive:
                person.hunger = minf(100.0, person.hunger + 18.0)
        _log("کمبود غذا! ساکنان گرسنه‌اند.")
    if day % 12 == 0 and population < 40 and food > population * 5.0 and morale > 55.0:
        _add_resident("ساکن تازه", "farmer", 18, "صبور")
        food -= 5.0
        _log("ساکن تازه‌ای به آبادی پیوست.")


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
        _log("کودکی در آبادی به دنیا آمد.")
    for person in people:
        if person.alive:
            person["age"] = int(person.get("age", 18)) + 1
            if int(person["age"]) >= 85 and randf() < 0.2:
                person["alive"] = false
                _log("%s بر اثر کهولت سن درگذشت." % person.get("name", "ساکن"))

func _simulate_weather() -> void:
    if day % 3 == 0:
        weather = ["Clear", "Rain", "Wind", "Fog", "Storm"][randi_range(0, 4)]
        if weather == "Storm":
            morale = maxf(0.0, morale - 1.0)
            _log("هوای طوفانی سرعت کار آبادی را کاهش می‌دهد.")
        elif weather == "Rain":
            food += 2.0
            _log("باران برداشت محصول را افزایش داد.")
        elif weather == "Fog":
            threat = minf(100.0, threat + 2.0)
            _log("مه دید مرزها را کاهش داده است.")

func _simulate_factions_daily() -> void:
    for faction in faction_state.keys():
        var state: Dictionary = faction_state[faction]
        state["food"] = maxf(0.0, float(state["food"]) + float(state["population"]) * 0.25 - float(state["population"]) * 0.18)
        state["wood"] = maxf(0.0, float(state["wood"]) + 1.0)
        state["army"] = mini(30, int(state["army"]) + (1 if day % 10 == 0 and float(diplomacy[faction]) < 30.0 else 0))
        if float(diplomacy[faction]) < 15.0 and not bool(state["at_war"]):
            state["at_war"] = true
            _log("%s به قلمرو ما اعلان جنگ کرد." % _faction_fa(faction))
        elif float(diplomacy[faction]) > 65.0 and bool(state["at_war"]):
            state["at_war"] = false
            _log("با %s پیمان صلح بسته شد." % _faction_fa(faction))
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
        _log("محاصرهٔ دشمن به دیوارهای بیرونی آسیب زد.")
    elif siege_damage > 0.0 and wood >= 2.0 and stone >= 1.0 and randf() < 0.2:
        wood -= 2.0
        stone -= 1.0
        siege_damage = maxf(0.0, siege_damage - 3.0)
        _log("کارگران دیوارهای آسیب‌دیده را تعمیر کردند.")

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
    # Civic buildings provide persistent effects to the living simulation.
    if hospital_level > 0:
        disease_risk = maxf(0.0, disease_risk - 0.025 * float(hospital_level))
        for resident in people:
            if bool(resident.get("alive", true)) and float(resident.get("health", 100.0)) < 100.0:
                resident["health"] = minf(100.0, float(resident.get("health", 100.0)) + 0.04 * float(hospital_level))
    if library_level > 0:
        education = minf(100.0, education + 0.015 * float(library_level))
    if market_level > 0 and realm_tick_count % 3 == 0:
        gold += 0.08 * float(market_level)
    if blacksmith_level > 0 and realm_tick_count % 4 == 0:
        training = minf(100.0, training + 0.12 * float(blacksmith_level))
    if granary_level > 0 and realm_tick_count % 12 == 0 and food > 0.0:
        food = maxf(0.0, food - 0.01 * float(granary_level))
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
                    _log("دیدبان با خبر یک فرصت تجاری برگشت.")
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
        _log("اژدها در آشیانه تخم گذاشت.")
    if dragon_eggs > 0 and day % 28 == 0:
        dragon_eggs -= 1
        dragon_count += 1
        _log("بچه‌اژدها از تخم بیرون آمد.")

func _simulate_threat() -> void:
    if randf() < 0.015:
        threat = minf(100.0, threat + randf_range(3.0, 10.0))
        _log("دیدبان‌ها حرکت نیروها نزدیک مرز را گزارش کردند.")
    if threat > 65.0 and randf() < 0.08:
        if wood >= 5.0:
            wood -= 5.0
            threat = maxf(0.0, threat - 12.0)
            _log("نگهبانان دفاع بیرونی را تقویت کردند.")
        else:
            morale = maxf(0.0, morale - 5.0)
            _log("مهاجمان آبادی را تهدید کردند؛ چوب دفاعی کافی نیست.")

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
        "well":
            if wood < 8.0 or stone < 12.0:
                return false
            wood -= 8.0
            stone -= 12.0
            water = minf(100.0, water + 15.0)
            sanitation = minf(100.0, sanitation + 3.0)
        "hospital":
            if wood < 20.0 or stone < 25.0 or gold < 8.0:
                return false
            wood -= 20.0
            stone -= 25.0
            gold -= 8.0
            hospital_level += 1
            disease_risk = maxf(0.0, disease_risk - 8.0)
        "library":
            if wood < 18.0 or stone < 12.0 or gold < 5.0:
                return false
            wood -= 18.0
            stone -= 12.0
            gold -= 5.0
            library_level += 1
            education = minf(100.0, education + 3.0)
        "market":
            if wood < 16.0 or stone < 8.0:
                return false
            wood -= 16.0
            stone -= 8.0
            market_level += 1
        "blacksmith":
            if wood < 12.0 or stone < 20.0 or gold < 6.0:
                return false
            wood -= 12.0
            stone -= 20.0
            gold -= 6.0
            blacksmith_level += 1
            weapon_level += 1
            armor_level += 1
        "granary":
            if wood < 14.0 or stone < 8.0:
                return false
            wood -= 14.0
            stone -= 8.0
            granary_level += 1
        "wall":
            if wood < 4.0 or stone < 10.0:
                return false
            wood -= 4.0
            stone -= 10.0
            fortification = minf(100.0, fortification + 5.0)
        _:
            return false
    _log("ساخت‌وساز تکمیل شد: " + _building_fa(building))
    return true


func invest_in_realm(system_name: String) -> bool:
    var wood_cost: float = 0.0
    var stone_cost: float = 0.0
    var gold_cost: float = 0.0
    var food_cost: float = 0.0
    match system_name:
        "sanitation": wood_cost = 8.0; stone_cost = 4.0
        "housing": wood_cost = 15.0; stone_cost = 5.0
        "trade_route": wood_cost = 5.0; gold_cost = 8.0
        "road": wood_cost = 10.0; stone_cost = 2.0
        "fortification": wood_cost = 8.0; stone_cost = 12.0
        "library": wood_cost = 12.0; gold_cost = 10.0
        "hospital": wood_cost = 10.0; stone_cost = 10.0
        "granary": wood_cost = 12.0; stone_cost = 4.0
        "blacksmith": wood_cost = 15.0; stone_cost = 8.0
        "market": wood_cost = 10.0; gold_cost = 5.0
        "irrigation": wood_cost = 8.0; stone_cost = 6.0
        "festival": gold_cost = 8.0
        "livestock": food_cost = 5.0
        "fishing": wood_cost = 6.0; gold_cost = 2.0
        "harbor": wood_cost = 20.0; stone_cost = 10.0
        "spy_network": gold_cost = 15.0
        "dragon_training": food_cost = 8.0; gold_cost = 5.0
        "tax_relief": gold_cost = 5.0
        "raise_taxes": gold_cost = 0.0
        "law": gold_cost = 12.0
        "armor": stone_cost = 12.0; gold_cost = 10.0
        "siege_engine": wood_cost = 20.0; stone_cost = 15.0
        "treaty": gold_cost = 10.0
        "scouts": gold_cost = 6.0
        "trap": wood_cost = 10.0; stone_cost = 2.0
        "artifact": gold_cost = 20.0
        _:
            return false
    if wood < wood_cost or stone < stone_cost or gold < gold_cost or food < food_cost:
        return false
    wood -= wood_cost
    stone -= stone_cost
    gold -= gold_cost
    food -= food_cost
    match system_name:
        "sanitation": sanitation = minf(100.0, sanitation + 25.0)
        "housing": housing_capacity += 6
        "trade_route": trade_routes += 1; treaties += 1; reputation = minf(100.0, reputation + 2.0)
        "road": road_quality = minf(100.0, road_quality + 20.0)
        "fortification": fortification = minf(100.0, fortification + 20.0)
        "library": library_level += 1
        "hospital": hospital_level += 1
        "granary": granary_level += 1
        "blacksmith": blacksmith_level += 1
        "market": market_level += 1
        "irrigation": irrigation_level += 1
        "festival": festival_days = 3; morale = minf(100.0, morale + 8.0)
        "livestock": livestock += 2
        "fishing": fish_stock = minf(100.0, fish_stock + 25.0)
        "harbor": harbor_level += 1; trade_routes += 1
        "spy_network": espionage = minf(100.0, espionage + 30.0); scout_intel = minf(100.0, scout_intel + 15.0)
        "dragon_training": dragon_bond = minf(100.0, dragon_bond + 15.0); dragon_health = minf(100.0, dragon_health + 5.0)
        "tax_relief": tax_rate = maxf(0.0, tax_rate - 5.0); unrest = maxf(0.0, unrest - 5.0)
        "raise_taxes": tax_rate = minf(40.0, tax_rate + 5.0); gold += 5.0; unrest = minf(100.0, unrest + 4.0)
        "law": law_level = mini(law_level + 1, 5); crime = maxf(0.0, crime - 5.0)
        "armor": armor_level = mini(armor_level + 1, 6); army_morale = minf(100.0, army_morale + 5.0)
        "siege_engine": siege_engines += 1
        "treaty": treaties += 1; reputation = minf(100.0, reputation + 4.0)
        "scouts": scout_intel = minf(100.0, scout_intel + 20.0); espionage = minf(100.0, espionage + 5.0)
        "trap": trap_count += 2; threat = maxf(0.0, threat - 3.0)
        "artifact": artifacts += 1; achievement_points += 2
    _log("طرح قلمرو تکمیل شد: " + _project_fa(system_name) + ".")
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
    _log("فناوری پیشرفت کرد: %s." % era_name())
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
    _log("تجارت انجام شد: %s در برابر %s." % [_resource_fa(give), _resource_fa(receive)])
    return true

func cycle_job() -> void:
    if people.is_empty():
        return
    job_cursor = (job_cursor + 1) % JOBS.size()
    for i in range(people.size()):
        if people[i].alive:
            people[i].job = JOBS[(i + job_cursor) % JOBS.size()]
    _log("وظایف کاری ساکنان دوباره تقسیم شد.")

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
    _log("قلمرو %s فتح شد و سرزمین ما گسترش یافت." % _faction_fa(faction))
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
    _log("اژدها به نیروهای دشمن در آن سوی مرز حمله کرد.")
    return true

func negotiate() -> void:
    for faction in diplomacy.keys():
        diplomacy[faction] = clampf(float(diplomacy[faction]) + randf_range(3.0, 8.0), 0.0, 100.0)
    gold = maxf(0.0, gold - 2.0)
    _log("فرستادگان با قلمروهای همسایه مذاکره کردند.")

func diplomacy_summary() -> String:
    var parts: Array[String] = []
    for faction in diplomacy.keys():
        var faction_fa := "دژ شمالی" if str(faction) == "Northhold" else "درهٔ خاکستر" if str(faction) == "Ashvale" else str(faction)
        parts.append("%s: %d٪" % [faction_fa, int(diplomacy[faction])])
    return " | ".join(parts)

func era_name() -> String:
    return ERAS[mini(maxi(tech_level - 1, 0), ERAS.size() - 1)]

func has_variable_resource(resource: String) -> bool:
    return resource in ["food", "wood", "stone", "gold"]

func summary() -> String:
    var weather_fa := {"Clear": "آفتابی", "Rain": "بارانی", "Storm": "طوفانی", "Wind": "بادی", "Snow": "برفی"}.get(weather, weather)
    return "روز %d | جمعیت %d | غذا %.0f | چوب %.0f | سنگ %.0f | طلا %.0f | %s | اژدها %d | قلمرو %d | مزرعه %d | معدن %d | هوا: %s" % [day, population, food, wood, stone, gold, era_name(), dragon_count, territory_count, farm_count, mine_count, weather_fa]

func _log(message: String) -> void:
    event_log.append("روز %d: %s" % [day, _translate_event(message)])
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
        "event_log": event_log.duplicate(),
        "realm_state": {
            "reputation": reputation,
            "culture": culture,
            "education": education,
            "disease_risk": disease_risk,
            "sanitation": sanitation,
            "crime": crime,
            "loyalty": loyalty,
            "stability": stability,
            "happiness": happiness,
            "housing_capacity": housing_capacity,
            "livestock": livestock,
            "fish_stock": fish_stock,
            "trade_routes": trade_routes,
            "road_quality": road_quality,
            "fortification": fortification,
            "trap_count": trap_count,
            "scout_intel": scout_intel,
            "quest_progress": quest_progress,
            "active_quest_index": active_quest_index,
            "quest_completed": quest_completed,
            "quest_reward_claimed": quest_reward_claimed,
            "achievement_points": achievement_points,
            "dragon_bond": dragon_bond,
            "dragon_health": dragon_health,
            "dragon_age": dragon_age,
            "dragon_maturity": dragon_maturity,
            "dragon_treasure": dragon_treasure,
            "army_morale": army_morale,
            "training": training,
            "weapon_level": weapon_level,
            "armor_level": armor_level,
            "siege_engines": siege_engines,
            "patrol_strength": patrol_strength,
            "treaties": treaties,
            "espionage": espionage,
            "festival_days": festival_days,
            "library_level": library_level,
            "hospital_level": hospital_level,
            "granary_level": granary_level,
            "blacksmith_level": blacksmith_level,
            "market_level": market_level,
            "harbor_level": harbor_level,
            "irrigation_level": irrigation_level,
            "fertility": fertility,
            "migration_pressure": migration_pressure,
            "plague_days": plague_days,
            "fire_risk": fire_risk,
            "bandit_risk": bandit_risk,
            "law_level": law_level,
            "tax_rate": tax_rate,
            "unrest": unrest,
            "artifacts": artifacts,
            "wonder_progress": wonder_progress,
            "realm_tick_count": realm_tick_count,
            "water": water,
            "forest_health": forest_health,
            "soil_moisture": soil_moisture,
            "wildfire_risk": wildfire_risk,
            "wildfire_events": wildfire_events,
            "dragon_temperament": dragon_temperament,
            "enemy_adaptation": enemy_adaptation,
            "advanced_system_timer": advanced_system_timer,
            "welfare_timer": welfare_timer,
            "last_offline_unix": last_offline_unix,
            "idea_systems": idea_systems.to_save_data()
        }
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
    var realm_state = data.get("realm_state", {})
    if realm_state is Dictionary:
        for key in realm_state.keys():
            if ["water", "forest_health", "soil_moisture", "wildfire_risk", "wildfire_events", "dragon_temperament", "enemy_adaptation", "advanced_system_timer", "welfare_timer", "last_offline_unix", "reputation","culture","education","disease_risk","sanitation","crime","loyalty","stability","happiness","housing_capacity","livestock","fish_stock","trade_routes","road_quality","fortification","trap_count","scout_intel","quest_progress","active_quest_index","quest_completed","quest_reward_claimed","achievement_points","dragon_bond","dragon_health","dragon_age","dragon_maturity","dragon_treasure","army_morale","training","weapon_level","armor_level","siege_engines","patrol_strength","treaties","espionage","festival_days","library_level","hospital_level","granary_level","blacksmith_level","market_level","harbor_level","irrigation_level","fertility","migration_pressure","plague_days","fire_risk","bandit_risk","law_level","tax_rate","unrest","artifacts","wonder_progress","realm_tick_count"].has(str(key)):
                set(str(key), realm_state[key])
    if realm_state is Dictionary and realm_state.get("idea_systems", {}) is Dictionary:
        idea_systems.load_save_data(realm_state["idea_systems"])
    population = 0
    for person in people:
        if bool(person.get("alive", true)):
            population += 1
    return true


func quest_title() -> String:
    var titles := [
        "انبار پُر: غذا را به ۱۵۰ واحد برسان",
        "آبادی‌سازی: خانه‌ها را به ۳ برسان",
        "رشد جمعیت: جمعیت را به ۸ نفر برسان",
        "نگهبانی: دو برج دفاعی بساز",
        "پیوند اژدها: دو اژدها داشته باش",
        "گسترش قلمرو: یک قلمرو دیگر فتح کن",
        "بازار ثروتمند: ۵۰ طلا ذخیره کن"
    ]
    return titles[active_quest_index % titles.size()]

func quest_progress_text() -> String:
    var current := 0.0
    var target := 1.0
    match active_quest_index % 7:
        0:
            current = food
            target = 150.0
        1:
            current = house_count
            target = 3.0
        2:
            current = population
            target = 8.0
        3:
            current = tower_count
            target = 2.0
        4:
            current = dragon_count
            target = 2.0
        5:
            current = territory_count
            target = 2.0
        6:
            current = gold
            target = 50.0
    return "%.0f از %.0f" % [minf(current, target), target]

func _update_quest() -> void:
    if quest_completed:
        return
    var complete := false
    match active_quest_index % 7:
        0: complete = food >= 150.0
        1: complete = house_count >= 3
        2: complete = population >= 8
        3: complete = tower_count >= 2
        4: complete = dragon_count >= 2
        5: complete = territory_count >= 2
        6: complete = gold >= 50.0
    if complete:
        quest_completed = true
        _log("مأموریت تکمیل شد: " + quest_title() + "؛ برای دریافت پاداش دکمهٔ مأموریت را بزنید.")

func claim_quest_reward() -> bool:
    _update_quest()
    if not quest_completed or quest_reward_claimed:
        return false
    food += 20.0
    wood += 15.0
    stone += 10.0
    gold += 12.0
    achievement_points += 1
    quest_reward_claimed = true
    _log("پاداش مأموریت دریافت شد: غذا، چوب، سنگ، طلا و یک امتیاز دستاورد.")
    active_quest_index = (active_quest_index + 1) % 7
    quest_completed = false
    quest_reward_claimed = false
    _update_quest()
    return true

func _resource_fa(resource: String) -> String:
    return {"food":"غذا","wood":"چوب","stone":"سنگ","gold":"طلا","water":"آب"}.get(resource, resource)

func _faction_fa(faction: String) -> String:
    return {"Northhold":"دژ شمالی","Ashvale":"درهٔ خاکستر"}.get(faction, faction)

func _building_fa(building: String) -> String:
    return {"house":"خانه","farm":"مزرعه","tower":"برج نگهبانی","mine":"معدن","barracks":"پادگان","dragon_nest":"آشیانهٔ اژدها"}.get(building, building)

func _project_fa(project: String) -> String:
    var names := {
        "sanitation":"بهداشت عمومی","housing":"گسترش خانه‌ها","trade_route":"مسیر تجاری","road":"جاده‌سازی",
        "fortification":"استحکامات","library":"کتابخانه","hospital":"بیمارستان","granary":"انبار غله",
        "blacksmith":"آهنگری","market":"بازار","irrigation":"آبیاری","festival":"جشنواره","livestock":"دامداری",
        "fishing":"ماهیگیری","harbor":"بندر","law":"قانون‌گذاری","armor":"زره‌سازی","siege_engine":"ماشین محاصره",
        "treaty":"پیمان","scouts":"دیدبان‌ها","spy_network":"شبکهٔ جاسوسی","trap":"تله‌های دفاعی",
        "dragon_training":"آموزش اژدها","tax_relief":"کاهش مالیات","raise_taxes":"افزایش مالیات","artifact":"پژوهش آثار باستانی"
    }
    return str(names.get(project, project.replace("_", " ")))

func _translate_event(message: String) -> String:
    var replacements := {
        "A dragon laid an egg in its nest.": "اژدها در آشیانه تخم گذاشت.",
        "A dragon hatchling emerged.": "بچه‌اژدها از تخم بیرون آمد.",
        "A child was born into the settlement.": "کودکی در آبادی به دنیا آمد.",
        "A new resident joined the settlement.": "ساکن تازه‌ای به آبادی پیوست.",
        "Food shortage! Villagers are hungry.": "کمبود غذا! ساکنان گرسنه‌اند.",
        "Scouts reported movement near the border.": "دیدبان‌ها حرکت نیروها نزدیک مرز را گزارش کردند.",
        "The guards reinforced the outer defenses.": "نگهبانان دفاع بیرونی را تقویت کردند.",
        "Raiders threatened the settlement; defenses are short on wood.": "مهاجمان آبادی را تهدید کردند؛ چوب دفاعی کافی نیست.",
        "The dragon attacked hostile forces across the border.": "اژدها به نیروهای دشمن در آن سوی مرز حمله کرد.",
        "Envoys negotiated with neighboring factions.": "فرستادگان با قلمروهای همسایه مذاکره کردند.",
        "Work roles reassigned.": "وظایف کاری ساکنان دوباره تقسیم شد.",
        "A cultural wonder was completed; an artifact was discovered.": "بنای فرهنگی شگفت‌انگیز کامل شد و اثری باستانی پیدا شد.",
        "A small settlement fire damaged stored timber.": "آتش‌سوزی کوچکی به چوب‌های انبارشده آسیب زد.",
        "Bandits stole %.0f gold from the market.": "راهزنان %.0f طلا از بازار دزدیدند.",
        "Construction completed: house": "ساخت خانه کامل شد",
        "Construction completed: farm": "ساخت مزرعه کامل شد",
        "Construction completed: tower": "ساخت برج کامل شد",
        "Construction completed: mine": "ساخت معدن کامل شد",
        "Construction completed: barracks": "ساخت پادگان کامل شد",
        "Technology advanced:": "فناوری پیشرفت کرد:",
        "Trade completed: wood for gold.": "تجارت انجام شد: چوب در برابر طلا.",
        "The realm conquered": "قلمرو فتح کرد:",
        "Season changed: Spring": "فصل تغییر کرد: بهار",
        "Season changed: Summer": "فصل تغییر کرد: تابستان",
        "Season changed: Autumn": "فصل تغییر کرد: پاییز",
        "Season changed: Winter": "فصل تغییر کرد: زمستان",
        "Drought: dry soil is reducing forest health and harvest.": "خشکسالی: خشکی خاک سلامت جنگل و برداشت محصول را کاهش می‌دهد.",
        "Wildfire warning: dry conditions are raising forest-fire risk.": "هشدار آتش‌سوزی: خشکی هوا خطر آتش‌گرفتن جنگل را بالا برده است.",
        "Wildfire spread through the dry forest and damaged woodland.": "آتش در جنگل خشک گسترش یافت و به درختان آسیب زد.",
        "Forest fire contained by workers; 8 water used.": "کارگران آتش جنگل را مهار کردند؛ ۸ واحد آب مصرف شد."
    }
    for english in replacements:
        if message.begins_with(str(english)):
            return str(replacements[english]) + message.trim_prefix(str(english))
    return message
