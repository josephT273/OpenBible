package com.joseph.openbible;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.widget.RemoteViews;
import com.joseph.openbible.MainActivity;

public class DailyVerseWidgetProvider extends AppWidgetProvider {

    @Override
    public void onUpdate(Context context, AppWidgetManager appWidgetManager, int[] appWidgetIds) {
        for (int appWidgetId : appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId);
        }
    }

    static void updateAppWidget(Context context, AppWidgetManager appWidgetManager, int appWidgetId) {
        RemoteViews views = new RemoteViews(context.getPackageName(), 
            context.getResources().getIdentifier("daily_verse_widget", "layout", context.getPackageName()));
        
        // Get SharedPreferences
        SharedPreferences prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE);

        // Get verse data from SharedPreferences
        String verseText = prefs.getString("daily_verse_text", "Loading verse...");
        String verseReference = prefs.getString("daily_verse_reference", "");

        // Update widget views
        views.setTextViewText(context.getResources().getIdentifier("widget_verse_text", "id", context.getPackageName()), verseText);
        views.setTextViewText(context.getResources().getIdentifier("widget_verse_reference", "id", context.getPackageName()), verseReference);
        
        // Set up click intent to open the app
        Intent intent = new Intent(context, MainActivity.class);
        PendingIntent pendingIntent = PendingIntent.getActivity(context, 0, intent, 
            PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        views.setOnClickPendingIntent(context.getResources().getIdentifier("widget_verse_text", "id", context.getPackageName()), pendingIntent);
        
        // Tell the AppWidgetManager to perform an update on the current app widget
        appWidgetManager.updateAppWidget(appWidgetId, views);
    }
}
