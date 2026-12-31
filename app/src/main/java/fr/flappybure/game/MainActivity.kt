package fr.flappybure.game

import android.app.Activity
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.os.Bundle
import android.view.MotionEvent
import android.view.View
import kotlin.math.max

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(GameView(this))
    }
}

private class GameView(context: Context) : View(context) {
    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    private var birdY = 0f
    private var speed = 0f
    private var score = 0
    private var best = 0
    private var started = false
    private var over = false
    private var last = 0L
    private data class Pipe(var x: Float, val gapY: Float, var counted: Boolean = false)
    private val pipes = mutableListOf<Pipe>()

    override fun onDraw(c: Canvas) {
        super.onDraw(c)
        val w = width.toFloat()
        val h = height.toFloat()
        if (w == 0f || h == 0f) return
        c.drawColor(Color.rgb(112, 199, 236))
        p.color = Color.WHITE
        c.drawCircle(w * .2f, h * .16f, w * .07f, p)
        c.drawCircle(w * .27f, h * .15f, w * .05f, p)

        val now = System.nanoTime()
        val dt = if (last == 0L) 0f else ((now - last) / 1e9f).coerceIn(0f, .035f)
        last = now
        if (started && !over) update(dt, w, h)

        val gap = h * .25f
        val pw = w * .16f
        pipes.forEach {
            p.color = Color.rgb(35, 163, 68)
            c.drawRect(it.x, 0f, it.x + pw, it.gapY - gap / 2, p)
            c.drawRect(it.x, it.gapY + gap / 2, it.x + pw, h * .9f, p)
            p.color = Color.rgb(20, 120, 50)
            c.drawRect(it.x - 5, it.gapY - gap / 2 - 16, it.x + pw + 5, it.gapY - gap / 2, p)
            c.drawRect(it.x - 5, it.gapY + gap / 2, it.x + pw + 5, it.gapY + gap / 2 + 16, p)
        }

        if (birdY == 0f) birdY = h * .45f
        val bx = w * .28f
        val br = w * .035f
        p.color = Color.rgb(255, 210, 45)
        c.drawCircle(bx, birdY, br, p)
        p.color = Color.WHITE
        c.drawCircle(bx + br * .45f, birdY - br * .25f, br * .27f, p)
        p.color = Color.BLACK
        c.drawCircle(bx + br * .52f, birdY - br * .25f, br * .11f, p)
        p.color = Color.rgb(240, 110, 30)
        c.drawRect(bx + br * .7f, birdY, bx + br * 1.4f, birdY + br * .2f, p)

        p.color = Color.rgb(83, 177, 64)
        c.drawRect(0f, h * .9f, w, h * .925f, p)
        p.color = Color.rgb(220, 187, 112)
        c.drawRect(0f, h * .925f, w, h, p)

        p.color = Color.WHITE
        p.textAlign = Paint.Align.CENTER
        p.textSize = w * .12f
        c.drawText(score.toString(), w / 2, h * .12f, p)
        if (!started || over) {
            p.color = Color.rgb(35, 45, 55)
            p.textSize = w * .075f
            c.drawText(if (over) "PERDU !" else "FLAPPYBURE", w / 2, h * .38f, p)
            p.textSize = w * .043f
            c.drawText(if (over) "Score : " + score + "  Record : " + best else "Touche pour voler", w / 2, h * .44f, p)
            if (over) c.drawText("Touche pour rejouer", w / 2, h * .49f, p)
        }
        if (started && !over) postInvalidateDelayed(16)
    }

    private fun update(dt: Float, w: Float, h: Float) {
        speed += 1450f * dt
        birdY += speed * dt
        val gap = h * .25f
        val pw = w * .16f
        val bx = w * .28f
        val br = w * .035f
        pipes.forEach {
            it.x -= 190f * dt
            if (!it.counted && it.x + pw < bx) {
                it.counted = true
                score++
                best = max(best, score)
            }
            if (bx + br > it.x && bx - br < it.x + pw &&
                (birdY - br < it.gapY - gap / 2 || birdY + br > it.gapY + gap / 2)) over = true
        }
        pipes.removeAll { it.x + pw < 0 }
        if (pipes.isEmpty() || pipes.last().x < w * .58f) {
            val y = h * (.28f + Math.random().toFloat() * .36f)
            pipes.add(Pipe(w + pw, y))
        }
        if (birdY - br < 0 || birdY + br > h * .9f) over = true
        if (over) best = max(best, score)
    }

    private fun start() {
        birdY = height * .45f
        speed = 0f
        score = 0
        pipes.clear()
        pipes.add(Pipe(width.toFloat(), height * .48f))
        started = true
        over = false
        last = System.nanoTime()
        invalidate()
    }

    override fun onTouchEvent(e: MotionEvent): Boolean {
        if (e.action == MotionEvent.ACTION_DOWN) {
            if (!started || over) start() else speed = -470f
            return true
        }
        return true
    }
}
