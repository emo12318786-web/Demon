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
    private val buttons = mutableListOf<Pair<String, RectF>>()
    private var s = 1f
    private var downX = 0f
    private var downY = 0f
    private var lastX = 0f
    private var lastY = 0f
    private var moved = false
    private var cameraGesture = false
    private var previousPinchDistance = 0f
    override fun onDraw(c: Canvas) {
        super.onDraw(c)
        s = min(width / 960f, height / 540f)
        p.color = Color.argb(225, 18, 30, 43)
        c.drawRoundRect(8*s, 8*s, width-8*s, 62*s, 12*s, 12*s, p)
        p.color = Color.WHITE; p.textSize=16*s; p.typeface=Typeface.create("sans-serif", Typeface.BOLD)
        c.drawText("DEMON — قلمرو اهریمن", 18*s, 29*s, p)
        p.textSize=10*s
        c.drawText("روز ${game.day} • ${game.season} • رضایت ${game.happiness}% • دشمنان ${game.enemyCount}", 18*s, 48*s, p)
        c.drawText("چوب ${game.wood}  سنگ ${game.stone}  غذا ${game.food}  آب ${game.water}  آهن ${game.iron}  طلا ${game.gold}", width*.36f, 29*s, p)
        c.drawText("سپاه ${game.army}  قلعه ${game.castleHp}%  متحدان ${game.allies}  پژوهش ${game.research}", width*.36f, 48*s, p)
        buttons.clear()
        val labels=listOf("ساخت","سربازگیری","جاسوسان","فتح","آب‌وآذوقه","ارتقا","ذخیره","راهنما","قلعه‌ها","تجارت","بازگشت","معدن‌ها","اتحاد","پژوهش","آذرخش","شفا","یورش","قهرمان","برج‌ها","ارتقای برج","برج کماندار","برج جادویی","برج توپخانه")
        val columns=5
        val bw=88*s; val bh=30*s; val gap=5*s; val x0=width-(bw+gap)*columns-10*s
        labels.forEachIndexed { i,label ->
            val row=i/columns; val col=i%columns
            val r=RectF(x0+col*(bw+gap),72*s+row*(bh+gap),x0+col*(bw+gap)+bw,72*s+row*(bh+gap)+bh)
            buttons.add(label to r)
            p.color=when(label){"فتح"->Color.rgb(140,57,71);"ساخت"->Color.rgb(106,91,128);"سربازگیری"->Color.rgb(49,92,138);"جاسوسان"->Color.rgb(139,112,50);"ذخیره"->Color.rgb(44,118,94);else->Color.rgb(52,91,86)}
            c.drawRoundRect(r,6*s,6*s,p)
            p.color=Color.WHITE;p.textSize=9*s
            val tw=p.measureText(label)
            c.drawText(label,r.centerX()-tw/2,r.top+19*s,p)
        }
        p.color=Color.argb(225,18,30,43)
        c.drawRoundRect(12*s,height-62*s,width-12*s,height-10*s,9*s,9*s,p)
        p.color=Color.WHITE;p.textSize=10*s
        c.drawText(game.status.take(100),22*s,height-40*s,p)
        c.drawText("مردم خودکار غذا و آب می‌یابند؛ خانه جمعیت می‌افزاید؛ برج‌ها از قلعه دفاع می‌کنند.",22*s,height-23*s,p)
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
                val onButton=buttons.any { it.second.contains(e.x,e.y) }
                cameraGesture=!onButton && e.y>64*s && e.y<height-68*s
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
                if(cameraGesture) {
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
                if(!moved) buttons.firstOrNull { it.second.contains(e.x,e.y) }?.first?.let {
                    game.action(it); invalidate()
                }
                cameraGesture=false; previousPinchDistance=0f
                return true
            }
            MotionEvent.ACTION_CANCEL -> {
                cameraGesture=false; previousPinchDistance=0f
                return true
            }
        }
        return true
    }
}