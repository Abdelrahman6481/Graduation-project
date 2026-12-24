pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // Flutter 3.50 minimum is AGP 9.1.1 (Gradle 9.3.1). 9.3.1 / Gradle 9.5.0 are the
    // Flutter 3.50 template defaults and clear the "version is old" build warnings.
    id("com.android.application") version "9.3.1" apply false
    // AGP 9 ships built-in Kotlin, but this project keeps android.builtInKotlin=false
    // (see gradle.properties) so the Firebase Flutter plugins keep building.
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}

include(":app")
