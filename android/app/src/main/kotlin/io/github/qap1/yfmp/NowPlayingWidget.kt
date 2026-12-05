package io.github.qap1.yfmp

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

/** Now-playing widget fed by `WidgetWriter` through home_widget's shared prefs. */
class NowPlayingWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.now_playing_widget).apply {
                setTextViewText(R.id.widget_title, widgetData.getString("title", null) ?: context.getString(R.string.widget_idle))
                setTextViewText(R.id.widget_artist, widgetData.getString("artist", null) ?: "")
                val art = widgetData.getString("art", null)?.let { File(it) }
                if (art != null && art.exists()) {
                    BitmapFactory.decodeFile(art.path)?.let { setImageViewBitmap(R.id.widget_art, it) }
                } else {
                    setImageViewResource(R.id.widget_art, R.mipmap.ic_launcher)
                }
                setOnClickPendingIntent(R.id.widget_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
