// BU SATIR TÜM SORUNU ÇÖZER
import java.util.Properties

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// Bu fonksiyon, Flutter versiyon bilgilerini okumak için gereklidir
fun localProperties(key: String, file: File = project.rootProject.file("local.properties")): String {
    val properties = Properties()
    if (file.exists()) {
        properties.load(file.inputStream())
    }
    return properties.getProperty(key) ?: ""
}

android {
    namespace = "com.example.mutfak_zekasi"
    compileSdk = 34 // Veya 36, hangisi kuruluysa sorun değil.

    // --- DEĞİŞİKLİK BURADA ---
    // Her iki ustanın da aynı ölçü birimini kullanmasını sağlıyoruz.
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.mutfak_zekasi"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = 1
        versionName = "1.0"
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// KTS formatında bağımlılıkları bu şekilde ekliyoruz
dependencies {
    implementation(kotlin("stdlib"))
    implementation("androidx.multidex:multidex:2.0.1")
}

flutter {
    source = "../.."
}
