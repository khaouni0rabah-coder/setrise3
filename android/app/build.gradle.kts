import java.util.Properties

plugins {
    id("com.android.application")
    // builtInKotlin is explicitly disabled in gradle.properties, so apply the
    // Kotlin Gradle Plugin declared in settings.gradle.kts before Flutter.
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after Android and Kotlin.
    id("dev.flutter.flutter-gradle-plugin")
}

val setriseFlutterCompileSdk = flutter.compileSdkVersion
rootProject.extensions.extraProperties.set("setriseFlutterCompileSdk", setriseFlutterCompileSdk)

// Release signing must use an uploader-owned keystore. Never silently sign a
// release artifact with the Android debug certificate.
val releaseProperties = Properties()
val releasePropertiesFile = rootProject.file("key.properties")
if (releasePropertiesFile.exists()) {
    releasePropertiesFile.inputStream().use { releaseProperties.load(it) }
}

fun releaseSetting(propertyName: String, environmentName: String): String? =
    releaseProperties.getProperty(propertyName)?.takeIf { it.isNotBlank() }
        ?: providers.gradleProperty(environmentName).orNull?.takeIf { it.isNotBlank() }
        ?: providers.environmentVariable(environmentName).orNull?.takeIf { it.isNotBlank() }

val releaseStoreFile = releaseSetting("storeFile", "RELEASE_STORE_FILE")
val releaseStorePassword = releaseSetting("storePassword", "RELEASE_STORE_PASSWORD")
val releaseKeyAlias = releaseSetting("keyAlias", "RELEASE_KEY_ALIAS")
val releaseKeyPassword = releaseSetting("keyPassword", "RELEASE_KEY_PASSWORD")
val hasReleaseSigning = listOf(
    releaseStoreFile,
    releaseStorePassword,
    releaseKeyAlias,
    releaseKeyPassword,
).all { it != null } && releaseStoreFile?.let { rootProject.file(it).isFile } == true

android {
    namespace = "app.setrise.setrise"
    compileSdk = setriseFlutterCompileSdk
    ndkVersion = "29.0.14206865"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        // Test builds can override the id with SETRISE_APPLICATION_ID (set only in
        // the Tencent trial workflow). Without it the real id is used.
        applicationId = System.getenv("SETRISE_APPLICATION_ID")?.takeIf { it.isNotBlank() }
            ?: "app.setrise.setrise"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = rootProject.file(requireNotNull(releaseStoreFile))
                storePassword = requireNotNull(releaseStorePassword)
                keyAlias = requireNotNull(releaseKeyAlias)
                keyPassword = requireNotNull(releaseKeyPassword)
            }
        }
    }

    buildTypes {
        release {
            // Do not fall back to debug signing. A valid release keystore is
            // required by the assemble/bundle task guard below.
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                null
            }
        }
    }
}

// Fail with an actionable message instead of producing a release artifact
// signed with a debug key or an unsigned artifact by accident.
tasks.configureEach {
    if (name == "assembleRelease" || name == "bundleRelease") {
        doFirst {
            check(hasReleaseSigning) {
                "Release signing is not configured or the keystore file is missing. " +
                    "Add android/key.properties (storeFile, storePassword, keyAlias, " +
                    "keyPassword), with storeFile relative to the android/ directory, " +
                    "or set the corresponding RELEASE_* Gradle properties/environment variables."
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // Same dependency the official Tencent example app declares in
    // example/android/app/build.gradle.
    implementation("com.tencent.tav:libpag:4.4.35-harfbuzz")
}

flutter {
    source = "../.."
}
