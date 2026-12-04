package com.demon.realm

import android.app.Activity
import android.os.Bundle
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.view.MotionEvent
import android.view.View
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.min
import kotlin.random.Random

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.decorView.systemUiVisibility = (View.SYSTEM_UI_FLAG_FULLSCREEN or
            View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY)
        setContentView(DemonRealmView(this))
    }
}

private data class UnitPawn(val kind: String, var x: Float, var y: Float, var task: String)
private data class Structure(val kind: String, val x: Float, val y: Float)
private data class Enemy(var x: Float, var y: Float, var alive: Boolean = true)

private class DemonRealmView(activity: Activity) : View(activity) {
    private val prefs = activity.getSharedPreferences("demon_realm_save", 0)
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val units = mutableListOf<UnitPawn>()
    private val buildings = mutableListOf<Structure>()
    private val enemies = mutableListOf<Enemy>()
    private val hitboxes = mutableMapOf<String, RectF>()
    private var wood = 120
    private var stone = 90
    private var food = 100
    private var water = 100
    private var iron = 30
    private var crystal = 20
    private var gold = 50
    private var day = 1
    private var land = 1
    private var army = 8
    private var castleHp = 100
    private var selectedBuild = 0
    private var lastTick = System.currentTimeMillis()
    private var status = "فرمانروای اهریمن؛ همه از قدرتت می‌ترسند."
    private var scale = 1f
    private var screenW = 1f
    private var screenH = 1f

    init {
        load()
        isFocusable = true
    }

    private fun color(hex: String) = Color.parseColor(hex)
    private fun rect(c: Canvas, l: Float, t: Float, r: Float, b: Float, hex: String, radius: Float = 0f) {
        paint.color = color(hex)
        c.drawRoundRect(l, t, r, b, radius, radius, paint)
    }
    private fun circle(c: Canvas, x: Float, y: Float, r: Float, hex: String) {
        paint.color = color(hex)
        c.drawCircle(x, y, r, paint)
    }
    private fun text(c: Canvas, value: String, x: Float, y: Float, size: Float, hex: String = "#FFFFFF") {
        paint.color = color(hex)
        paint.textSize = size
        paint.typeface = Typeface.create("sans-serif", Typeface.BOLD)
        c.drawText(value, x, y, paint)
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        screenW = width.toFloat()
        screenH = height.toFloat()
        scale = min(screenW / 960f, screenH / 540f)
        tick()
        canvas.drawColor(color("#142D2A"))
        // کف سنگی لوزی‌شکل برای نمای مایل و شبه‌ایزومتریک
        val tileW = 48f * scale
        val tileH = 25f * scale
        var row = -1
        var yy = -tileH
        while (yy < screenH + tileH) {
            var col = -1
            var xx = -tileW
            while (xx < screenW + tileW) {
                val px = xx + if (row % 2 == 0) tileW / 2f else 0f
                val p = android.graphics.Path()
                p.moveTo(px, yy)
                p.lineTo(px + tileW / 2f, yy + tileH / 2f)
                p.lineTo(px, yy + tileH)
                p.lineTo(px - tileW / 2f, yy + tileH / 2f)
                p.close()
                paint.color = color(if ((row + col) % 2 == 0) "#204737" else "#1B3E33")
                canvas.drawPath(p, paint)
                paint.color = color("#2A5542")
                paint.style = Paint.Style.STROKE
                paint.strokeWidth = 0.6f * scale
                canvas.drawPath(p, paint)
                paint.style = Paint.Style.FILL
                xx += tileW / 2f
                col++
            }
            yy += tileH / 2f
            row++
        }
        // River, forest and the Demon capital
        paint.color = color("#245D70")
        paint.strokeWidth = 12f * scale
        canvas.drawLine(screenW * .08f, screenH * .25f, screenW * .38f, screenH * .72f, paint)
        for (i in 0..28) {
            val x = ((i * 113 + 53) % 997) / 997f * screenW
            val yy = ((i * 79 + 41) % 743) / 743f * screenH
            if (kotlin.math.abs(x / screenW - .5f) + kotlin.math.abs(yy / screenH - .5f) > .3f) {
                circle(canvas, x, yy, 12f * scale, "#12342A")
                circle(canvas, x - 3f * scale, yy - 4f * scale, 9f * scale, "#32724F")
            }
        }
        val cx = screenW * .5f
        val cy = screenH * .5f
        // قلعهٔ اهریمن: سایه، دیوارهای بلند و برج‌های مرتفع
        rect(canvas, cx - 112f * scale, cy - 52f * scale, cx + 108f * scale, cy + 76f * scale, "#101820", 8f * scale)
        rect(canvas, cx - 108f * scale, cy - 72f * scale, cx + 104f * scale, cy + 57f * scale, "#536174", 7f * scale)
        rect(canvas, cx - 91f * scale, cy - 60f * scale, cx + 88f * scale, cy + 43f * scale, "#A5B1C5", 5f * scale)
        for (tx in listOf(cx - 98f * scale, cx + 80f * scale)) {
            rect(canvas, tx, cy - 91f * scale, tx + 22f * scale, cy - 26f * scale, "#68788F", 3f * scale)
            rect(canvas, tx - 4f * scale, cy - 98f * scale, tx + 26f * scale, cy - 83f * scale, "#2C3548", 3f * scale)
            rect(canvas, tx + 3f * scale, cy - 80f * scale, tx + 18f * scale, cy - 37f * scale, "#8796AB", 2f * scale)
        }
        rect(canvas, cx - 35f * scale, cy - 45f * scale, cx + 35f * scale, cy + 15f * scale, "#493B68", 6f * scale)
        circle(canvas, cx, cy - 16f * scale, 23f * scale, "#A20F35")
        circle(canvas, cx, cy - 16f * scale, 16f * scale, "#FF3155")
        circle(canvas, cx, cy - 16f * scale, 7f * scale, "#FFE0EA")
        text(canvas, "تخت اهریمن", cx - 34f * scale, cy + 74f * scale, 12f * scale, "#FFFFFF")

        buildings.forEach { b ->
            val x = b.x * screenW; val yy = b.y * screenH
            when (b.kind) {
                "FARM" -> {
                    rect(canvas, x - 17f * scale, yy - 12f * scale, x + 17f * scale, yy + 12f * scale, "#7C9B48")
                    for (i in -2..2) rect(canvas, x + i * 5f * scale, yy - 8f * scale, x + (i * 5 + 2) * scale, yy + 8f * scale, "#D6C56B")
                }
                "WELL" -> {
                    circle(canvas, x, yy, 13f * scale, "#8B929E")
                    circle(canvas, x, yy, 8f * scale, "#246B91")
                    rect(canvas, x - 15f * scale, yy - 17f * scale, x + 15f * scale, yy - 13f * scale, "#70513D")
                }
                "TOWER" -> rect(canvas, x - 12f * scale, yy - 16f * scale, x + 12f * scale, yy + 16f * scale, "#B7C1D0", 3f * scale)
                "WORKSHOP" -> rect(canvas, x - 15f * scale, yy - 12f * scale, x + 15f * scale, yy + 12f * scale, "#8A6447", 3f * scale)
                else -> rect(canvas, x - 14f * scale, yy - 10f * scale, x + 14f * scale, yy + 10f * scale, "#B77D52", 3f * scale)
            }
        }
        enemies.filter { it.alive }.forEach { e ->
            val x = e.x * screenW; val yy = e.y * screenH
            drawPerson(canvas, x, yy, scale * 1.12f, "#C64F58", true)
            circle(canvas, x, yy - 25f * scale, 3f * scale, "#FF6A72")
        }
        units.forEach { u ->
            val hex = when (u.kind) { "worker" -> "#65D28B"; "guard" -> "#70B5FF"; else -> "#F5C45E" }
            drawPerson(canvas, u.x * screenW, u.y * screenH, scale, hex, u.kind == "guard")
        }
        drawHud(canvas)
        drawButtons(canvas)
        if (System.currentTimeMillis() - lastTick > 0) postInvalidateDelayed(250)
    }

    private fun drawHud(c: Canvas) {
        rect(c, 8f * scale, 8f * scale, screenW - 8f * scale, 62f * scale, "#E51A2331", 10f * scale)
        text(c, "DEMON", 18f * scale, 29f * scale, 15f * scale, "#F4D26D")
        text(c, "قلمرو هراس • روز $day • سرزمین $land", 18f * scale, 48f * scale, 10f * scale, "#DCE9F6")
        text(c, "چوب $wood  سنگ $stone  غذا $food  آب $water  آهن $iron  طلا $gold", screenW * .34f, 29f * scale, 10f * scale)
        text(c, "مردم ${units.size}  سپاه $army  سلامت قلعه $castleHp٪", screenW * .34f, 47f * scale, 10f * scale, "#8CE8C7")
        rect(c, 12f * scale, screenH - 62f * scale, screenW - 12f * scale, screenH - 10f * scale, "#E51A2331", 9f * scale)
        text(c, status.take(100), 22f * scale, screenH - 40f * scale, 10f * scale, "#E5F0FA")
        text(c, "ساخت به‌ترتیب: خانه ← چاه ← برج دفاعی ← کارگاه • نگهبانان از قلعه دفاع می‌کنند", 22f * scale, screenH - 23f * scale, 10f * scale, "#B5D9C6")
    }

    private fun drawButtons(c: Canvas) {
        hitboxes.clear()
        val labels = listOf("ساخت", "سربازگیری", "جاسوسان", "فتح", "آب‌وآذوقه", "ارتقا", "ذخیره", "راهنما")
        val bw = 88f * scale; val bh = 30f * scale; val gap = 5f * scale
        val x0 = screenW - (bw + gap) * 4 - 10f * scale
        labels.forEachIndexed { i, label ->
            val row = i / 4; val col = i % 4
            val r = RectF(x0 + col * (bw + gap), 72f * scale + row * (bh + gap), x0 + col * (bw + gap) + bw, 72f * scale + row * (bh + gap) + bh)
            hitboxes[label] = r
            val bg = when (label) { "فتح" -> "#8C3947"; "ساخت" -> "#6A5B80"; "سربازگیری" -> "#315C8A"; "جاسوسان" -> "#8B7032"; "ذخیره" -> "#2C765E"; else -> "#345B56" }
            rect(c, r.left, r.top, r.right, r.bottom, bg, 6f * scale)
            val tw = paint.apply { textSize = 9f * scale; typeface = Typeface.DEFAULT_BOLD }.measureText(label)
            text(c, label, r.left + (bw - tw) / 2f, r.top + 19f * scale, 9f * scale)
        }
    }

    private fun drawPerson(c: Canvas, x: Float, y: Float, s: Float, shirt: String, armed: Boolean) {
        // سایه، پاها، تنه، دست‌ها، سر و سلاح
        paint.color = color("#101C22")
        c.drawOval(x-6f*s, y+2f*s, x+6f*s, y+7f*s, paint)
        rect(c, x-4f*s, y-2f*s, x-1f*s, y+7f*s, "#262B35", 1.5f*s)
        rect(c, x+1f*s, y-2f*s, x+4f*s, y+7f*s, "#262B35", 1.5f*s)
        rect(c, x-5f*s, y-13f*s, x+5f*s, y+1f*s, shirt, 2f*s)
        rect(c, x-8f*s, y-11f*s, x-5f*s, y-3f*s, shirt, 1f*s)
        rect(c, x+5f*s, y-11f*s, x+8f*s, y-3f*s, shirt, 1f*s)
        circle(c, x, y-17f*s, 5f*s, "#D8A47C")
        rect(c, x-5f*s, y-22f*s, x+5f*s, y-19f*s, if (armed) "#34313F" else "#704A35", 1f*s)
        if (armed) {
            rect(c, x+8f*s, y-16f*s, x+10f*s, y-1f*s, "#D9DDE7", 1f*s)
            circle(c, x+9f*s, y-17f*s, 2f*s, "#F3D28B")
        }
    }

    private fun tick() {
        val now = System.currentTimeMillis()
        if (now - lastTick >= 9000) {
            day += 1
            food = (food - units.size / 3).coerceAtLeast(0)
            wood += units.count { it.kind == "worker" } * 2
            stone += maxOf(1, units.count { it.kind == "worker" })
            gold += units.count { it.kind == "scout" }
            crystal += buildings.count { it.kind == "WORKSHOP" }
            iron += buildings.count { it.kind == "WORKSHOP" } * 2
            if (food < 70) food += units.count { it.kind == "worker" } * 3 + units.count { it.kind == "scout" } * 2
            water = (water - maxOf(1, units.size / 4)).coerceAtLeast(0)
            water += buildings.count { it.kind == "WELL" } * 4
            water = water.coerceAtMost(200)
            if (day % 3 == 0 && food >= 35 && water >= 25 && units.size < 40) {
                units.add(UnitPawn("worker", .48f + Random.nextFloat() * .06f, .66f, "gather"))
                food -= 8; water -= 5
                status = "خانواده‌ای تازه در قلمرو شکل گرفت؛ یک کودک به جمع مردم اضافه شد."
            }
            val livingEnemies = enemies.filter { it.alive }
            if (livingEnemies.isNotEmpty()) {
                val guards = units.count { it.kind == "guard" }
                livingEnemies.forEach { enemy ->
                    enemy.x += (.5f - enemy.x) * .12f
                    enemy.y += (.56f - enemy.y) * .12f
                    val towerPower = buildings.count { it.kind == "TOWER" }
                    if (towerPower > 0 && Random.nextInt(3) == 0) {
                        enemy.alive = false
                        gold += 3
                        status = "برج‌های دیده‌بانی مهاجم را از پا درآوردند؛ سه طلا غنیمت گرفتی."
                    } else if (guards >= 2 && Random.nextInt(3) == 0) {
                        enemy.alive = false
                        gold += 2
                        status = "نگهبانان در نبرد تن‌به‌تن مهاجم را شکست دادند."
                    } else if (Random.nextInt(3) == 0) {
                        castleHp = (castleHp - maxOf(1, 4 - guards / 3)).coerceAtLeast(0)
                        status = if (castleHp > 0) "دشمن به دیوار قلعه ضربه زد؛ برج بساز و نگهبان استخدام کن!" else "قلعه سقوط کرد! نیروهایت را دوباره تقویت کن."
                    }
                }
            }
            if (castleHp == 0 && day % 2 == 0) castleHp = 20
            if (castleHp < 100 && buildings.any { it.kind == "WORKSHOP" } && day % 2 == 0) castleHp = (castleHp + 3).coerceAtMost(100)
            if (food <= 0 || water <= 0) status = "آذوقه یا آب کم شده؛ مردم برای بقا به جست‌وجو می‌روند."
            lastTick = now
            save()
        }
        units.forEachIndexed { index, u ->
            // افراد برای کار خود هدف دارند: کارگران به رودخانه و جنگل، نگهبانان به قلعه، جاسوسان به حاشیهٔ قلمرو می‌روند
            val targetX: Float
            val targetY: Float
            when (u.kind) {
                "worker" -> {
                    targetX = if ((index + day) % 2 == 0) .28f else .40f
                    targetY = if ((index + day) % 3 == 0) .43f else .68f
                }
                "guard" -> {
                    targetX = .5f + ((index % 3) - 1) * .075f
                    targetY = .57f + (index % 2) * .10f
                }
                else -> {
                    targetX = if ((index + day) % 2 == 0) .17f else .80f
                    targetY = if ((index + day) % 3 == 0) .28f else .72f
                }
            }
            u.x += (targetX - u.x) * .012f + Random.nextFloat() * .0015f - .00075f
            u.y += (targetY - u.y) * .012f + Random.nextFloat() * .0015f - .00075f
            u.x = u.x.coerceIn(.08f, .90f); u.y = u.y.coerceIn(.18f, .84f)
        }
    }

    private fun action(key: String) {
        when (key) {
            "ساخت" -> {
                val types = listOf("HOUSE", "WELL", "TOWER", "WORKSHOP")
                val type = types[selectedBuild % types.size]
                val costs = when (type) { "HOUSE" -> 15 to 8; "WELL" -> 12 to 10; "TOWER" -> 25 to 18; else -> 20 to 15 }
                if (wood >= costs.first && stone >= costs.second) {
                    wood -= costs.first; stone -= costs.second
                    val spots = listOf(.37f to .43f, .63f to .43f, .35f to .61f, .65f to .61f, .29f to .50f, .71f to .50f, .25f to .60f, .75f to .60f)
                    val spot = spots[buildings.size % spots.size]
                    buildings.add(Structure(type, spot.first, spot.second))
                    selectedBuild = (selectedBuild + 1) % types.size
                    status = when (type) {
                        "HOUSE" -> "خانه نزدیک قلعه ساخته شد؛ ظرفیت زندگی مردم بیشتر شد."
                        "WELL" -> "چاه ساخته شد؛ آب قلمرو هر روز بیشتر می‌شود."
                        "TOWER" -> "برج دفاعی ساخته شد؛ برج‌ها به مهاجمان حمله می‌کنند."
                        else -> "کارگاه ساخته شد؛ آهن و بلور تولید می‌شود و قلعه تعمیر می‌شود."
                    }
                } else status = "برای این ساختمان چوب یا سنگ کافی نیست."
            }
            "سربازگیری" -> if (food >= 12 && gold >= 5) {
                food -= 12; gold -= 5; army += 1
                units.add(UnitPawn("guard", .46f, .64f, "patrol"))
                status = "یک نگهبان به سپاه تو پیوست."
            } else status = "برای سربازگیری، ۱۲ غذا و ۵ طلا لازم است."
            "جاسوسان" -> if (food >= 8) {
                food -= 8
                repeat(2) { units.add(UnitPawn("scout", .55f, .58f, "explore")) }
                wood += 8; stone += 4; status = "جاسوسان با آذوقه برگشتند."
            } else status = "برای فرستادن جاسوسان غذا کافی نیست."
            "فتح" -> {
                val target = enemies.firstOrNull { it.alive }
                if (target != null) {
                    val guards = units.count { it.kind == "guard" }
                    if (guards >= 2) {
                        target.alive = false; land++; gold += 20; iron += 8; crystal += 3
                        status = "سپاه به دشمن حمله کرد و پایگاه را فتح کرد؛ غنیمت به دست آمد."
                    } else {
                        status = "برای حمله، دست‌کم دو نگهبان لازم است."
                    }
                } else {
                    enemies.add(Enemy(.15f + Random.nextFloat() * .7f, .22f + Random.nextFloat() * .58f))
                    status = "دیده‌بانان دشمن را پیدا کردند؛ مراقب باش، ممکن است به قلعه یورش بیاورند."
                }
            }
            "آب‌وآذوقه" -> {
                val gatherers = units.count { it.kind == "worker" }
                food += gatherers * 3
                water += gatherers * 2
                status = "مردم برای پیدا کردن غذا و آب به اطراف رفتند؛ آذوقه جمع شد."
            }
            "ارتقا" -> if (stone >= 20 && iron >= 8 && crystal >= 3) {
                stone -= 20; iron -= 8; crystal -= 3; army += 2; status = "جادوی اهریمنی ارتقا یافت و سپاه نیرومندتر شد."
            } else status = "برای ارتقا، ۲۰ سنگ، ۸ آهن و ۳ بلور لازم است."
            "ذخیره" -> { save(); status = "قلمرو اهریمن روی این گوشی ذخیره شد." }
            "راهنما" -> status = "مردم با غذای کافی زاد و ولد می‌کنند؛ دشمن یورش می‌آورد و نگهبانان از قلعه دفاع می‌کنند."
        }
        invalidate()
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
        if (event.action == MotionEvent.ACTION_UP) {
            val selected = hitboxes.entries.firstOrNull { it.value.contains(event.x, event.y) }?.key
            if (selected != null) action(selected)
            return true
        }
        return true
    }

    private fun save() {
        val root = JSONObject()
        root.put("wood", wood); root.put("stone", stone); root.put("food", food); root.put("water", water)
        root.put("iron", iron); root.put("crystal", crystal); root.put("gold", gold)
        root.put("day", day); root.put("land", land); root.put("army", army); root.put("castleHp", castleHp)
        val us = JSONArray()
        units.forEach { us.put(JSONObject().put("kind", it.kind).put("x", it.x).put("y", it.y).put("task", it.task)) }
        root.put("units", us)
        val bs = JSONArray()
        buildings.forEach { bs.put(JSONObject().put("kind", it.kind).put("x", it.x).put("y", it.y)) }
        root.put("buildings", bs)
        val es = JSONArray()
        enemies.forEach { es.put(JSONObject().put("x", it.x).put("y", it.y).put("alive", it.alive)) }
        root.put("enemies", es)
        prefs.edit().putString("save", root.toString()).apply()
    }

    private fun load() {
        val raw = prefs.getString("save", null)
        if (raw == null) {
            repeat(6) { units.add(UnitPawn("worker", .42f + (it % 3) * .035f, .58f + (it / 3) * .035f, "gather")) }
            repeat(4) { units.add(UnitPawn("guard", .46f + (it % 2) * .08f, .63f + (it / 2) * .035f, "patrol")) }
            repeat(2) { units.add(UnitPawn("scout", .56f, .62f, "explore")) }
            buildings.add(Structure("HOUSE", .39f, .39f))
            buildings.add(Structure("WELL", .61f, .38f))
            buildings.add(Structure("TOWER", .38f, .62f))
            enemies.add(Enemy(.17f, .3f)); enemies.add(Enemy(.82f, .68f))
            return
        }
        try {
            val r = JSONObject(raw)
            wood = r.optInt("wood", 120); stone = r.optInt("stone", 90); food = r.optInt("food", 100); water = r.optInt("water", 100)
            iron = r.optInt("iron", 30); crystal = r.optInt("crystal", 20); gold = r.optInt("gold", 50)
            day = r.optInt("day", 1); land = r.optInt("land", 1); army = r.optInt("army", 8); castleHp = r.optInt("castleHp", 100)
            val us = r.optJSONArray("units") ?: JSONArray()
            for (i in 0 until us.length()) {
                val u = us.getJSONObject(i)
                units.add(UnitPawn(u.optString("kind", "worker"), u.optDouble("x", .5).toFloat(), u.optDouble("y", .5).toFloat(), u.optString("task", "idle")))
            }
            val bs = r.optJSONArray("buildings") ?: JSONArray()
            for (i in 0 until bs.length()) {
                val b = bs.getJSONObject(i)
                buildings.add(Structure(b.optString("kind", "HOUSE"), b.optDouble("x", .5).toFloat(), b.optDouble("y", .5).toFloat()))
            }
            val es = r.optJSONArray("enemies") ?: JSONArray()
            for (i in 0 until es.length()) {
                val e = es.getJSONObject(i)
                enemies.add(Enemy(e.optDouble("x", .8).toFloat(), e.optDouble("y", .8).toFloat(), e.optBoolean("alive", true)))
            }
            status = "اهریمن بازگشت؛ سرزمین‌ها همچنان زیر فرمان تو هستند."
        } catch (_: Exception) {
            status = "قلمرویی تازه در انتظار فرمانروای اهریمن است."
        }
    }

    override fun onWindowFocusChanged(hasWindowFocus: Boolean) {
        super.onWindowFocusChanged(hasWindowFocus)
        if (!hasWindowFocus) save()
    }
    override fun onDetachedFromWindow() {
        save()
        super.onDetachedFromWindow()
    }
}
