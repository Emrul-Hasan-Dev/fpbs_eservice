import java.util.Properties
import java.io.FileInputStream

// key.properties ফাইল থেকে signing তথ্য (password, alias, keystore path) লোড করা হচ্ছে।
// এই ব্লকটা plugins{} ব্লকের উপরে থাকতে হবে, কারণ Gradle script এই properties
// পরে signingConfigs{} ব্লকে ব্যবহার করবে।
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
} else {
    // key.properties না পেলে বিল্ড সময় সতর্ক করার জন্য (silent fail এড়াতে)
    println("⚠️ WARNING: key.properties পাওয়া যায়নি। Release build debug key দিয়ে সাইন হতে পারে।")
}

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.fpbs.eservice"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.fpbs.eservice"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // ✅ Release keystore ব্যবহারের জন্য signing config
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildTypes {
        release {
            // আগে এখানে ছিল: signingConfig = signingConfigs.getByName("debug")
            // এখন release keystore ব্যবহার হচ্ছে — এটাই সবচেয়ে গুরুত্বপূর্ণ পরিবর্তন
            signingConfig = signingConfigs.getByName("release")

            // কোড ছোট ও অপটিমাইজ করার জন্য (production build এ ভালো অভ্যাস)
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}