package com.demon.realm

import kotlin.math.max

/**
 * Stateful simulation mechanics (not just event text): woodland regeneration,
 * population welfare, dragon temperament, and enemy adaptation.
 * Returned deltas are applied to the live economy/combat state by DemonGame.
 */
internal data class AdvancedRealmPulse(
    val wood: Int = 0,
    val happiness: Int = 0,
    val castleDamage: Int = 0,
    val enemyDamage: Int = 0,
    val food: Int = 0,
    val water: Int = 0,
    val message: String
)

internal class DemonAdvancedSystems {
    private var timer = 0f
    private var welfareTimer = 0f
    var forestHealth: Int = 82
        private set
    var dragonTemperament: Int = 64
        private set
    var enemyAdaptation: Int = 0
        private set
    var soilMoisture: Int = 62
        private set
    var wildfireRisk: Int = 8
        private set
    var wildfireEvents: Int = 0
        private set

    fun restore(
        forest: Int,
        temperament: Int,
        adaptation: Int,
        moisture: Int = 62,
        fireRisk: Int = 8,
        fireEvents: Int = 0
    ) {
        forestHealth = forest.coerceIn(0, 100)
        dragonTemperament = temperament.coerceIn(0, 100)
        enemyAdaptation = adaptation.coerceIn(0, 100)
        soilMoisture = moisture.coerceIn(0, 100)
        wildfireRisk = fireRisk.coerceIn(0, 100)
        wildfireEvents = fireEvents.coerceAtLeast(0)
    }

    fun advance(
        delta: Float,
        season: String,
        weather: String,
        workers: Int,
        population: Int,
        food: Int,
        water: Int,
        enemyCount: Int,
        towerCount: Int,
        dragonNearEnemy: Boolean
    ): AdvancedRealmPulse? {
        val dt = delta.coerceIn(0f, .25f)
        welfareTimer += dt
        if (welfareTimer >= 8f) {
            welfareTimer = 0f
            if (population > 0 && (food < population / 2 || water < population / 2)) {
                dragonTemperament = (dragonTemperament - 1).coerceAtLeast(0)
            } else if (food > population && water > population) {
                dragonTemperament = (dragonTemperament + 1).coerceAtMost(100)
            }
        }

        timer += dt
        if (timer < 24f) return null
        timer = 0f

        // Forest ecology starts with a real water balance and wildfire feedback loop.
        val moistureDelta = when {
            weather == "بارانی" -> 14
            weather == "طوفانی" -> if (season == "تابستان") 3 else 7
            season == "تابستان" -> -9
            season == "زمستان" -> 2
            else -> -2
        }
        soilMoisture = (soilMoisture + moistureDelta).coerceIn(0, 100)

        val forestDelta = when {
            soilMoisture < 20 -> -4
            season == "بهار" && (weather == "بارانی" || weather == "آرام") -> 4
            season == "تابستان" && weather == "بارانی" -> 3
            season == "زمستان" -> -2
            weather == "طوفانی" -> -3
            else -> 1
        }
        forestHealth = (forestHealth + forestDelta).coerceIn(8, 100)

        val dryHotWeather = season == "تابستان" && soilMoisture < 45 &&
            weather != "بارانی" && weather != "طوفانی"
        wildfireRisk = when {
            weather == "بارانی" -> (wildfireRisk - 18).coerceAtLeast(0)
            dryHotWeather -> (wildfireRisk + if (soilMoisture < 25) 14 else 8).coerceAtMost(100)
            workers >= 6 && water >= max(8, population / 2) -> (wildfireRisk - 5).coerceAtLeast(0)
            else -> (wildfireRisk - 1).coerceAtLeast(0)
        }

        var waterDelta = 0
        var wildfireMessage = ""
        if (wildfireRisk >= 70 && forestHealth > 8) {
            val canSuppress = workers >= 6 && water >= max(8, population / 2)
            wildfireEvents++
            if (canSuppress) {
                waterDelta = -5
                forestHealth = (forestHealth - 3).coerceAtLeast(8)
                wildfireRisk = 18
                wildfireMessage = "آتش‌بانان جنگل: کارگران با مصرف ۵ واحد آب آتش را مهار کردند؛ پوشش جنگل تا حد زیادی حفظ شد."
            } else {
                forestHealth = (forestHealth - 16).coerceAtLeast(8)
                wildfireRisk = 28
                wildfireMessage = "آتش‌سوزی جنگل: خشکی و کمبود نیروی مهار باعث نابودی بخشی از جنگل شد؛ کارگران و ذخیرهٔ آب را تقویت کن."
            }
        }
        val forestFactor = when {
            forestHealth >= 75 -> 1.0
            forestHealth >= 50 -> .65
            forestHealth >= 30 -> .35
            else -> .1
        }
        val woodYield = if (workers >= 4) max(1, (workers / 10.0 * forestFactor).toInt()) else 0

        // Soil moisture now affects the food economy too, rather than only a status message.
        val foodDelta = when {
            workers < 4 -> 0
            soilMoisture < 15 -> -2
            soilMoisture >= 55 && (season == "بهار" || season == "تابستان") -> 2
            soilMoisture >= 30 -> 1
            else -> 0
        }
        val shortage = food + foodDelta < max(8, population / 2) || water + waterDelta < max(8, population / 2)
        val comfort = food > population && water > population
        val welfareDelta = when {
            shortage -> -3
            comfort -> 2
            else -> 0
        }

        dragonTemperament = when {
            food < max(5, population / 3) -> (dragonTemperament - 5).coerceAtLeast(0)
            dragonNearEnemy && food > 10 -> (dragonTemperament + 4).coerceAtMost(100)
            else -> (dragonTemperament + if (season == "بهار") 1 else 0).coerceAtMost(100)
        }

        if (enemyCount > 0 && towerCount >= 3) {
            enemyAdaptation = (enemyAdaptation + 2).coerceAtMost(100)
        } else {
            enemyAdaptation = (enemyAdaptation - 1).coerceAtLeast(0)
        }
        val enemyDamage = if (enemyCount > 0 && dragonNearEnemy && dragonTemperament >= 45) {
            2 + dragonTemperament / 30
        } else 0
        val castleDamage = if (enemyCount > 0 && enemyAdaptation >= 35 && towerCount >= 3) 1 else 0

        val message = when {
            wildfireMessage.isNotEmpty() -> wildfireMessage
            shortage -> "سامانهٔ رفاه: کمبود غذا یا آب رضایت مردم را پایین آورد؛ انبارها را تقویت کن."
            soilMoisture < 20 -> "خشکسالی: رطوبت خاک به $soilMoisture% رسیده و باززایی جنگل کند شده است."
            wildfireRisk >= 55 -> "هشدار محیط‌زیست: خطر آتش‌سوزی جنگل $wildfireRisk% است؛ در تابستان کارگر و آب کافی نگه دار."
            forestHealth < 30 -> "بوم‌شناسی جنگل: منابع چوب رو به پایان است؛ تولید کاهش یافته و جنگل به زمان باززایی نیاز دارد."
            forestHealth >= 85 && woodYield > 0 -> "جنگل زنده: باززایی طبیعی خوب است؛ کارگران $woodYield چوب پایدار جمع‌آوری کردند."
            enemyAdaptation >= 35 && castleDamage > 0 -> "هوش دشمن: مهاجمان دفاع برج‌محور را یاد گرفته‌اند و به سازه‌ها فشار می‌آورند."
            dragonNearEnemy && dragonTemperament >= 45 && enemyDamage > 0 -> "خلق‌وخوی اژدها: اژدهای جسور به نبرد پیوست و به مهاجمان آسیب زد."
            else -> "جهان زنده: جنگل $forestHealth%، رطوبت خاک $soilMoisture%، خطر آتش $wildfireRisk%، اژدها $dragonTemperament%، سازگاری دشمن $enemyAdaptation%."
        }
        return AdvancedRealmPulse(
            wood = woodYield,
            food = foodDelta,
            happiness = welfareDelta,
            castleDamage = castleDamage,
            enemyDamage = enemyDamage,
            water = waterDelta,
            message = message
        )
    }
}
