import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The public build's signing key (see NEXT_STEPS.md, "Releases"). The file
// and the keystore it names live outside git; never commit them.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "my.pinggan.app"
    // flutter_local_notifications 23 needs 37 (Flutter's default is 36).
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Needed by flutter_local_notifications on older Android versions.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "my.pinggan.app"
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
        if (keyProperties.isNotEmpty()) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    // One codebase, two apps that install side by side with their own data:
    //   dev  - my.pinggan.app.dev, "Pinggan Dev", for testing:
    //          flutter run --flavor dev
    //   prod - my.pinggan.app, "Pinggan", what friends download:
    //          flutter build apk --release --flavor prod
    // Lets each flavor set its own app name (resValue below).
    buildFeatures {
        resValues = true
    }

    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Pinggan Dev")
            signingConfig = signingConfigs.getByName("debug")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "Pinggan")
            signingConfig = signingConfigs.findByName("release")
        }
    }

    buildTypes {
        release {
            // Each flavor picks its key above: dev the debug key, prod the
            // release key (and no key at all without key.properties).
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

// A public build signed with anything but the release key couldn't be
// updated later, so stop instead of producing one.
tasks.configureEach {
    if (name == "assembleProdRelease" || name == "bundleProdRelease") {
        doFirst {
            if (keyProperties.isEmpty()) {
                throw GradleException(
                    "No android/key.properties: the public (prod) build needs " +
                        "the release key. See NEXT_STEPS.md, \"Releases\".",
                )
            }
        }
    }
}
