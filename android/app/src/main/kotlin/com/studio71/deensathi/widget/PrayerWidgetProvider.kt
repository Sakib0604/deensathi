package com.studio71.deensathi.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Typeface
import android.os.Build
import android.os.SystemClock
import android.text.SpannableString
import android.text.style.StyleSpan
import android.widget.RemoteViews
import com.studio71.deensathi.MainActivity
import com.studio71.deensathi.R
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONException

/**
 * Shared behaviour of the three home-screen widgets: show the step for now, and come back exactly
 * when it ends (a prayer, Sehri end, Iftar or midnight). The countdown is a [android.widget.Chronometer],
 * so it ticks by itself without waking the app.
 */
abstract class PrayerWidgetProvider : HomeWidgetProvider() {

  /** The views for [step]. */
  protected abstract fun render(
      context: Context,
      data: PrayerWidgetData,
      step: WidgetStep,
  ): RemoteViews

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val data = PrayerWidgetData.parse(widgetData.getString(DATA_KEY, null))
    val step =
        try {
          data?.stepAt(System.currentTimeMillis())
        } catch (e: JSONException) {
          null
        }
    val views =
        if (data != null && step != null) render(context, data, step)
        else message(context, data?.message)
    views.setOnClickPendingIntent(android.R.id.background, openApp(context))
    appWidgetManager.updateAppWidget(appWidgetIds, views)

    // Every copy of this widget, not only the ones being drawn now (one may have just been added).
    val all = appWidgetManager.getAppWidgetIds(ComponentName(context, javaClass))
    if (step == null) cancelRefresh(context) else refreshAt(context, step.until, all)
  }

  /** The last widget of this kind was removed: stop the refreshes. */
  override fun onDisabled(context: Context) {
    super.onDisabled(context)
    cancelRefresh(context)
  }

  override fun onReceive(context: Context, intent: Intent) {
    super.onReceive(context, intent)
    // The countdown is anchored to the device clock, so redraw when that changes.
    if (intent.action == Intent.ACTION_TIME_CHANGED ||
        intent.action == Intent.ACTION_TIMEZONE_CHANGED) {
      val manager = AppWidgetManager.getInstance(context)
      val ids = manager.getAppWidgetIds(ComponentName(context, javaClass))
      if (ids.isNotEmpty()) onUpdate(context, manager, ids)
    }
  }

  /**
   * Redraws when the current step ends. Exact when the user allowed exact alarms, otherwise within
   * [WINDOW] (home_widget's own scheduler can be an hour late then). Never wakes the phone: a
   * missed refresh runs as soon as the screen turns on. The system updates every widget after a
   * reboot or app update, which arms this again.
   */
  private fun refreshAt(context: Context, at: Long, ids: IntArray) {
    val alarms = context.getSystemService(AlarmManager::class.java)
    val refresh = refreshIntent(context, ids)
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()) {
      alarms.setExact(AlarmManager.RTC, at, refresh)
    } else {
      alarms.setWindow(AlarmManager.RTC, at, WINDOW, refresh)
    }
  }

  private fun cancelRefresh(context: Context) {
    context
        .getSystemService(AlarmManager::class.java)
        .cancel(refreshIntent(context, IntArray(0)))
  }

  private fun refreshIntent(context: Context, ids: IntArray): PendingIntent =
      PendingIntent.getBroadcast(
          context,
          0,
          Intent(context, javaClass)
              .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
              .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids),
          PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
      )

  private fun message(context: Context, text: String?): RemoteViews =
      RemoteViews(context.packageName, R.layout.widget_message).apply {
        setTextViewText(R.id.widget_message, text ?: context.getString(R.string.widget_setup))
      }

  private fun openApp(context: Context): PendingIntent =
      PendingIntent.getActivity(
          context,
          0,
          Intent(context, MainActivity::class.java)
              .setAction(Intent.ACTION_MAIN)
              .addCategory(Intent.CATEGORY_LAUNCHER),
          PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
      )

  protected fun RemoteViews.startCountdown(target: Long) {
    val base = SystemClock.elapsedRealtime() + (target - System.currentTimeMillis())
    setChronometerCountDown(R.id.widget_countdown, true)
    setChronometer(R.id.widget_countdown, base, null, true)
  }

  companion object {
    /** Must match `AndroidHomeWidgetService._dataKey`. */
    const val DATA_KEY = "prayer_widget"

    /** Android 12 and newer don't accept a shorter window. */
    private const val WINDOW = 10 * 60 * 1000L
  }
}

/** 2×2: countdown to the next prayer, or to Sehri end or Iftar in Ramadan. */
class SmallPrayerWidget : PrayerWidgetProvider() {
  override fun render(context: Context, data: PrayerWidgetData, step: WidgetStep) =
      RemoteViews(context.packageName, R.layout.widget_small).apply {
        setTextViewText(R.id.widget_label, step.label)
        setTextViewText(R.id.widget_event, step.event)
        startCountdown(step.target)
      }
}

/** 4×2: the same countdown with today's five prayers. */
class WidePrayerWidget : PrayerWidgetProvider() {
  override fun render(context: Context, data: PrayerWidgetData, step: WidgetStep) =
      RemoteViews(context.packageName, R.layout.widget_wide).apply {
        setTextViewText(R.id.widget_label, step.label)
        setTextViewText(R.id.widget_place, step.place)
        startCountdown(step.target)
        for ((i, cell) in CELLS.withIndex()) {
          val next = i == step.highlight
          val name = SpannableString(data.prayers.getOrElse(i) { "" })
          if (next) name.setSpan(StyleSpan(Typeface.BOLD), 0, name.length, 0)
          setTextViewText(cell.name, name)
          setTextViewText(cell.time, step.times.getOrElse(i) { "" })
          setTextColor(
              cell.name,
              context.getColor(if (next) R.color.widget_primary else R.color.widget_ink_muted),
          )
          setTextColor(
              cell.time,
              context.getColor(if (next) R.color.widget_primary else R.color.widget_ink),
          )
          setInt(
              cell.box,
              "setBackgroundResource",
              if (next) R.drawable.widget_highlight else android.R.color.transparent,
          )
        }
      }

  private class Cell(val box: Int, val name: Int, val time: Int)

  private companion object {
    val CELLS =
        listOf(
            Cell(R.id.widget_prayer_0, R.id.widget_prayer_name_0, R.id.widget_prayer_time_0),
            Cell(R.id.widget_prayer_1, R.id.widget_prayer_name_1, R.id.widget_prayer_time_1),
            Cell(R.id.widget_prayer_2, R.id.widget_prayer_name_2, R.id.widget_prayer_time_2),
            Cell(R.id.widget_prayer_3, R.id.widget_prayer_name_3, R.id.widget_prayer_time_3),
            Cell(R.id.widget_prayer_4, R.id.widget_prayer_name_4, R.id.widget_prayer_time_4),
        )
  }
}

/** 4×1: the next prayer and Iftar, without a countdown. */
class SlimPrayerWidget : PrayerWidgetProvider() {
  override fun render(context: Context, data: PrayerWidgetData, step: WidgetStep) =
      RemoteViews(context.packageName, R.layout.widget_slim).apply {
        setTextViewText(R.id.widget_next_label, step.nextLabel)
        setTextViewText(R.id.widget_next_time, step.nextTime)
        setTextViewText(R.id.widget_iftar_label, step.iftarLabel)
        setTextViewText(R.id.widget_iftar_time, step.iftarTime)
      }
}
