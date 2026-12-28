import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The AdMob application id, from android/gradle.properties (this app's own
// record, identical to AdConfig.androidAppId). The guard below still drops
// an empty or test-publisher value so a misconfigured build runs with ads
// off instead of serving into the wrong account.
// AdMob application id for the manifest placeholder. The real id arrives from CI
// (ADMOB_APP_ID_ANDROID); Google's test publisher is the fallback so the SDK can
// initialise at all.
//
// This used to resolve to an empty string when no real id was supplied, and an
// empty id does not mean "no ads": the Ads SDK throws inside
// MobileAdsInitProvider while the process starts, so a build with no AdMob app
// record installed, opened and closed - the same symptom as the R8 launch crash,
// from a different cause. An optional SDK whose configuration is missing must
// degrade to no ads, never to a dead process. The Dart side still refuses to
// request an ad unless the unit ids are real, so a build that falls back here
// shows nothing and earns nothing, and a real id restores ads with no other
// change.
val admobRealId: String? =
    (System.getenv("ADMOB_APP_ID_ANDROID")
        ?: (project.findProperty("ADMOB_APP_ID_ANDROID") as String?))
        ?.trim()
        ?.takeIf { it.startsWith("ca-app-pub-") && !it.startsWith("ca-app-pub-3940256099942544") }
val admobAppId: String = admobRealId ?: "ca-app-pub-3940256099942544~3347511713"

if (admobRealId == null) {
    val admobMessage = listOf(
        "==============================================================",
        "ADMOB: this build has no real AdMob application id.",
        "  The SDK initialises against Google's test publisher so the",
        "  process can start; no ad is requested and nothing is earned.",
        "  Set ADMOB_APP_ID_ANDROID to this app's app id from AdMob.",
        "  Pass -PrequireAdmobAppId=true to make this a build failure.",
        "==============================================================",
    ).joinToString("\n")
    if ((project.findProperty("requireAdmobAppId") as String?) == "true") {
        throw GradleException(admobMessage)
    }
    logger.warn(admobMessage)
} else {
    logger.lifecycle("ADMOB: application id $admobAppId")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

val keyParts = listOf("storePassword", "keyAlias", "storeFile")
val missingKeyParts = keyParts.filter { keystoreProperties.getProperty(it).isNullOrBlank() }
val hasReleaseKey = keystorePropertiesFile.exists() && missingKeyParts.isEmpty()

// A debug-signed bundle is only ever a local convenience. A bundle built on CI is
// the only kind that can reach a store, so a CI release build with no complete
// key is a build that must fail here, in words that say what to set, rather than
// produce an artifact that is quietly signed with the debug certificate and then
// rejected at upload - or worse, accepted once and pinned to that certificate.
val isCi: Boolean =
    System.getenv("CI") == "true" || System.getenv("GITHUB_ACTIONS") == "true"
val releaseRequested: Boolean =
    gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) }
if (isCi && releaseRequested && !hasReleaseKey) {
    throw GradleException(
        listOf(
            "SIGNING: a CI release build has no complete signing key.",
            "  android/key.properties is " +
                (if (keystorePropertiesFile.exists()) "present" else "missing") +
                " and lacks: " + (missingKeyParts.joinToString(", ").ifEmpty { "nothing" }),
            "  A CI-built bundle cannot be signed with the debug certificate.",
            "  Set the keystore secrets (storePassword, keyAlias, keyPassword, storeFile)",
            "  so the release workflow writes a complete android/key.properties.",
            "  A local release build still falls back to the debug key.",
        ).joinToString("\n"),
    )
}

android {
    namespace = "com.roidnet.toddlerspeech"
    compileSdk = maxOf(36, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    lint {
        checkReleaseBuilds = false
    }


    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.roidnet.toddlerspeech"
        manifestPlaceholders["admobAppId"] = admobAppId
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(24, flutter.minSdkVersion) // Unity mediation requires API 24+
        targetSdk = maxOf(36, flutter.targetSdkVersion)
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Release key comes from CI secrets only; a local build with no
            // complete key still falls back to debug signing, and a CI release
            // build with no complete key fails above instead of getting here.
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
