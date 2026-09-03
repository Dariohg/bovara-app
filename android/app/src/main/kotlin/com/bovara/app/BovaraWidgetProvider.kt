package com.bovara.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class BovaraWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.bovara_widget)

            // Leer datos cacheados
            val total = widgetData.getInt("total", 0)
            val vacas = widgetData.getInt("vacas", 0)
            val toros = widgetData.getInt("toros", 0)
            val becerros = widgetData.getInt("becerros", 0)
            val becerras = widgetData.getInt("becerras", 0)
            val alertas = widgetData.getInt("alertas", 0)
            val updated = widgetData.getString("updated", "--") ?: "--"

            // Setear textos
            views.setTextViewText(R.id.tv_total, total.toString())
            views.setTextViewText(R.id.tv_vacas, vacas.toString())
            views.setTextViewText(R.id.tv_toros, toros.toString())
            views.setTextViewText(R.id.tv_becerros, becerros.toString())
            views.setTextViewText(R.id.tv_becerras, becerras.toString())
            views.setTextViewText(R.id.tv_updated, updated)

            // Alertas
            val alertText = when {
                alertas == 0 -> "Sin alertas pendientes"
                alertas == 1 -> "1 alerta pendiente"
                else -> "$alertas alertas pendientes"
            }
            views.setTextViewText(R.id.tv_alertas, alertText)

            // Click para abrir la app
            val pendingIntent = android.app.PendingIntent.getActivity(
                context,
                0,
                context.packageManager.getLaunchIntentForPackage(context.packageName),
                android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_container, pendingIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
