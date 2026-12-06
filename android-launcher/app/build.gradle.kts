plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.rollos.launcher"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.rollos.launcher"
        // APIs usadas pelo launcher estão disponíveis a partir do Android 6.0.
        minSdk = 23
        targetSdk = 35
        versionCode = 1
        versionName = "0.1.0"
    }
}
