package de.codayweb.mordakte

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.widget.RemoteViews
import org.json.JSONException
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// Die Zeitung auf dem Gerät (`lib/zeitung/bote.dart`). Die App legt die Schlagzeilen der nächsten Tage hier ab. Daraus
// werden das Widget auf dem Startbildschirm und, wenn jemand das eingeschaltet hat, eine Meldung am Tag. Texte kommen
// aus der App (ARB); nur Name und Beschreibung des Widgets stehen in `res/values*/strings.xml`.
object Zeitungsstapel {
    private fun fach(context: Context) = context.getSharedPreferences("zeitung", Context.MODE_PRIVATE)

    fun lege(context: Context, text: String) {
        fach(context).edit().putString("stand", text).apply()
        Zeitungswidget.zeichne(context)
        Zeitungsklopfer.stelle(context)
    }

    fun lies(context: Context): JSONObject? = try {
        fach(context).getString("stand", null)?.let(::JSONObject)
    } catch (e: JSONException) {
        null
    }

    fun ausgaben(stand: JSONObject): List<JSONObject> {
        val liste = stand.optJSONArray("ausgaben") ?: return emptyList()
        return List(liste.length()) { liste.getJSONObject(it) }
    }

    // Öffnet die Zeitung in der App; Flutter reicht die Adresse als Route weiter.
    fun oeffnen(context: Context, stand: JSONObject?): PendingIntent {
        val ziel = Uri.parse(stand?.optString("adresse").orEmpty().ifEmpty { "mordakte://app/zeitung" })
        val absicht = Intent(Intent.ACTION_VIEW, ziel, context, MainActivity::class.java)
        return PendingIntent.getActivity(context, 1, absicht, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }
}

// Klopft zur gewünschten Stunde an. Der Wecker ist ungenau: Er braucht keine Berechtigung und schont den Akku. Nach
// einem Neustart des Geräts und nach einer Aktualisierung der App stellt er sich selbst wieder.
class Zeitungsklopfer : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == KLOPFEN) klopfe(context)
        stelle(context)
        Zeitungswidget.zeichne(context)
    }

    private fun klopfe(context: Context) {
        val stand = Zeitungsstapel.lies(context) ?: return
        val jetzt = System.currentTimeMillis()
        // War das Gerät lange aus, kommt nur die Zeitung von heute, nicht die von vorgestern.
        val heute = Zeitungsstapel.ausgaben(stand).lastOrNull { it.optLong("zeit") in jetzt - SPAETESTENS..jetzt } ?: return
        val dienst = context.getSystemService(NotificationManager::class.java) ?: return
        val meldung = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            dienst.createNotificationChannel(NotificationChannel(KANAL, stand.optString("kanal"), NotificationManager.IMPORTANCE_DEFAULT))
            Notification.Builder(context, KANAL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val titel = heute.optString("titel")
        dienst.notify(
            NUMMER,
            meldung
                .setSmallIcon(R.drawable.zeitung_laterne)
                .setColor(context.getColor(R.color.laterne))
                .setContentTitle(stand.optString("kopf"))
                .setContentText(titel)
                .setStyle(Notification.BigTextStyle().bigText(titel + "\n" + heute.optString("dazu")))
                .setContentIntent(Zeitungsstapel.oeffnen(context, stand))
                .setAutoCancel(true)
                .build(),
        )
    }

    companion object {
        private const val KLOPFEN = "de.codayweb.mordakte.ZEITUNG"
        private const val KANAL = "zeitung"
        private const val NUMMER = 24
        private const val SPAETESTENS = 6 * 60 * 60 * 1000L

        fun stelle(context: Context) {
            val wecker = context.getSystemService(AlarmManager::class.java) ?: return
            val absicht = Intent(context, Zeitungsklopfer::class.java).setAction(KLOPFEN)
            val ruf = PendingIntent.getBroadcast(context, 0, absicht, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            val stand = Zeitungsstapel.lies(context)
            val jetzt = System.currentTimeMillis()
            val naechste = stand?.takeIf { it.optBoolean("klopft") }?.let(Zeitungsstapel::ausgaben)?.map { it.optLong("zeit") }?.firstOrNull { it > jetzt }
            if (naechste == null) wecker.cancel(ruf) else wecker.set(AlarmManager.RTC_WAKEUP, naechste, ruf)
        }
    }
}

// Die Titelseite von heute auf dem Startbildschirm.
class Zeitungswidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, verwalter: AppWidgetManager, nummern: IntArray) {
        for (nummer in nummern) verwalter.updateAppWidget(nummer, bild(context))
    }

    companion object {
        fun zeichne(context: Context) {
            val verwalter = AppWidgetManager.getInstance(context) ?: return
            val nummern = verwalter.getAppWidgetIds(ComponentName(context, Zeitungswidget::class.java))
            if (nummern.isNotEmpty()) verwalter.updateAppWidget(nummern, bild(context))
        }

        private fun bild(context: Context): RemoteViews {
            val stand = Zeitungsstapel.lies(context)
            val tag = SimpleDateFormat("yyyy-MM-dd", Locale.ROOT).format(Date())
            val heute = stand?.let(Zeitungsstapel::ausgaben)?.firstOrNull { it.optString("tag") == tag }
            return RemoteViews(context.packageName, R.layout.zeitung_widget).apply {
                setTextViewText(R.id.zeitung_kopf, stand?.optString("kopf") ?: context.getString(R.string.zeitung))
                setTextViewText(R.id.zeitung_datum, heute?.optString("datum").orEmpty())
                setTextViewText(R.id.zeitung_titel, heute?.optString("titel") ?: stand?.optString("leer") ?: context.getString(R.string.zeitung_leer))
                setTextViewText(R.id.zeitung_dazu, heute?.optString("dazu").orEmpty())
                setOnClickPendingIntent(android.R.id.background, Zeitungsstapel.oeffnen(context, stand))
            }
        }
    }
}
