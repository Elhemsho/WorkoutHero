package com.henrikseebach.workouthero

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class WorkoutHeroWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val streak = widgetData.getInt("streak", 0)
        val active = widgetData.getBoolean("active_this_week", false)
        // Text kommt aus der App (in der gewählten Sprache)
        val label = widgetData.getString("streak_label", null)

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.workout_hero_widget).apply {
                setTextViewText(R.id.widget_streak, streak.toString())
                setTextViewText(
                    R.id.widget_streak_label,
                    label ?: if (streak == 1) "Woche" else "Wochen"
                )
                // Flamme: orange, wenn diese Woche schon trainiert, sonst grau
                setInt(
                    R.id.widget_flame,
                    "setColorFilter",
                    if (active) Color.parseColor("#FF9100") else Color.parseColor("#55FFFFFF")
                )
                setTextColor(
                    R.id.widget_streak,
                    if (active) Color.WHITE else Color.parseColor("#88FFFFFF")
                )
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
