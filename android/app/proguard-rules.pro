# Regeln für die Release-Version (R8 entfernt sonst Klassen, die per Reflection genutzt werden)

# flutter_local_notifications nutzt Gson → ohne diese Regeln Absturz beim Planen von Erinnerungen
-keep class com.dexterous.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

# Google ML Kit (Pose-Erkennung)
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_** { *; }
-dontwarn com.google.mlkit.**

# Homescreen-Widget
-keep class com.henrikseebach.workouthero.WorkoutHeroWidgetProvider { *; }
-keep class es.antonborri.home_widget.** { *; }

# WorkManager / Room (genutzt von Plugins im Hintergrund).
# Ohne diese Regeln: Absturz beim Start "Failed to create an instance of androidx.work.impl.WorkDatabase"
-keep class androidx.work.** { *; }
-keep class * extends androidx.room.RoomDatabase { *; }
-keep class **_Impl { *; }
-keep class androidx.room.** { *; }
-dontwarn androidx.room.paging.**
