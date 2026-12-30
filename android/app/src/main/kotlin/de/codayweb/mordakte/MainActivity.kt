package de.codayweb.mordakte

import android.Manifest
import android.app.Activity
import android.app.LocaleManager
import android.app.NotificationManager
import android.appwidget.AppWidgetManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.database.Cursor
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build
import android.os.LocaleList
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.Surface
import android.view.WindowManager
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.io.OutputStream

// „Herunterladen“ in der Android-App (A-059, `lib/party/datei_speichern.dart`): Der Kanal
// `mordakte/datei` öffnet mit `speichern` den Speichern-Dialog des Systems
// (ACTION_CREATE_DOCUMENT); die Person wählt den Ort, meist „Downloads“. Die Bytes schreibt
// ein eigener Thread, die Antwort geht auf dem UI-Thread zurück: true gespeichert, false
// abgebrochen, ein Fehler, wenn das Schreiben scheitert. Der Satz nach dem Speichern kommt
// aus der App (ARB); hier steht kein Text für die Oberfläche.
class MainActivity : FlutterActivity() {
    // Die offene Anfrage. Wird die Activity neu erzeugt, verfällt sie: Die neue kennt sie
    // nicht, entfernt nur die leere Datei, die der Dialog schon angelegt hat, und der nächste
    // Tipp beginnt eine neue.
    private var offen: MethodChannel.Result? = null
    private var bytes: ByteArray? = null
    private var vorschlag: String? = null
    private var gespeichert: String? = null

    // Die offene Frage, ob Meldungen erlaubt sind.
    private var frage: MethodChannel.Result? = null

    // Controller und Fernbedienung (`Steuerung.kt`).
    private var steuerung: Steuerung? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KANAL).setMethodCallHandler { call, result ->
            if (call.method == "speichern") speichern(call, result) else result.notImplemented()
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KANAL_GERAET).setMethodCallHandler { call, result ->
            when (call.method) {
                // Solange ein Abend offen ist, bleibt der Bildschirm an (`lib/geraet/wach_bleiben.dart`).
                "wach" -> {
                    if (call.arguments == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                    result.success(null)
                }
                // Steht die App auf einem Fernseher? (`lib/geraet/fernseher.dart`)
                "fernseher" -> result.success(Steuerung.istFernseher(this))
                // Wer mit Controller oder Fernbedienung spielt, tippt auf der Schreibmaschine des Spiels (`lib/geraet/steuerung.dart`).
                "tastatur" -> {
                    if (call.arguments == true) {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_ALT_FOCUSABLE_IM)
                    } else {
                        window.addFlags(WindowManager.LayoutParams.FLAG_ALT_FOCUSABLE_IM)
                    }
                    result.success(null)
                }
                // Ordner für nachgeladene Stimmen, nicht in der Sicherung (`lib/geraet/lagerplatz_io.dart`).
                "lagerplatz" -> result.success(File(noBackupFilesDir, "stimmen").path)
                // Das Menü am App-Symbol (`lib/geraet/schnellstart.dart`).
                "spruenge" -> {
                    spruenge(call.arguments<List<Map<String, String>>>().orEmpty())
                    result.success(null)
                }
                // Die Sprache dieser App in den Einstellungen des Systems (`lib/app/sprachwahl.dart`).
                "sprache" -> result.success(appSprache())
                "sprache_setzen" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        getSystemService(LocaleManager::class.java).applicationLocales = LocaleList.forLanguageTags(call.arguments as String)
                    }
                    result.success(appSprache())
                }
                // Die Schlagzeilen der nächsten Tage (`lib/zeitung/bote.dart`, `Zeitung.kt`).
                "zeitung" -> {
                    Zeitungsstapel.lege(this, call.arguments as String)
                    result.success(null)
                }
                "zeitung_erlaubnis" -> meldungenErlauben(result)
                "zeitung_anheften" -> result.success(widgetAnheften())
                // Die Seite der App im Play Store (`lib/geraet/bewertung.dart`); ohne Play Store geschieht nichts.
                "store" -> {
                    try {
                        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$packageName")).addFlags(Intent.FLAG_ACTIVITY_NEW_DOCUMENT))
                    } catch (e: ActivityNotFoundException) {
                        return@setMethodCallHandler result.error("store", e.message, null)
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, KANAL_NEIGUNG).setStreamHandler(Neigungssensor())
        steuerung = Steuerung(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        steuerung?.ende()
        steuerung = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean = steuerung?.taste(event) == true || super.dispatchKeyEvent(event)

    override fun dispatchGenericMotionEvent(event: MotionEvent): Boolean = steuerung?.bewegung(event) == true || super.dispatchGenericMotionEvent(event)

    override fun onPause() {
        steuerung?.los()
        super.onPause()
    }

    // „App-Sprachen“ gibt es ab Android 13. Ohne eigene Wahl für diese App: null.
    private fun appSprache(): String? =
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) null
        else getSystemService(LocaleManager::class.java).applicationLocales.takeUnless { it.isEmpty }?.get(0)?.language

    // Ab Android 13 fragt das System, davor sind Meldungen erlaubt, solange sie niemand abgeschaltet hat.
    private fun meldungenErlauben(result: MethodChannel.Result) {
        val erlaubt = getSystemService(NotificationManager::class.java)?.areNotificationsEnabled() ?: false
        if (erlaubt || Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return result.success(erlaubt)
        frage?.success(false)
        frage = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), ANFRAGE_MELDUNGEN)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != ANFRAGE_MELDUNGEN) return
        frage?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        frage = null
    }

    // Der Startbildschirm fragt selbst nach, wohin das Widget soll. Nicht jeder kann das.
    private fun widgetAnheften(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val verwalter = getSystemService(AppWidgetManager::class.java) ?: return false
        return verwalter.isRequestPinAppWidgetSupported && verwalter.requestPinAppWidget(ComponentName(this, Zeitungswidget::class.java), null, null)
    }

    // Jeder Eintrag öffnet seine Adresse in dieser Activity; Flutter reicht sie als Route weiter.
    private fun spruenge(liste: List<Map<String, String>>) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N_MR1) return
        val menue = getSystemService(ShortcutManager::class.java) ?: return
        menue.dynamicShortcuts = liste.mapIndexed { rang, s ->
            val bild = when (s["id"]) {
                "weiter" -> R.drawable.sprung_weiter
                "geschichte" -> R.drawable.sprung_geschichte
                "tag" -> R.drawable.sprung_tag
                "mitspielen" -> R.drawable.sprung_mitspielen
                else -> R.drawable.sprung_abend
            }
            ShortcutInfo.Builder(this, s.getValue("id"))
                .setShortLabel(s.getValue("titel"))
                .setLongLabel(listOfNotNull(s["titel"], s["dazu"]).joinToString(": "))
                .setIcon(Icon.createWithResource(this, bild))
                .setIntent(Intent(Intent.ACTION_VIEW, Uri.parse(s.getValue("adresse")), this, MainActivity::class.java))
                .setRank(rang)
                .build()
        }
    }

    private fun speichern(call: MethodCall, result: MethodChannel.Result) {
        val name = call.argument<String>("name")
        val typ = call.argument<String>("typ")
        val daten = call.argument<ByteArray>("bytes")
        if (name == null || typ == null || daten == null) {
            result.error("argumente", "name, typ, bytes", null)
            return
        }
        // Ein Dialog zur Zeit; ein zweiter Tipp in derselben Sekunde öffnet keinen zweiten.
        if (offen != null) {
            result.error("belegt", null, null)
            return
        }
        val absicht = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = typ
            putExtra(Intent.EXTRA_TITLE, name)
        }
        offen = result
        bytes = daten
        vorschlag = name
        gespeichert = call.argument<String>("gespeichert")
        try {
            startActivityForResult(absicht, ANFRAGE)
        } catch (e: Exception) {
            // Ohne Dokumenten-App (oder gesperrt, etwa im Arbeitsprofil) gibt es keinen Dialog;
            // „Teilen“ steht daneben. Die Anfrage gilt dann nicht mehr als offen.
            zuruecksetzen()
            result.error("kein_dialog", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        // Erst die Plugins: FlutterActivity reicht das Ergebnis an sie weiter.
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != ANFRAGE) return
        val result = offen
        val daten = bytes
        val name = vorschlag
        val text = gespeichert
        zuruecksetzen()
        val ziel = data?.data
        if (result == null || daten == null || name == null) {
            // Die Anfrage gehörte zu einer früheren Activity: Der Dialog hat die Datei schon leer
            // angelegt. Nur eine leere entfernen; eine vorhandene, zum Überschreiben gewählte bleibt.
            if (resultCode == Activity.RESULT_OK && ziel != null) {
                Thread { if (groesse(ziel) == 0L) entfernen(ziel) }.start()
            }
            return
        }
        if (resultCode != Activity.RESULT_OK || ziel == null) {
            // Abgebrochen: kein Fehler, wie beim Teilen.
            result.success(false)
            return
        }
        Thread {
            // Leer heißt: vom Dialog neu angelegt, nicht eine vorhandene Datei zum Überschreiben.
            val neu = groesse(ziel) == 0L
            val fehler = try {
                ausgabe(ziel).use { it.write(daten) }
                null
            } catch (e: Exception) {
                e
            }
            // Nach einem Fehler bleibt keine leere oder halbe neue Datei im gewählten Ordner.
            if (fehler != null && neu) entfernen(ziel)
            // Android benennt bei gleichem Namen um („… (1).pdf“), die Person vielleicht auch:
            // Der Satz nennt den Namen, unter dem die Datei wirklich liegt.
            val satz = if (fehler == null && !text.isNullOrEmpty()) text.replace(name, anzeigeName(ziel) ?: name) else null
            runOnUiThread {
                if (fehler != null) {
                    result.error("schreiben", fehler.message, null)
                } else {
                    result.success(true)
                    if (satz != null) Toast.makeText(applicationContext, satz, Toast.LENGTH_LONG).show()
                }
            }
        }.start()
    }

    // Öffnet das Ziel zum Schreiben und kürzt es dabei („wt“): Wählt die Person eine vorhandene,
    // längere Datei, bliebe mit „w“ je nach Anbieter ihr alter Rest stehen und die PDF wäre
    // kaputt. Kennt ein Anbieter „wt“ nicht, gilt „w“ (eine neue Datei ist ohnehin leer).
    private fun ausgabe(ziel: Uri): OutputStream {
        val gekuerzt = try {
            contentResolver.openOutputStream(ziel, "wt")
        } catch (e: FileNotFoundException) {
            null
        } catch (e: IllegalArgumentException) {
            null
        } catch (e: UnsupportedOperationException) {
            null
        }
        return gekuerzt ?: contentResolver.openOutputStream(ziel, "w") ?: throw IOException("kein Ausgabestrom für $ziel")
    }

    // Größe der Datei in Bytes; null, wenn der Anbieter sie nicht nennt.
    private fun groesse(ziel: Uri): Long? = spalte(ziel, OpenableColumns.SIZE) { c -> c.getLong(0) }

    // Name, unter dem die Datei liegt; null, wenn der Anbieter ihn nicht nennt.
    private fun anzeigeName(ziel: Uri): String? = spalte(ziel, OpenableColumns.DISPLAY_NAME) { c -> c.getString(0) }

    private fun <T> spalte(ziel: Uri, name: String, lesen: (Cursor) -> T): T? = try {
        contentResolver.query(ziel, arrayOf(name), null, null, null)?.use { c ->
            if (c.moveToFirst() && !c.isNull(0)) lesen(c) else null
        }
    } catch (e: Exception) {
        null
    }

    private fun entfernen(ziel: Uri) {
        try {
            DocumentsContract.deleteDocument(contentResolver, ziel)
        } catch (e: Exception) {
            // Kann der Anbieter nicht löschen, bleibt die Datei liegen.
        }
    }

    private fun zuruecksetzen() {
        offen = null
        bytes = null
        vorschlag = null
        gespeichert = null
    }

    // Wie das Gerät gehalten wird (`lib/geraet/neigung.dart`): Schwerkraft in g, bezogen auf den Bildschirm, wie er
    // gerade steht. Der Sensor läuft nur, solange die App zuhört, und braucht keine Berechtigung.
    private inner class Neigungssensor : EventChannel.StreamHandler, SensorEventListener {
        private val sensoren by lazy { getSystemService(Context.SENSOR_SERVICE) as SensorManager }
        private var empfaenger: EventChannel.EventSink? = null

        override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
            val sensor = sensoren.getDefaultSensor(Sensor.TYPE_GRAVITY) ?: sensoren.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
            if (sensor == null) return events.error("neigung", "Kein Lagesensor", null)
            empfaenger = events
            sensoren.registerListener(this, sensor, SensorManager.SENSOR_DELAY_GAME)
        }

        override fun onCancel(arguments: Any?) {
            sensoren.unregisterListener(this)
            empfaenger = null
        }

        override fun onSensorChanged(ereignis: SensorEvent) {
            val (x, y, z) = ereignis.values.map { (it / SensorManager.GRAVITY_EARTH).toDouble() }
            @Suppress("DEPRECATION") // `Context.display` gibt es erst ab Android 11.
            val (quer, hoch) = when (windowManager.defaultDisplay.rotation) {
                Surface.ROTATION_90 -> -y to x
                Surface.ROTATION_180 -> -x to -y
                Surface.ROTATION_270 -> y to -x
                else -> x to y
            }
            empfaenger?.success(listOf(quer, hoch, z))
        }

        override fun onAccuracyChanged(sensor: Sensor?, genauigkeit: Int) = Unit
    }

    private companion object {
        const val KANAL = "mordakte/datei"
        const val KANAL_GERAET = "mordakte/geraet"
        const val KANAL_NEIGUNG = "mordakte/neigung"

        // Eigene Nummer für den Speichern-Dialog, neben denen der Plugins.
        const val ANFRAGE = 0x4d44
        const val ANFRAGE_MELDUNGEN = 0x4d45
    }
}
