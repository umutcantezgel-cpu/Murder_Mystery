package de.codayweb.mordakte

import android.app.UiModeManager
import android.content.Context
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.hardware.input.InputManager
import android.view.InputDevice
import android.view.KeyEvent
import android.view.MotionEvent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// Controller am Handy und Tablet, am Fernseher auch die Fernbedienung. Jede Änderung geht als `pad` an
// `lib/geraet/steuerung.dart`, in derselben Form, in der das Fenster am PC sie meldet (`lib/app/steuergeraet.dart`):
// verbunden, Knöpfe, linker Stick quer und längs, rechter Stick quer und längs. Eine Zahl mehr gibt es nur hier: 1, wenn es
// die Fernbedienung war. Das Spiel macht daraus seine Tasten.
class Steuerung(private val context: Context, bote: BinaryMessenger) : InputManager.InputDeviceListener {
    private val kanal = MethodChannel(bote, "mordakte/steuerung")
    private val geraete = context.getSystemService(Context.INPUT_SERVICE) as InputManager
    val fernseher = istFernseher(context)

    private var tasten = 0
    private var kreuz = 0
    private val achsen = IntArray(4)
    private var fernbedienung = 0
    private var zuletzt: List<Int>? = null

    init {
        geraete.registerInputDeviceListener(this, null)
    }

    fun ende() = geraete.unregisterInputDeviceListener(this)

    /** Alles losgelassen: Die App ist im Hintergrund, oder das Gerät ist weg. */
    fun los() {
        tasten = 0
        kreuz = 0
        achsen.fill(0)
        if (zuletzt != null) melde()
    }

    /** `true`: Der Druck gehört dem Spiel und geht nicht noch einmal als Taste an Flutter. */
    fun taste(e: KeyEvent): Boolean {
        val nr = nummer(e) ?: return false
        when (e.action) {
            // Die Wiederholung beim Halten macht das Spiel selbst.
            KeyEvent.ACTION_DOWN -> {
                tasten = tasten or (1 shl nr)
                fernbedienung = if (fernseher && !vomController(e)) 1 else 0
            }
            KeyEvent.ACTION_UP -> tasten = tasten and (1 shl nr).inv()
            else -> return false
        }
        melde()
        return true
    }

    fun bewegung(e: MotionEvent): Boolean {
        if (!e.isFromSource(InputDevice.SOURCE_JOYSTICK) || e.action != MotionEvent.ACTION_MOVE) return false
        val achse = intArrayOf(MotionEvent.AXIS_X, MotionEvent.AXIS_Y, MotionEvent.AXIS_Z, MotionEvent.AXIS_RZ)
        for ((i, a) in achse.withIndex()) achsen[i] = (e.getAxisValue(a) * 32767).toInt()
        val quer = e.getAxisValue(MotionEvent.AXIS_HAT_X)
        val laengs = e.getAxisValue(MotionEvent.AXIS_HAT_Y)
        fernbedienung = 0
        kreuz = (if (laengs < -0.5f) HOCH else 0) or (if (laengs > 0.5f) RUNTER else 0) or
            (if (quer < -0.5f) LINKS else 0) or (if (quer > 0.5f) RECHTS else 0)
        melde()
        return true
    }

    private fun nummer(e: KeyEvent): Int? = when (e.keyCode) {
        KeyEvent.KEYCODE_BUTTON_A -> 4
        KeyEvent.KEYCODE_BUTTON_B -> 5
        KeyEvent.KEYCODE_BUTTON_X -> 6
        KeyEvent.KEYCODE_BUTTON_Y -> 7
        KeyEvent.KEYCODE_BUTTON_L1 -> 8
        KeyEvent.KEYCODE_BUTTON_R1 -> 9
        KeyEvent.KEYCODE_BUTTON_START -> 10
        // Pfeile einer richtigen Tastatur bleiben Tasten. Nur Controller und Fernbedienungen kommen hierher.
        KeyEvent.KEYCODE_DPAD_UP -> 0.takeIf { keineTastatur(e) }
        KeyEvent.KEYCODE_DPAD_DOWN -> 1.takeIf { keineTastatur(e) }
        KeyEvent.KEYCODE_DPAD_LEFT -> 2.takeIf { keineTastatur(e) }
        KeyEvent.KEYCODE_DPAD_RIGHT -> 3.takeIf { keineTastatur(e) }
        KeyEvent.KEYCODE_DPAD_CENTER -> 4
        else -> if (fernseher) amFernseher(e.keyCode) else null
    }

    /** Viele Fernbedienungen haben bunte Tasten. Die Farben liegen wie auf dem Controller: A grün, B rot, X blau, Y gelb. */
    private fun amFernseher(taste: Int): Int? = when (taste) {
        KeyEvent.KEYCODE_PROG_GREEN -> 4
        KeyEvent.KEYCODE_PROG_RED -> 5
        KeyEvent.KEYCODE_PROG_BLUE, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE -> 6
        KeyEvent.KEYCODE_PROG_YELLOW, KeyEvent.KEYCODE_INFO -> 7
        KeyEvent.KEYCODE_CHANNEL_UP -> 8
        KeyEvent.KEYCODE_CHANNEL_DOWN -> 9
        KeyEvent.KEYCODE_MENU -> 10
        else -> null
    }

    private fun vomController(e: KeyEvent): Boolean =
        e.isFromSource(InputDevice.SOURCE_GAMEPAD) || e.device?.supportsSource(InputDevice.SOURCE_GAMEPAD) == true

    private fun keineTastatur(e: KeyEvent): Boolean =
        fernseher || vomController(e) || e.device?.keyboardType != InputDevice.KEYBOARD_TYPE_ALPHABETIC

    private fun melde() {
        val stand = listOf(1, tasten or kreuz) + achsen.toList() + fernbedienung
        if (stand == zuletzt) return
        zuletzt = stand
        kanal.invokeMethod("pad", stand)
    }

    override fun onInputDeviceAdded(id: Int) = Unit
    override fun onInputDeviceChanged(id: Int) = Unit
    override fun onInputDeviceRemoved(id: Int) = los()

    companion object {
        private const val HOCH = 1
        private const val RUNTER = 2
        private const val LINKS = 4
        private const val RECHTS = 8

        fun istFernseher(context: Context): Boolean =
            context.packageManager.hasSystemFeature(PackageManager.FEATURE_LEANBACK) ||
                (context.getSystemService(Context.UI_MODE_SERVICE) as UiModeManager).currentModeType == Configuration.UI_MODE_TYPE_TELEVISION
    }
}
