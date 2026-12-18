# إعداد النسخة الكاملة (بدون الـ OBD)

## 1) الحزم (من جوه فولدر المشروع autocare_ai)
flutter pub add flutter_riverpod go_router intl shared_preferences crypto timezone pdf printing
flutter pub add flutter_local_notifications:^18.0.1
flutter pub get

> ثبّتنا flutter_local_notifications على إصدار 18 عشان الكود مكتوب على الـ API بتاعه (إصدار 19 بيكسر الكود).

## 2) استبدل الملفات
- امسح lib/ و test/ القديمين وانسخ lib/ و test/ من الـ zip.

## 3) إعداد Android للإشعارات (مرة واحدة)

### أ) android/app/src/main/AndroidManifest.xml
ضيف السطر ده جوه <manifest> وقبل <application>:

    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

### أ-2) باقي صلاحيات وReceivers الإشعارات
انسخ محتوى AndroidManifest_snippet.xml (في جذر المشروع) في نفس الملف.

### ب) android/app/build.gradle.kts
جوه android { compileOptions { ... } } ضيف سطر isCoreLibraryDesugaringEnabled:

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11   // سيبه زي ما هو عندك
        targetCompatibility = JavaVersion.VERSION_11   // سيبه زي ما هو عندك
    }

وفي آخر الملف (أو لو فيه dependencies { } موجودة ضيف جواها):

    dependencies {
        coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    }

لو ملفك build.gradle (Groovy) مش .kts:
    coreLibraryDesugaringEnabled true      // جوه compileOptions
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'   // جوه dependencies

## 4) شغّل
flutter run
ولو عدّلت في Gradle: flutter clean ثم flutter run

## 5) جرّب
- Create account (حساب محلي على الجهاز) -> Add car (أو Profile > Load demo data).
- Profile > Send a test notification.
- افتح عربية > ... > Export PDF report.
- flutter test  (الاختبارات)
