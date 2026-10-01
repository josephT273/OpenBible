package com.joseph.openbible;

import android.annotation.SuppressLint;
import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.widget.RemoteViews;
import com.joseph.openbible.MainActivity;

public class DailyVerseWidgetProvider extends AppWidgetProvider {

    @Override
    public void onUpdate(Context context, AppWidgetManager appWidgetManager, int[] appWidgetIds) {
        for (int appWidgetId : appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId);
        }
    }

    @SuppressLint("DiscouragedApi")
    static void updateAppWidget(Context context, AppWidgetManager appWidgetManager, int appWidgetId) {
        RemoteViews views = new RemoteViews(context.getPackageName(), R.layout.daily_verse_widget);
        
        // Get SharedPreferences
        SharedPreferences prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE);

        // Get verse data from SharedPreferences
        String verseText = prefs.getString("daily_verse_text", "Loading verse...");
        String verseReference = prefs.getString("daily_verse_reference", "");

        // Update widget views
        views.setTextViewText(R.id.widget_verse_text, verseText);
        views.setTextViewText(R.id.widget_verse_reference, verseReference);

        // Apply theme colors
        applyTheme(views, prefs);
        
        // Set up click intent to open the app
        Intent intent = new Intent(context, MainActivity.class);
        PendingIntent pendingIntent = PendingIntent.getActivity(context, 0, intent, 
            PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        views.setOnClickPendingIntent(R.id.widget_root, pendingIntent);
        
        // Tell the AppWidgetManager to perform an update on the current app widget
        appWidgetManager.updateAppWidget(appWidgetId, views);
    }

    private static void applyTheme(RemoteViews views, SharedPreferences prefs) {
        String defaultPrimary = "#FFAFC7F0";
        String defaultTextPrimary = "#FFEDEDED";
        String defaultTextSecondary = "#FF8F9BB0";
        String defaultBackground = "#FF1A1C1E";
        String defaultDivider = "#33FFFFFF";

        int primaryColor = parseColor(prefs.getString("widget_theme_primary", defaultPrimary));
        int textPrimaryColor = parseColor(prefs.getString("widget_theme_text_primary", defaultTextPrimary));
        int textSecondaryColor = parseColor(prefs.getString("widget_theme_text_secondary", defaultTextSecondary));
        int backgroundColor = parseColor(prefs.getString("widget_theme_background", defaultBackground));
        int dividerColor = parseColor(prefs.getString("widget_theme_divider", defaultDivider));

        // Texts
        views.setTextColor(R.id.widget_header_title, primaryColor);
        views.setTextColor(R.id.widget_header_bullet, (textSecondaryColor & 0x00FFFFFF) | 0x66000000);
        views.setTextColor(R.id.widget_header_app_name, (textSecondaryColor & 0x00FFFFFF) | 0x99000000);
        views.setTextColor(R.id.widget_verse_text, textPrimaryColor);
        views.setTextColor(R.id.widget_verse_reference, primaryColor);
        views.setTextColor(R.id.widget_read_label, (textSecondaryColor & 0x00FFFFFF) | 0xCC000000);

        // Background card tint (preserves 24dp rounded corners)
        views.setInt(R.id.widget_background_image, "setColorFilter", backgroundColor);

        // Accent line
        views.setInt(R.id.widget_divider, "setColorFilter", primaryColor);

        // Icons tinting
        views.setInt(R.id.widget_header_icon, "setColorFilter", primaryColor);
        int quoteColor = (primaryColor & 0x00FFFFFF) | 0x38000000;
        views.setInt(R.id.widget_quote_icon, "setColorFilter", quoteColor);
        views.setInt(R.id.widget_read_arrow, "setColorFilter", textSecondaryColor);

        // Semi-transparent pill background using primary color
        int pillBackground = (primaryColor & 0x00FFFFFF) | 0x24000000;
        views.setInt(R.id.widget_pill_bg, "setColorFilter", pillBackground);
    }

    private static int parseColor(String hex) {
        try {
            return Color.parseColor(hex);
        } catch (Exception e) {
            return Color.parseColor("#FFAFC7F0");
        }
    }
}
