package com.joseph.openbible;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;
import android.content.Intent;
import android.widget.RemoteViews;
import com.joseph.openbible.MainActivity;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

public class DailyVerseWidgetProvider extends AppWidgetProvider {
    
    private static final String[] DAILY_VERSES = {
        "For God so loved the world that he gave his one and only Son, that whoever believes in him shall not perish but have eternal life.",
        "Trust in the Lord with all your heart and lean not on your own understanding.",
        "I can do all this through him who gives me strength.",
        "The Lord is my shepherd, I lack nothing.",
        "And we know that in all things God works for the good of those who love him.",
        "Be still, and know that I am God.",
        "For I know the plans I have for you, declares the Lord, plans to prosper you and not to harm you.",
        "The Lord your God is with you, the Mighty Warrior who saves.",
        "Cast all your anxiety on him because he cares for you.",
        "Jesus said, 'I am the way and the truth and the life. No one comes to the Father except through me.'"
    };
    
    private static final String[] VERSE_REFERENCES = {
        "John 3:16",
        "Proverbs 3:5",
        "Philippians 4:13",
        "Psalm 23:1",
        "Romans 8:28",
        "Psalm 46:10",
        "Jeremiah 29:11",
        "Zephaniah 3:17",
        "1 Peter 5:7",
        "John 14:6"
    };

    @Override
    public void onUpdate(Context context, AppWidgetManager appWidgetManager, int[] appWidgetIds) {
        for (int appWidgetId : appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId);
        }
    }

    static void updateAppWidget(Context context, AppWidgetManager appWidgetManager, int appWidgetId) {
        RemoteViews views = new RemoteViews(context.getPackageName(), 
            context.getResources().getIdentifier("daily_verse_widget", "layout", context.getPackageName()));
        
        // Get current time
        SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm:ss", Locale.getDefault());
        String currentTime = timeFormat.format(new Date());
        
        // Get daily verse (based on day of year)
        int dayOfYear = java.util.Calendar.getInstance().get(java.util.Calendar.DAY_OF_YEAR);
        int verseIndex = dayOfYear % DAILY_VERSES.length;
        
        // Update widget views
        views.setTextViewText(context.getResources().getIdentifier("widget_time", "id", context.getPackageName()), currentTime);
        views.setTextViewText(context.getResources().getIdentifier("widget_verse_text", "id", context.getPackageName()), DAILY_VERSES[verseIndex]);
        views.setTextViewText(context.getResources().getIdentifier("widget_verse_reference", "id", context.getPackageName()), VERSE_REFERENCES[verseIndex]);
        
        // Set up click intent to open the app
        Intent intent = new Intent(context, MainActivity.class);
        PendingIntent pendingIntent = PendingIntent.getActivity(context, 0, intent, 
            PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        views.setOnClickPendingIntent(context.getResources().getIdentifier("widget_verse_text", "id", context.getPackageName()), pendingIntent);
        
        // Tell the AppWidgetManager to perform an update on the current app widget
        appWidgetManager.updateAppWidget(appWidgetId, views);
    }
}
