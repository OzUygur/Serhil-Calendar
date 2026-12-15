package com.kalindar.kalindar

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Home-screen widget. Values are written from Dart by HomeWidgetService
 * (lib/services/integrations_service.dart) under the keys used below.
 */
class KalindarWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.kalindar_widget).apply {
                val rtl = widgetData.getBoolean("rtl", false)
                setInt(R.id.widget_root, "setLayoutDirection", if (rtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR)
                setTextViewText(R.id.widget_date, widgetData.getString("date_label", "Kalindar"))
                setTextViewText(R.id.widget_next_title, widgetData.getString("next_title", ""))
                setTextViewText(R.id.widget_next_time, widgetData.getString("next_time", ""))
                setTextViewText(R.id.widget_tasks, widgetData.getString("tasks_label", ""))
                setTextViewText(R.id.widget_habits, widgetData.getString("habits_label", ""))
                setProgressBar(R.id.widget_progress, 100, widgetData.getInt("progress", 0), false)
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
