# دليل تحسين الأداء وصيانة تطبيق Habit Tracker

هذا المستند يعكس البنية الفعلية الحالية للمشروع ويُلخّص التحسينات المنفّذة والأولويات القادمة.

---

## 1. البنية المعمارية الحالية

- **النمط المعماري:** Clean Architecture مقسّمة حسب الميزات (`lib/features/<feature>/{data,domain,presentation}`).
- **إدارة الحالة وحقن الاعتمادات:** `flutter_riverpod` (`AsyncNotifier` / `Notifier` / `Provider`).
- **التنقل:** `go_router` مع مسارات معرّفة في `lib/core/routes/app_routes.dart`.
- **التخزين المحلي:** `drift` (SQLite) مع DAOs منفصلة في `lib/core/database/daos/` وطبقة `KeyValueStorage` فوق SQLite.
- **الخدمات السحابية والذكاء الاصطناعي:** Firebase Auth، Cloud Firestore، Firebase Messaging، وGemini AI (`google_generative_ai`).
- **الترجمة:** `intl_utils` (العربية والإنجليزية) في `lib/l10n/`.

---

## 2. تحسينات تم تنفيذها

### أ. إصلاحات وتثبيت الإعدادات
- إصلاح دمج النصوص غير المقصود بسبب الفواصل المفقودة في قوائم النماذج داخل `lib/core/services/gemini_service.dart`.
- توحيد رقم الإصدار بين `pubspec.yaml` (`1.4.0+1`) و`AppConfig.appVersion` (`1.4.0`).
- تثبيت إصدار `material_ui: ^1.14.0` بدلاً من `any` لمنع كسر البناء المستقبلي.
- توحيد روابط GitHub في `AppConfig` و`AboutPage` وتحويل روابط تحميل الـ APK إلى **GitHub Releases**.

### ب. تفكيك الملفات الضخمة (God Files)
- **`ai_chat_providers.dart`** تم تقسيمه إلى:
  - `domain/services/ai_system_prompt_builder.dart`
  - `presentation/providers/ai_chat_di_providers.dart`
  - `presentation/providers/ai_chat_state.dart`
  - `presentation/providers/ai_chat_tool_executor.dart`
  - `presentation/providers/ai_chat_providers.dart` (منسّق رشيق + re-exports).
- **`frames_treasure_gallery_sheet.dart`** تم تقسيمه إلى widgets فرعية داخل `frames_gallery/`.
- **`setting_providers.dart`** تم تقسيمه إلى:
  - `setting_di_providers.dart`
  - `sync_providers.dart`
  - `notification_providers.dart`
  - `ai_settings_providers.dart`
  - وملف `setting_providers.dart` كـ barrel export للحفاظ على التوافق الكامل.

### ج. المراقبة ومعالجة الأخطاء
- استبدال جميع استدعاءات `debugPrint` في كود التطبيق (خارج `AppLogger` نفسه) بـ `AppLogger`.
- تحويل بلوكات `catch (_)` التي كانت تبتلع الأخطاء بصمت في `ProfileLocalDataSource` و`ProfileRemoteDataSource` و`GeminiThoughtSignatureClient` و`ThemeUtils` و`SettingRepositoryImpl` و`ProfileCelebrationHelper` و`NotificationNotifier` إلى تسجيل منظم عبر `AppLogger.warning`.

### د. نظافة المستودع والأتمتة
- إزالة `APK/app-release.apk` (74 MB) وملفات `analysis*.txt` من Git وإضافتها إلى `.gitignore`.
- إضافة `.github/workflows/ci.yml` لتشغيل `flutter analyze` و`flutter test` تلقائياً عند كل `push` و`pull_request`.

---

## 3. أولويات مقترحة للمراحل القادمة

### أ. أمان مفتاح Gemini API والترقية من الحزمة المتوقفة
- حالياً لا يزال `.env` مضمّناً في `assets` ومحمّلاً عبر `flutter_dotenv` مع حزمة `google_generative_ai` المتوقفة.
- **التوصية:** الانتقال إلى **Firebase AI Logic (`firebase_ai`) + Firebase App Check** أو تمرير الطلبات عبر **Backend Proxy** (مثل Cloud Functions أو Laravel API) لإزالة أي مفتاح من حزمة الـ APK.

### ب. متابعة تفكيك الملفات الكبيرة المتبقية
- `lib/core/services/firestore_service.dart` (874 سطر) — فصل عمليات المزامنة والتنظيف عن الواجهة العامة.
- `lib/features/profile/data/repositories/profile_repository_impl.dart` (859 سطر).
- تقليل الاعتماد على `static late` في `AppInitializer` لصالح Riverpod overrides لتسهيل الاختبار المعزول.

### ج. التحقق الدوري
- الحفاظ على `flutter analyze` بدون تحذيرات أو أخطاء.
- تشغيل `flutter test` عبر CI عند كل تعديل وعدم تجاهل أي تراجع.
- الحفاظ على فحص `mounted` قبل أي استخدام لـ `BuildContext` بعد `await`.
