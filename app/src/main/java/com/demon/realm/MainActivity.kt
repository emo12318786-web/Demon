package com.demon.realm

import android.os.Bundle
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.view.MotionEvent
import android.view.View
import android.widget.FrameLayout
import android.widget.TextView
import com.badlogic.gdx.backends.android.AndroidApplication
import com.badlogic.gdx.backends.android.AndroidApplicationConfiguration
import kotlin.math.min

class MainActivity : AndroidApplication() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.decorView.systemUiVisibility = (View.SYSTEM_UI_FLAG_FULLSCREEN or
            View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY)
        val root = FrameLayout(this)
        try {
            val game = DemonGame()
            val config = AndroidApplicationConfiguration().apply {
                useAccelerometer = false
                useCompass = false
                useWakelock = true
                // Avoid requesting multisampled EGL buffers; some device/GPU combinations fail during startup.
                numSamples = 0
            }
            root.addView(initializeForView(game, config), FrameLayout.LayoutParams(-1, -1))
            root.addView(DemonHudView(this, game), FrameLayout.LayoutParams(-1, -1))
            setContentView(root)
        } catch (t: Throwable) {
            android.util.Log.e("DEMON_STARTUP", "Failed while creating game view", t)
            val error = TextView(this).apply {
                setBackgroundColor(Color.rgb(20, 24, 31))
                setTextColor(Color.WHITE)
                textSize = 17f
                setPadding(32, 48, 32, 32)
                text = "بازی هنگام شروع با خطا روبه‌رو شد.\nگزارش خطا در گزارش سیستم ثبت شد."
            }
            setContentView(error)
        }
    }
}

private class DemonHudView(activity: MainActivity, private val game: DemonGame) : View(activity) {
    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    private var s = 1f
    private var downX = 0f
    private var downY = 0f
    private var lastX = 0f
    private var lastY = 0f
    private var moved = false
    private var cameraGesture = false
    private var joystickGesture = false
    private var previousPinchDistance = 0f
    private var logExpanded = false
    private var lastLoggedStatus = ""
    private val eventLog = ArrayDeque<String>()
    private var logScroll = 0
    override fun onDraw(c: Canvas) {
        super.onDraw(c)
        s = min(width / 960f, height / 540f)
        if (game.status != lastLoggedStatus) {
            lastLoggedStatus = game.status
            val message = game.status
            val major = listOf(
                "پیشرفت بزرگ تمدن", "سطح جدید", "نسل جدید",
                "دستاورد تازه", "یادگار کهن", "ماه‌گرفتگی", "قلعه سقوط",
                "قلمرو فتح", "پیمان بست", "اژدها متولد", "بچه‌اژدها",
                "شهرک خودکار بازسازی", "محاصره", "وارث را تأیید"
            ).any { message.contains(it, ignoreCase = true) }
            if (major) {
                eventLog.addFirst("روز ${game.day}: $message")
                while (eventLog.size > 30) eventLog.removeLast()
                logScroll = 0
            }
        }
        p.color = Color.argb(225, 18, 30, 43)
        c.drawRoundRect(8*s, 8*s, width-8*s, 62*s, 12*s, 12*s, p)
        p.color = Color.WHITE; p.textSize=16*s; p.typeface=Typeface.create("sans-serif", Typeface.BOLD)
        c.drawText("DEMON — قلمرو اهریمن", 18*s, 29*s, p)
        p.textSize=10*s
        c.drawText("روز ${game.day} • ${game.season} • ${game.civilizationEra} • رضایت ${game.happiness}% • دشمنان ${game.enemyCount}", 18*s, 48*s, p)
        c.drawText("چوب ${game.wood}  سنگ ${game.stone}  غذا ${game.food}  آب ${game.water}  آهن ${game.iron}  طلا ${game.gold}", width*.36f, 29*s, p)
        c.drawText("سپاه ${game.army}  قلعه ${game.castleHp}%  متحدان ${game.allies}  پژوهش ${game.research}  سطح ${game.land}  یورش ${game.wave}", width*.36f, 48*s, p)
        // Free-roam toggle stays visible without covering the realm status.
        val toggleLeft = width - 166*s
        p.color = if(game.roamingMode) Color.argb(240,130,38,44) else Color.argb(235,50,75,92)
        c.drawRoundRect(toggleLeft,12*s,width-12*s,56*s,10*s,10*s,p)
        p.color = Color.WHITE; p.textSize=11*s; p.typeface=Typeface.create("sans-serif",Typeface.BOLD)
        c.drawText(if(game.roamingMode) "بازگشت به قلمرو" else "گشت‌وگذار",toggleLeft+10*s,38*s,p)
        if(game.roamingMode) {
            val cx=94*s; val cy=height-145*s; val r=55*s
            p.color=Color.argb(90,220,230,240); c.drawCircle(cx,cy,r,p)
            p.color=Color.argb(150,16,25,36); c.drawCircle(cx,cy,r*.62f,p)
            p.color=Color.argb(220,190,205,218); c.drawCircle(cx,cy,17*s,p)
            p.color=Color.WHITE; p.textSize=9*s; p.typeface=Typeface.create("sans-serif",Typeface.NORMAL)
            c.drawText("حرکت",cx-16*s,cy+r+16*s,p)
            c.drawText("سمت راست: دوربین",width-155*s,height-24*s,p)
            p.color=Color.argb(235,102,76,45)
            c.drawRoundRect(width-158*s,height-202*s,width-12*s,height-151*s,10*s,10*s,p)
            p.color=Color.WHITE; p.textSize=10*s; p.typeface=Typeface.create("sans-serif",Typeface.BOLD)
            c.drawText("⛏ کندن بلوک",width-143*s,height-172*s,p)
            p.textSize=8*s; p.typeface=Typeface.create("sans-serif",Typeface.NORMAL)
            c.drawText("فقط بلوک نزدیک",width-143*s,height-158*s,p)
            p.color=Color.argb(235,62,92,72)
            c.drawRoundRect(width-158*s,height-145*s,width-12*s,height-91*s,10*s,10*s,p)
            p.color=Color.WHITE; p.textSize=10*s; p.typeface=Typeface.create("sans-serif",Typeface.BOLD)
            c.drawText("🧱 ساخت بلوک",width-143*s,height-119*s,p)
            p.textSize=8*s; p.typeface=Typeface.create("sans-serif",Typeface.NORMAL)
            c.drawText("۱ چوب + ۲ سنگ",width-143*s,height-104*s,p)
        }
        // Expandable event log lives at the bottom; no command menus are introduced.
        if (logExpanded) {
            val panelTop = height-245*s
            p.color=Color.argb(238,12,23,34)
            c.drawRoundRect(12*s,panelTop,width-12*s,height-10*s,10*s,10*s,p)
            p.color=Color.rgb(102,191,164); p.textSize=12*s; p.typeface=Typeface.create("sans-serif",Typeface.BOLD)
            c.drawText("گزارش قلمرو  •  ${eventLog.size} رویداد",22*s,panelTop+22*s,p)
            p.color=Color.WHITE; p.textSize=10*s; p.typeface=Typeface.create("sans-serif",Typeface.NORMAL)
            c.drawText("مردم ${game.people}  |  دشمن ${game.enemyCount}  |  سلامت دیوار ${game.villageWallHealth}%  |  شهرت ${game.realmReputation}",22*s,panelTop+41*s,p)
            c.drawText("اژدها: سن ${game.dragonAge} روز  •  گرسنگی ${game.dragonHungerLevel}%  •  پیوند ${game.dragonBondLevel}%",22*s,panelTop+58*s,p)
            c.drawText("برای بستن گزارش، پایین صفحه را لمس کن  •  آخرین رویدادها",22*s,panelTop+75*s,p)
            val visibleRows = 7
            val rows = eventLog.drop(logScroll).take(visibleRows)
            rows.forEachIndexed { i, item ->
                val y=panelTop+(94+i*19)*s
                p.color=if(i==0) Color.rgb(255,220,145) else Color.rgb(225,232,239)
                c.drawText(item.take(110),22*s,y,p)
            }
            p.color=Color.argb(225,18,30,43)
            c.drawRoundRect(12*s,height-62*s,width-12*s,height-10*s,9*s,9*s,p)
            p.color=Color.WHITE;p.textSize=10*s
            c.drawText("▲ گزارش باز است — لمس برای بستن  •  کشیدن بالا/پایین برای مرور گزارش",22*s,height-32*s,p)
        } else {
            p.color=Color.argb(225,18,30,43)
            c.drawRoundRect(12*s,height-62*s,width-12*s,height-10*s,9*s,9*s,p)
            p.color=Color.WHITE;p.textSize=10*s
            c.drawText(game.status.take(100),22*s,height-40*s,p)
            c.drawText("▼ لمس نوار پایین برای باز کردن گزارش رویدادها  •  خودکار: تولید، تجارت، اتحاد و دفاع",22*s,height-23*s,p)
        }
        postInvalidateDelayed(500)
    }
    private fun pinchDistance(e: MotionEvent): Float {
        if(e.pointerCount < 2) return 0f
        val dx=e.getX(0)-e.getX(1); val dy=e.getY(0)-e.getY(1)
        return kotlin.math.sqrt(dx*dx+dy*dy).coerceAtLeast(1f)
    }

    override fun onTouchEvent(e: MotionEvent): Boolean {
        when(e.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                downX=e.x; downY=e.y; lastX=e.x; lastY=e.y; moved=false
                previousPinchDistance=0f
                joystickGesture = game.roamingMode && e.x < width*.34f && e.y > height-250*s
                val harvestButton = game.roamingMode && e.x > width-170*s && e.y > height-218*s && e.y < height-148*s
                val placeButton = game.roamingMode && e.x > width-170*s && e.y >= height-148*s && e.y < height-85*s
                cameraGesture=!joystickGesture && !harvestButton && !placeButton && !(e.y<65*s && e.x>width-180*s) && e.y>64*s && e.y<height-68*s
                return true
            }
            MotionEvent.ACTION_POINTER_DOWN -> {
                if(e.pointerCount>=2) {
                    previousPinchDistance=pinchDistance(e)
                    cameraGesture=true
                    moved=true
                }
                return true
            }
            MotionEvent.ACTION_MOVE -> {
                if(joystickGesture && game.roamingMode) {
                    val cx=94*s; val cy=height-145*s; val radius=52*s
                    val nx=((e.x-cx)/radius).coerceIn(-1f,1f)
                    val ny=((e.y-cy)/radius).coerceIn(-1f,1f)
                    game.setHeroMovement(nx,-ny)
                    moved=true
                } else if(cameraGesture) {
                    if(e.pointerCount>=2) {
                        val now=pinchDistance(e)
                        if(previousPinchDistance>0f) {
                            val ratio=(now/previousPinchDistance).coerceIn(.75f,1.35f)
                            game.queueCameraGesture(0f,0f,ratio)
                        }
                        previousPinchDistance=now
                        moved=true
                    } else {
                        val dx=e.x-lastX; val dy=e.y-lastY
                        if(kotlin.math.abs(e.x-downX)+kotlin.math.abs(e.y-downY)>7*s) moved=true
                        if(moved) game.queueCameraGesture(dx,dy)
                    }
                }
                lastX=e.x; lastY=e.y
                return true
            }
            MotionEvent.ACTION_POINTER_UP -> {
                previousPinchDistance=0f
                lastX=e.x; lastY=e.y
                return true
            }
            MotionEvent.ACTION_UP -> {
                val dx= kotlin.math.abs(e.x-downX)
                val dy= kotlin.math.abs(e.y-downY)
                if (!moved && dy < 12*s && downY < 65*s && downX > width-180*s) {
                    game.toggleRoamingMode()
                    invalidate()
                } else if (!moved && game.roamingMode && downX > width-170*s && downY > height-218*s && downY < height-148*s) {
                    game.harvestNearbyBlock()
                    invalidate()
                } else if (!moved && game.roamingMode && downX > width-170*s && downY >= height-148*s && downY < height-85*s) {
                    game.placeVoxelBlock()
                    invalidate()
                } else if (!moved && dy < 12*s && downY >= height-70*s) {
                    logExpanded = !logExpanded
                    if (logExpanded) logScroll=0
                    invalidate()
                } else if (logExpanded && dy > 18*s && downY >= height-270*s) {
                    // Swipe upward moves toward newer events; downward reveals older entries.
                    val delta=if(e.y<downY) -3 else 3
                    logScroll=(logScroll+delta).coerceIn(0,(eventLog.size-7).coerceAtLeast(0))
                    invalidate()
                } else if (!moved && logExpanded && downY >= height-270*s) {
                    logScroll=0
                    invalidate()
                }
                game.setHeroMovement(0f,0f)
                joystickGesture=false; cameraGesture=false; previousPinchDistance=0f
                return true
            }
            MotionEvent.ACTION_CANCEL -> {
                game.setHeroMovement(0f,0f)
                joystickGesture=false; cameraGesture=false; previousPinchDistance=0f
                return true
            }
        }
        return true
    }
}