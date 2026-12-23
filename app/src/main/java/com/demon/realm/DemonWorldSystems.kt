package com.demon.realm

import kotlin.random.Random

/**
 * Event prototype layer for 30 planned world themes.
 * Each tick currently emits a resource/status pulse; entries here are NOT proof that
 * every named theme has a complete world mechanic or visible in-world implementation.
 * Full mechanics must be tracked and verified separately.
 */
internal data class WorldPulse(
    val message: String,
    val food: Int = 0,
    val water: Int = 0,
    val wood: Int = 0,
    val stone: Int = 0,
    val iron: Int = 0,
    val gold: Int = 0,
    val happiness: Int = 0,
    val research: Int = 0,
    val army: Int = 0,
    val castleHp: Int = 0,
    val enemyDamage: Int = 0,
    val people: Int = 0,
    val allies: Int = 0,
    val reputation: Int = 0,
    val artifacts: Int = 0,
    val quest: Int = 0
)

internal class DemonWorldSystems {
    private var timer = 0f
    private var eventIndex = 0
    private var historyTicks = 0
    private var forestHealth = 100
    private var dragonBond = 0
    private var rivalPressure = 0
    private var refugeePressure = 0
    private var tradeRouteHealth = 100
    private var roadHealth = 100
    private var rumorLevel = 0
    private var eclipseCooldown = 0
    private val lastEvents = ArrayDeque<Int>()

    // These are event themes. Several currently resolve to abstract pulses rather than full mechanics.
    private val systemNames = listOf(
        "تمدن مدفون", "اقلیم و فصل‌ها", "آثار نبرد", "تاریخ قلمروها", "بازسازی شهرها",
        "زادآوری اژدها", "قلمرو اژدها", "خلق‌وخوی اژدها", "دفاع ضد اژدها", "فسیل اژدها",
        "تدارکات جنگ", "گلوگاه‌های زمین", "مهندسی محاصره", "فرماندهان تاکتیکی", "پناهندگان جنگ",
        "زندگی روزمره مردم", "جشن‌های محلی", "شایعه و اطلاعات غلط", "جاسوسان مستقل", "بحران جانشینی",
        "ارتفاعات زمین", "پل‌ها و جاده‌ها", "دنیای زیرزمینی", "تجارت دریایی", "سرزمین ناشناخته",
        "رویدادهای کیهانی", "دشمن سازگارشونده", "جنگل زنده", "مهاجرت غول‌ها", "شبیه‌سازی در غیاب بازیکن"
    )

    fun advance(
        delta: Float, day: Int, season: String, weather: String, people: Int, enemies: Int,
        army: Int, foodNow: Int, waterNow: Int, woodNow: Int, stoneNow: Int, ironNow: Int,
        goldNow: Int, allies: Int, research: Int, castleHp: Int
    ): WorldPulse? {
        timer += delta.coerceIn(0f, .25f)
        if (timer < 24f) return null
        timer = 0f
        historyTicks++
        eclipseCooldown = (eclipseCooldown - 1).coerceAtLeast(0)
        // Avoid repeating the same system immediately, keeping the simulation varied.
        val available = systemNames.indices.filter { it !in lastEvents }
        val index = available.randomOrNull() ?: Random.nextInt(systemNames.size)
        lastEvents.addLast(index)
        while (lastEvents.size > 7) lastEvents.removeFirst()
        eventIndex = (index + 1) % systemNames.size

        fun pulse(message: String, food: Int = 0, water: Int = 0, wood: Int = 0, stone: Int = 0,
                  iron: Int = 0, gold: Int = 0, happiness: Int = 0, research: Int = 0,
                  army: Int = 0, castleHp: Int = 0, enemyDamage: Int = 0, people: Int = 0,
                  allies: Int = 0, reputation: Int = 0, artifacts: Int = 0, quest: Int = 0) =
            WorldPulse(message, food, water, wood, stone, iron, gold, happiness, research, army,
                castleHp, enemyDamage, people, allies, reputation, artifacts, quest)

        return when (index) {
            0 -> pulse("کاوشگران تمدنی مدفون یافتند؛ دانش و یادگار باستانی به قلمرو رسید.", research = 2, gold = 5, artifacts = 1, reputation = 2)
            1 -> when (weather) {
                "بارانی" -> pulse("بارش فصلی آب‌انبارها و مزارع را تقویت کرد.", food = 3, water = 12)
                "طوفانی" -> pulse("طوفان تولید و تدارکات را مختل کرد.", food = -3, wood = -2, happiness = -1)
                "مه‌آلود" -> pulse("مه مسیر گشت‌ها را کند کرد؛ جاسوسان اطلاعات ناقص آوردند.", research = 1)
                else -> pulse("آب‌وهوای پایدار برداشت و کار روزانه را بهتر کرد.", food = 5, happiness = 1)
            }
            2 -> pulse("بازماندگان میدان نبرد آهن و تجهیزات رهاشده را بازیابی کردند.", iron = 4, wood = 2, reputation = 1)
            3 -> pulse("سالنامه‌نویسان تاریخ قلمرو را ثبت کردند و شهرت افزایش یافت.", reputation = 3, research = 1)
            4 -> if (woodNow >= 4 && stoneNow >= 3) pulse("شهرک آسیب‌دیده خودکار بازسازی شد.", wood = -4, stone = -3, happiness = 3, reputation = 2)
                else pulse("آواربرداری شهرک منابع بیشتری لازم دارد؛ مردم مصالح را گرد می‌آورند.", wood = 2, stone = 1)
            5 -> if (people >= 20 && foodNow >= 5 && waterNow >= 5) {
                dragonBond = (dragonBond + 1).coerceAtMost(10)
                pulse("آشیانهٔ اژدها فعال است؛ پیوند اژدها و قلمرو تقویت شد.", food = -2, water = -1, reputation = 2)
            } else pulse("اژدها در آشیانه استراحت می‌کند؛ برای رشد به قلمرو و آذوقه نیاز دارد.", happiness = 1)
            6 -> { dragonBond = (dragonBond + if (enemies > 0) 2 else 1).coerceAtMost(10)
                pulse("اژدها مرزهای قلمرو خود را گشت و مهاجمان را رصد کرد.", enemyDamage = if (enemies > 0) 2 + dragonBond / 3 else 0, reputation = 1) }
            7 -> pulse(if (happinessEstimate(people, foodNow, waterNow) < 40) "اژدها بی‌قرار شد؛ نگهبانان با خوراک و استراحت آرامش را بازگرداندند." else "اژدها به مردم خو گرفت و در گشت بعدی بهتر از قلعه دفاع می‌کند.", enemyDamage = if (enemies > 0) 1 + dragonBond / 4 else 0, happiness = 1)
            8 -> pulse("مهندسان دفاع ضد اژدها تمرین کردند و مواضع برج‌ها را تقویت کردند.", iron = -1, research = 2, castleHp = 2)
            9 -> pulse("فسیل اژدها کشف شد؛ پژوهشگران دانش کهن به دست آوردند.", research = 3, artifacts = 1, gold = 3)
            10 -> if (foodNow >= 4 && waterNow >= 3) pulse("کاروان تدارکات به خط مقدم رسید؛ سپاه آمادگی خود را حفظ کرد.", food = -4, water = -3, army = 1)
                 else pulse("کمبود تدارکات سرعت سپاه را کم کرد؛ انبارها باید تقویت شوند.", army = -1, happiness = -2)
            11 -> pulse("دیده‌بانان گلوگاه زمین را شناسایی کردند؛ دشمن در مسیر باریک آسیب‌پذیر شد.", enemyDamage = if (enemies > 0) 3 else 0, research = 1)
            12 -> if (stoneNow >= 3 && woodNow >= 2) pulse("گروه محاصره‌ساز ابزار دفاعی و ضد محاصره ساخت.", stone = -3, wood = -2, castleHp = 3, enemyDamage = 2)
                 else pulse("مهندسان نقشهٔ محاصره را آماده کردند و برای مصالح جست‌وجو می‌کنند.", research = 1)
            13 -> pulse("فرماندهان با توجه به وضعیت نبرد آرایش سپاه را تغییر دادند.", enemyDamage = if (enemies > 0) 2 + army / 20 else 0, army = if (army > 0) 1 else 0)
            14 -> { refugeePressure = (refugeePressure + 1).coerceAtMost(5)
                if (foodNow >= 3 && waterNow >= 2 && people < 180) pulse("پناهندگان جنگ پذیرفته شدند و به نیروی کار قلمرو پیوستند.", food = -3, water = -2, people = 1, happiness = 1, reputation = 2)
                else pulse("پناهندگان پشت دروازه منتظر کمک‌اند؛ ذخایر غذا و آب کم است.", happiness = -1) }
            15 -> pulse("مردم چرخهٔ کار، استراحت و نگهداری خانه‌ها را ادامه دادند.", food = if (people > 40) -2 else 1, wood = 1, happiness = if (foodNow > 15 && waterNow > 10) 2 else -1)
            16 -> if (foodNow >= 4) pulse("جشن محلی برگزار شد و روحیهٔ مردم بالا رفت.", food = -4, happiness = 5, reputation = 1)
                 else pulse("جشن به دلیل کمبود غذا به تعویق افتاد.", happiness = -1)
            17 -> { rumorLevel = (rumorLevel + 1).coerceAtMost(10)
                if (rumorLevel >= 4) { rumorLevel = 0; pulse("شایعهٔ دروغین افشا شد؛ شورای شهر اعتماد عمومی را بازگرداند.", happiness = 2, reputation = 1) }
                else pulse("شایعات در بازار پخش شد؛ فرمانروایی شفاف از ناآرامی جلوگیری می‌کند.", happiness = -1) }
            18 -> if (goldNow >= 2) pulse("جاسوس مستقل خبر تدارکات دشمن را آورد.", gold = -2, research = 2, enemyDamage = if (enemies > 0) 2 else 0)
                 else pulse("جاسوس مستقل مسیر گشتی دشمن را زیر نظر گرفت.", research = 1, reputation = 1)
            19 -> if (people >= 25 && happinessEstimate(people, foodNow, waterNow) >= 45) pulse("شورای جانشینی وارث را تأیید کرد و ثبات دودمان افزایش یافت.", happiness = 2, reputation = 3, gold = 2)
                 else pulse("بحران جانشینی در شورا مطرح شد؛ ثبات و رفاه مردم اهمیت دارد.", happiness = -1)
            20 -> pulse("بلندی‌های اطراف برای دیده‌بانی استفاده شد؛ سپاه برتری تاکتیکی گرفت.", enemyDamage = if (enemies > 0) 2 else 0, research = 1)
            21 -> if (woodNow >= 2 && stoneNow >= 2) pulse("جاده و پل آسیب‌دیده ترمیم شد و رفت‌وآمد کاروان‌ها روان‌تر شد.", wood = -2, stone = -2, gold = 4)
                 else pulse("راه‌سازان مسیر جایگزین برای پل آسیب‌دیده یافتند.", gold = 2, reputation = 1)
            22 -> pulse("کاوشگران تونل زیرزمینی را کشف کردند؛ سنگ و فلز کمیاب یافت شد.", stone = 3, iron = 2, artifacts = 1)
            23 -> if (tradeRouteHealth > 20) { tradeRouteHealth -= 3; pulse("تجارت دوردست و دریایی کالا به بازار رساند.", food = 3, gold = 5, water = 1) }
                 else { tradeRouteHealth = 100; pulse("پس از تعمیر مسیر تجاری، کشتی‌های بازرگانی دوباره رسیدند.", gold = 8, wood = 2) }
            24 -> pulse("نقشه‌برداران سرزمین ناشناخته‌ای را ثبت کردند؛ قلمرو فرصت گسترش یافت.", research = 2, gold = 3, reputation = 2, quest = 1)
            25 -> if (eclipseCooldown == 0) { eclipseCooldown = 6; pulse("ماه‌گرفتگی سرخ رخ داد؛ جادوی کهن برای مدتی تقویت شد.", research = 4, enemyDamage = if (enemies > 0) 4 else 0, artifacts = 1) }
                 else pulse("رصدخانه آسمان را بررسی کرد و زمان رویداد کیهانی بعدی را ثبت کرد.", research = 1)
            26 -> { rivalPressure = (rivalPressure + 1).coerceAtMost(8)
                pulse("دشمن با توجه به قدرت سپاه سازگار شد؛ دیده‌بانان مسیر حمله را کشف کردند.", enemyDamage = if (enemies > 0) 1 + research / 10 else 0, research = 1, reputation = if (rivalPressure % 3 == 0) 1 else 0) }
            27 -> { forestHealth = (forestHealth + if (season == "بهار" || season == "تابستان") 2 else -1).coerceIn(10, 100)
                pulse(if (forestHealth < 35) "جنگل کم‌پشت شده؛ قطع درختان محدود و نهال‌کاری آغاز شد." else "جنگل زنده رشد کرد؛ چوب‌های افتاده و منابع طبیعی جمع‌آوری شدند.", wood = if (forestHealth > 35) 3 else 0, happiness = if (forestHealth > 35) 1 else -1) }
            28 -> pulse("گلهٔ موجودات غول‌آسا از مرز دوردست کوچ کرد؛ منابع برجای‌مانده جمع‌آوری شد.", wood = 2, food = 2, reputation = 1)
            else -> { historyTicks += 1
                pulse("جهان در غیاب فرمانروا نیز پیش رفت؛ گزارش رویدادهای قلمرو ثبت شد.", food = if (foodNow > 0) -1 else 0, water = if (waterNow > 0) -1 else 0, gold = 1, reputation = 1)
            }
        }
    }

    private fun happinessEstimate(people: Int, food: Int, water: Int): Int =
        (50 + (food.coerceAtMost(100) / 5) + (water.coerceAtMost(100) / 6) - (people / 15)).coerceIn(0, 100)

    fun historyCount(): Int = historyTicks
    fun currentSystemName(): String = systemNames[(eventIndex + systemNames.size - 1) % systemNames.size]
}
