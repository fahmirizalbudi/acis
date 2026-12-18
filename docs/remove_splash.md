How to Remove the Default Native Splash Screen in Flutter (Android)
When you create a new Flutter project, it automatically includes a default native splash screen — the one that appears before your Flutter app fully loads.
Muhammad Fathy
Muhammad Fathy

Follow
2 min read
·
Nov 6, 2025

1



While it’s useful for a quick launch experience, sometimes you want a clean, transparent, or custom splash instead — for example, if you’re using a Flutter-based splash or animation.

In this article, I’ll walk you through how to remove the default native logo splash screen on Android completely.

Step 1: Open styles.xml
Go to the following file in your Flutter project:

/android/app/src/main/res/values/styles.xml
By default, Flutter’s splash setup uses a theme with a windowBackground set to a drawable that contains your app’s logo (the default Flutter logo).

We’re going to replace that with a simple transparent theme.

Replace your styles.xml content with this:

<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Theme applied while the app process is starting -->
    <style name="LaunchTheme" parent="Theme.AppCompat.Light.NoActionBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>

    <!-- Transparent theme for app window after launch -->
    <style name="Theme.App.Transparent" parent="Theme.AppCompat.Light.NoActionBar">
        <item name="android:windowIsTranslucent">true</item>
        <item name="android:windowNoTitle">true</item>
        <item name="android:windowFullscreen">true</item>
    </style>
</resources>
The key part here is the Theme.App.Transparent style — it makes your app window transparent and fullscreen, removing the default background or logo.

Step 2: Update the Android Manifest
Next, you need to tell Android to use this transparent theme when launching your Flutter activity.

Get Muhammad Fathy’s stories in your inbox
Join Medium for free to get updates from this writer.

Enter your email
Subscribe

Remember me for faster sign in

Open your AndroidManifest.xml file:

/android/app/src/main/AndroidManifest.xml
Find the <activity> tag for your MainActivity, and modify the theme attribute to point to your new transparent theme:

android:theme="@style/Theme.App.Transparent"
This change ensures that when the app starts, the transparent theme is used instead of the default splash one.

Step 3: Add AppCompat Dependency
Since we’re using Theme.AppCompat in our styles, we need to make sure the AndroidX AppCompat library is included in your project.

/android/app/build.gradle.kts
and add this inside the dependencies block:

dependencies {
    implementation("androidx.appcompat:appcompat:1.4.0")
}
Step 4: Rebuild the App
Now, rebuild your Flutter app:

flutter clean
flutter pub get
flutter run
When you launch it, you’ll notice that the default Flutter logo splash screen is gone — your app starts cleanly with your Flutter UI (or your own custom splash if you built one inside Flutter).

Final Result
After following these steps, your Flutter app’s Android startup will no longer show the default Flutter logo splash screen.

Instead, you’ll have a transparent launch screen, perfect if your Flutter app handles its own splash or wants a seamless, instant start.