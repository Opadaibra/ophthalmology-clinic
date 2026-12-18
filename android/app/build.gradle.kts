import java.util.Base64

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

fun clinicType(): String {
    val raw = project.findProperty("dart-defines")?.toString().orEmpty()
    val fromDefine = raw.split(",")
        .mapNotNull { encoded ->
            runCatching {
                String(Base64.getDecoder().decode(encoded), Charsets.UTF_8)
            }.getOrNull()
        }
        .mapNotNull { decoded ->
            val parts = decoded.split("=", limit = 2)
            if (parts.size == 2 && parts[0] == "CLINIC_TYPE") parts[1] else null
        }
        .lastOrNull()
    return (fromDefine ?: System.getenv("CLINIC_TYPE") ?: "eye").lowercase()
}

fun isGynecologyClinic(): Boolean {
    return clinicType() in setOf(
        "gyn", "gynecology", "obgyn", "women", "نساء", "نسائية"
    )
}

fun appLabel(): String {
    return when {
        clinicType() in setOf("ortho", "orthopedic", "bone", "عظام", "عظمية") -> "عيادة طب العظام"
        isGynecologyClinic() -> "عيادة النساء والتوليد"
        else -> "إدارة العيادة العينية"
    }
}

android {
    namespace = "com.example.ophthalmology_clinic"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.ophthalmology_clinic"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        resValue("string", "app_name", appLabel())
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    if (isGynecologyClinic()) {
        val generatedRes = file("${layout.buildDirectory.get().asFile}/generated/gynRes")
        generatedRes.deleteRecursively()
        copy {
            from("src/main/res")
            into(generatedRes)
            exclude("**/ic_launcher.png")
        }
        copy {
            from("src/gyn/res")
            into(generatedRes)
        }
        sourceSets.named("main") {
            res.setSrcDirs(listOf(generatedRes))
        }
    }
}

flutter {
    source = "../.."
}
