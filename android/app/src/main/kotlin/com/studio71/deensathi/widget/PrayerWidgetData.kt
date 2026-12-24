package com.studio71.deensathi.widget

import org.json.JSONException
import org.json.JSONObject

/** One step of the timeline prepared by the app (`home_widget_sync.dart`), already worded. */
data class WidgetStep(
    val until: Long,
    val target: Long,
    val label: String,
    val event: String,
    val place: String,
    val times: List<String>,
    val highlight: Int,
    val nextLabel: String,
    val nextTime: String,
    val iftarLabel: String,
    val iftarTime: String,
)

/**
 * What the app saved for the widgets. No prayer rule lives here: the widget only picks the step
 * for the current moment, so it can never disagree with the app.
 */
class PrayerWidgetData
private constructor(
    /** Shown when there is no step for now (switched off, or the steps have run out). */
    val message: String,
    val prayers: List<String>,
    private val root: JSONObject,
) {
  fun stepAt(now: Long): WidgetStep? {
    val steps = root.getJSONArray("steps")
    for (i in 0 until steps.length()) {
      val step = steps.getJSONObject(i)
      if (step.getLong("until") > now) return parseStep(step)
    }
    return null
  }

  private fun parseStep(o: JSONObject) =
      WidgetStep(
          until = o.getLong("until"),
          target = o.getLong("target"),
          label = o.getString("label"),
          event = o.getString("event"),
          place = o.getString("place"),
          times = o.strings("times"),
          highlight = o.getInt("highlight"),
          nextLabel = o.getString("nextLabel"),
          nextTime = o.getString("nextTime"),
          iftarLabel = o.getString("iftarLabel"),
          iftarTime = o.getString("iftarTime"),
      )

  companion object {
    /** Null when nothing was saved yet, or it can't be read. */
    fun parse(json: String?): PrayerWidgetData? {
      if (json == null) return null
      return try {
        val root = JSONObject(json)
        PrayerWidgetData(
            message = root.getString("message"),
            prayers = if (root.has("prayers")) root.strings("prayers") else emptyList(),
            root = root,
        )
      } catch (e: JSONException) {
        null
      }
    }

    private fun JSONObject.strings(key: String): List<String> {
      val array = getJSONArray(key)
      return List(array.length()) { array.getString(it) }
    }
  }
}
