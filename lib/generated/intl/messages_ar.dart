// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ar';

  static String m0(count) => "إضافة ${count} عادات إلى قائمة العادات";

  static String m1(version) => "الإصدار الحالي v${version} • اضغط للتحميل";

  static String m2(version) => "تحديث جديد متوفر: v${version}";

  static String m3(latestVersion, currentVersion) =>
      "يتوفر إصدار جديد (v${latestVersion}) على GitHub.\nإصدارك الحالي: (v${currentVersion}).\nهل ترغب بالانتقال لتحميل التحديث الآن؟";

  static String m4(current, target) => "التقدم: ${current} / ${target}";

  static String m5(count) => "+${count} المزيد";

  static String m6(count) =>
      "${Intl.plural(count, one: 'لديك مهمة واحدة متبقية بحاجة للإنجاز اليوم.', two: 'لديك مهمتان متبقيتان بحاجة للإنجاز اليوم.', few: 'لديك ${count} مهام متبقية بحاجة للإنجاز اليوم.', many: 'لديك ${count} مهمة متبقية بحاجة للإنجاز اليوم.', other: 'لديك ${count} مهمة متبقية بحاجة للإنجاز اليوم.')}";

  static String m7(days) => "منذ ${days} يوم";

  static String m8(count) =>
      "هل أنت متأكد من حذف ${count} عادة؟ لا يمكن التراجع عن هذا الإجراء.";

  static String m9(message) => "فشل مسح البيانات: ${message}";

  static String m10(count) => "تم توليد ${count} عادات مخصصة لك";

  static String m11(hours) => "منذ ${hours} ساعة";

  static String m12(time) => "وقت الجهاز: ${time}";

  static String m13(count) => "${count} محدد";

  static String m14(level, percent) => "المستوى ${level} • ${percent}%";

  static String m15(percent) => "${percent}% من المتصدر";

  static String m16(minutes) => "منذ ${minutes} دقيقة";

  static String m17(count) => "+${count} عادات أخرى...";

  static String m18(count) => "تمت إضافة ${count} عادات إلى متتبعك بنجاح.";

  static String m19(badge) => "تم فتح وسام جديد: ${badge}";

  static String m20(unlocked, total) => "مفتوح ${unlocked} / ${total}";

  static String m21(level) => "المستوى ${level}";

  static String m22(level) => "ترقية مستوى! وصلت إلى المستوى ${level}";

  static String m23(xp) => "+${xp} XP";

  static String m24(current, target) => "${current} / ${target} نقطة";

  static String m25(level, total) => "المستوى ${level} • ${total} نقطة";

  static String m26(time) => "تم ضبط التذكير في ${time}";

  static String m27(current, total) => "خطوة ${current} من ${total}";

  static String m28(streak) => "يوم ${streak}";

  static String m29(days) => "${days}ي";

  static String m30(current, target) => "${current}/${target} يوم";

  static String m31(unlocked, total) => "مفتوح ${unlocked} من ${total}";

  static String m32(category) => "خطتك في ${category}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("حول التطبيق"),
    "account": MessageLookupByLibrary.simpleMessage("الحساب"),
    "add": MessageLookupByLibrary.simpleMessage("إضافة عادة جديدة"),
    "addFirstHabitSubtitle": MessageLookupByLibrary.simpleMessage(
      "أضف عادتك الأولى عبر زر +",
    ),
    "addHabitsToTracker": m0,
    "addNewHabit": MessageLookupByLibrary.simpleMessage("إضافة عادة جديدة..."),
    "addedSelectedHabitsSuccess": MessageLookupByLibrary.simpleMessage(
      "تمت إضافة العادات المحددة بنجاح.",
    ),
    "aiActionCelebrationTitle": MessageLookupByLibrary.simpleMessage(
      "إنجاز رائع! خطوة جديدة نحو هويتك 🔥",
    ),
    "aiActionHabitCompleted": MessageLookupByLibrary.simpleMessage(
      "تم إنجاز العادة بنجاح!",
    ),
    "aiActionHabitCreated": MessageLookupByLibrary.simpleMessage(
      "تمت إضافة العادة",
    ),
    "aiActionHabitDeleted": MessageLookupByLibrary.simpleMessage(
      "تم حذف العادة",
    ),
    "aiActionHabitUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تعديل العادة",
    ),
    "aiActionPerformanceAnalyzed": MessageLookupByLibrary.simpleMessage(
      "تم تحليل الأداء السلوكي",
    ),
    "aiActionReminderScheduled": MessageLookupByLibrary.simpleMessage(
      "تم ضبط التذكير اليومي",
    ),
    "aiActionRoutineCreated": MessageLookupByLibrary.simpleMessage(
      "تم إنشاء الروتين بنجاح",
    ),
    "aiActionUndo": MessageLookupByLibrary.simpleMessage("تراجع"),
    "aiActionUndone": MessageLookupByLibrary.simpleMessage("تم التراجع"),
    "aiActionUndoneSuccess": MessageLookupByLibrary.simpleMessage(
      "تم التراجع عن الإجراء بنجاح",
    ),
    "aiActionViewInHome": MessageLookupByLibrary.simpleMessage(
      "عرض في الرئيسية",
    ),
    "aiApiKeySubtitle": MessageLookupByLibrary.simpleMessage(
      "مفتاح Gemini مخصص لميزات الذكاء الاصطناعي",
    ),
    "aiApiKeyTitle": MessageLookupByLibrary.simpleMessage(
      "مفتاح الذكاء الاصطناعي",
    ),
    "aiCoach": MessageLookupByLibrary.simpleMessage("المدرب الذكي"),
    "aiGreeting": MessageLookupByLibrary.simpleMessage(
      "أنا هنا لدعمك في رحلتك نحو أهدافك.",
    ),
    "aiModelDialogDesc": MessageLookupByLibrary.simpleMessage(
      "اختر موديل Gemini المستخدم للمساعد الذكي، توليد الخطط، ومسح العادات.",
    ),
    "aiModelDialogTitle": MessageLookupByLibrary.simpleMessage(
      "اختيار موديل الذكاء الاصطناعي",
    ),
    "aiModelSubtitle": MessageLookupByLibrary.simpleMessage(
      "تحديد موديل Gemini المستخدم لميزات الذكاء الاصطناعي",
    ),
    "aiModelTitle": MessageLookupByLibrary.simpleMessage(
      "موديل الذكاء الاصطناعي",
    ),
    "aiServiceUnavailableTitle": MessageLookupByLibrary.simpleMessage(
      "خدمة الذكاء الاصطناعي",
    ),
    "allHabitsCompletedToday": MessageLookupByLibrary.simpleMessage(
      "تم إنجاز جميع العادات اليوم! 🎉",
    ),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "لديك حساب بالفعل؟",
    ),
    "answerRequired": MessageLookupByLibrary.simpleMessage("الإجابة مطلوبة"),
    "apiKeyChecking": MessageLookupByLibrary.simpleMessage("جاري الفحص..."),
    "apiKeyClearedSuccess": MessageLookupByLibrary.simpleMessage(
      "تمت إزالة المفتاح المخصص والعودة للمفتاح الافتراضي.",
    ),
    "apiKeyHint": MessageLookupByLibrary.simpleMessage(
      "الصق مفتاح Gemini الخاص بك (AIza...)",
    ),
    "apiKeyInvalidError": MessageLookupByLibrary.simpleMessage(
      "مفتاح API غير صالح أو غير مفعّل. يرجى التأكد منه والمحاولة مجدداً.",
    ),
    "apiKeyNotWorking": MessageLookupByLibrary.simpleMessage(
      "غير سليم أو غير مفعّل",
    ),
    "apiKeyRequired": MessageLookupByLibrary.simpleMessage(
      "يلزم إضافة مفتاح API",
    ),
    "apiKeyRequiredDialogMessage": MessageLookupByLibrary.simpleMessage(
      "هناك مشكلة في مفتاح API الخاص بالذكاء الاصطناعي، يلزم إضافة مفتاح سليم لكي تعمل خدمات الذكاء الاصطناعي.",
    ),
    "apiKeySavedSuccess": MessageLookupByLibrary.simpleMessage(
      "تم حفظ مفتاح API بنجاح",
    ),
    "apiKeyValid": MessageLookupByLibrary.simpleMessage("سليم ويعمل"),
    "apiKeyValidating": MessageLookupByLibrary.simpleMessage(
      "جاري التحقق من المفتاح...",
    ),
    "appUpdateAvailableSubtitle": m1,
    "appUpdateAvailableTitle": m2,
    "appUpdateBadge": MessageLookupByLibrary.simpleMessage("تحديث"),
    "appUpdateDialogMessage": m3,
    "appUpdateDialogTitle": MessageLookupByLibrary.simpleMessage(
      "تحديث جديد متوفر",
    ),
    "appUpdateDownloadButton": MessageLookupByLibrary.simpleMessage(
      "تحميل التحديث",
    ),
    "appUpdateLaterButton": MessageLookupByLibrary.simpleMessage("لاحقاً"),
    "appVersionAndInformation": MessageLookupByLibrary.simpleMessage(
      "لمعرفة المزيد من المعلومات",
    ),
    "appearance": MessageLookupByLibrary.simpleMessage("المظهر"),
    "areYouSureYouWantToDeleteThisHabit": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد من رغبتك في حذف هذه العادة؟",
    ),
    "authErrorDefault": MessageLookupByLibrary.simpleMessage("حدث خطأ"),
    "authErrorEmailInUse": MessageLookupByLibrary.simpleMessage(
      "البريد الإلكتروني مستخدم بالفعل",
    ),
    "authErrorGoogle": MessageLookupByLibrary.simpleMessage(
      "حدث خطأ أثناء تسجيل الدخول بواسطة Google",
    ),
    "authErrorInvalidEmail": MessageLookupByLibrary.simpleMessage(
      "البريد الإلكتروني غير صالح",
    ),
    "authErrorNetworkFailed": MessageLookupByLibrary.simpleMessage(
      "فشل الاتصال بالإنترنت",
    ),
    "authErrorSignOut": MessageLookupByLibrary.simpleMessage(
      "حدث خطأ أثناء تسجيل الخروج",
    ),
    "authErrorTooManyRequests": MessageLookupByLibrary.simpleMessage(
      "محاولات كثيرة جداً، يرجى المحاولة لاحقاً",
    ),
    "authErrorUserNotFound": MessageLookupByLibrary.simpleMessage(
      "لا يوجد مستخدم بهذا البريد الإلكتروني",
    ),
    "authErrorWeakPassword": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور ضعيفة جداً",
    ),
    "authErrorWrongPassword": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور غير صحيحة",
    ),
    "backToLogin": MessageLookupByLibrary.simpleMessage("العودة لتسجيل الدخول"),
    "backupData": MessageLookupByLibrary.simpleMessage("نسخ احتياطي"),
    "badgeActive14Desc": MessageLookupByLibrary.simpleMessage(
      "استمر بالنشاط في 14 يوماً مختلفاً.",
    ),
    "badgeActive14Title": MessageLookupByLibrary.simpleMessage("صانع العادات"),
    "badgeFirstStepDesc": MessageLookupByLibrary.simpleMessage(
      "أنجز عاداتك في يوم واحد على الأقل.",
    ),
    "badgeFirstStepTitle": MessageLookupByLibrary.simpleMessage(
      "الخطوة الأولى",
    ),
    "badgeLockedStatus": MessageLookupByLibrary.simpleMessage("مغلق"),
    "badgePerfectDayDesc": MessageLookupByLibrary.simpleMessage(
      "أكمل 100% من عاداتك في يوم واحد.",
    ),
    "badgePerfectDayTitle": MessageLookupByLibrary.simpleMessage("إنجاز كامل"),
    "badgePerfectWeekDesc": MessageLookupByLibrary.simpleMessage(
      "حقق 7 أيام مكتملة بنسبة 100%.",
    ),
    "badgePerfectWeekTitle": MessageLookupByLibrary.simpleMessage(
      "سيد الإتقان",
    ),
    "badgeProgressLabel": m4,
    "badgeStreak100Desc": MessageLookupByLibrary.simpleMessage(
      "حافظ على سلسلة التزام لمدة 100 يوم متتالي.",
    ),
    "badgeStreak100Title": MessageLookupByLibrary.simpleMessage(
      "أسطورة الاستمرارية",
    ),
    "badgeStreak14Desc": MessageLookupByLibrary.simpleMessage(
      "حافظ على زخمك لمدة 14 يوماً متتالياً.",
    ),
    "badgeStreak14Title": MessageLookupByLibrary.simpleMessage(
      "سلسلة 14 يوماً",
    ),
    "badgeStreak30Desc": MessageLookupByLibrary.simpleMessage(
      "حافظ على سلسلة التزام لمدة 30 يوماً متتالياً.",
    ),
    "badgeStreak30Title": MessageLookupByLibrary.simpleMessage("انضباط حديدي"),
    "badgeStreak365Desc": MessageLookupByLibrary.simpleMessage(
      "أكمل دورة فلكية كاملة لـ 365 يوماً متتالياً.",
    ),
    "badgeStreak365Title": MessageLookupByLibrary.simpleMessage(
      "سلسلة 365 يوماً",
    ),
    "badgeStreak3Desc": MessageLookupByLibrary.simpleMessage(
      "حافظ على سلسلة التزام لمدة 3 أيام متتالية.",
    ),
    "badgeStreak3Title": MessageLookupByLibrary.simpleMessage("بداية الشرارة"),
    "badgeStreak50Desc": MessageLookupByLibrary.simpleMessage(
      "بلغ نقطة التفرد بسلسلة تمتد 50 يوماً متتالياً.",
    ),
    "badgeStreak50Title": MessageLookupByLibrary.simpleMessage(
      "سلسلة 50 يوماً",
    ),
    "badgeStreak5Desc": MessageLookupByLibrary.simpleMessage(
      "أبقِ شعلة عاداتك مشتعلة لمدة 5 أيام متتالية.",
    ),
    "badgeStreak5Title": MessageLookupByLibrary.simpleMessage("سلسلة 5 أيام"),
    "badgeStreak7Desc": MessageLookupByLibrary.simpleMessage(
      "حافظ على سلسلة التزام لمدة 7 أيام متتالية.",
    ),
    "badgeStreak7Title": MessageLookupByLibrary.simpleMessage("محارب الأسبوع"),
    "badgeUnlockedStatus": MessageLookupByLibrary.simpleMessage("مكتسب"),
    "badgeWeeklyChampDesc": MessageLookupByLibrary.simpleMessage(
      "اجمع 350 نقطة في أسبوع واحد.",
    ),
    "badgeWeeklyChampTitle": MessageLookupByLibrary.simpleMessage("منافس ذهبي"),
    "badgeXpMasterDesc": MessageLookupByLibrary.simpleMessage(
      "اجمع 2,000 نقطة إجمالية.",
    ),
    "badgeXpMasterTitle": MessageLookupByLibrary.simpleMessage("سيد النقاط"),
    "badgesFilterAll": MessageLookupByLibrary.simpleMessage("الكل"),
    "badgesMoreCount": m5,
    "balancedModel": MessageLookupByLibrary.simpleMessage(
      "متوازن • سرعة عالية",
    ),
    "barChartIsEmpty": MessageLookupByLibrary.simpleMessage(
      "لا توجد بيانات متاحة",
    ),
    "batteryOptimizationExemptAction": MessageLookupByLibrary.simpleMessage(
      "إصلاح التنبيهات",
    ),
    "batteryOptimizationExemptSuccess": MessageLookupByLibrary.simpleMessage(
      "تم استثناء تحسين البطارية بنجاح. ستصلك التنبيهات في موعدها المحدد بدقة.",
    ),
    "batteryOptimizationWarningSubtitle": MessageLookupByLibrary.simpleMessage(
      "أنظمة توفير الطاقة (Samsung و Xiaomi) قد توقف التنبيهات في الخلفية. انقر لاستثناء التطبيق وضمان وصولها.",
    ),
    "batteryOptimizationWarningTitle": MessageLookupByLibrary.simpleMessage(
      "تحسين البطارية مفعل",
    ),
    "camera": MessageLookupByLibrary.simpleMessage("الكاميرا"),
    "cancel": MessageLookupByLibrary.simpleMessage("إلغاء"),
    "categoryLearning": MessageLookupByLibrary.simpleMessage(
      "تعلم مهارة جديدة",
    ),
    "categoryLearningDesc": MessageLookupByLibrary.simpleMessage(
      "إتقان أي مهارة ترغب بها خطوة بخطوة",
    ),
    "categoryNutrition": MessageLookupByLibrary.simpleMessage("التغذية والصحة"),
    "categoryNutritionDesc": MessageLookupByLibrary.simpleMessage(
      "تحسين نظامك الغذائي وتحقيق أهدافك الصحية",
    ),
    "categorySports": MessageLookupByLibrary.simpleMessage("الرياضة واللياقة"),
    "categorySportsDesc": MessageLookupByLibrary.simpleMessage(
      "بناء روتين لياقة بدنية منتظم ومستمر",
    ),
    "categoryStudy": MessageLookupByLibrary.simpleMessage(
      "الدراسة والتحصيل العلمي",
    ),
    "categoryStudyDesc": MessageLookupByLibrary.simpleMessage(
      "رفع مستوى أدائك وتحصيلك الأكاديمي",
    ),
    "changeAppTheme": MessageLookupByLibrary.simpleMessage(
      "تغيير ثيم ولون التطبيق",
    ),
    "chooseColor": MessageLookupByLibrary.simpleMessage("اختر لوناً"),
    "clear": MessageLookupByLibrary.simpleMessage("مسح"),
    "clearAllData": MessageLookupByLibrary.simpleMessage("مسح جميع البيانات"),
    "clearAllDataConfirm": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد من رغبتك في حذف جميع العادات والإعدادات؟ لا يمكن التراجع عن هذا الإجراء.",
    ),
    "clearChatConfirm": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد من مسح المحادثة بالكامل؟",
    ),
    "clearChatTitle": MessageLookupByLibrary.simpleMessage("مسح المحادثة"),
    "clearingData": MessageLookupByLibrary.simpleMessage(
      "جاري مسح البيانات...",
    ),
    "close": MessageLookupByLibrary.simpleMessage("إغلاق"),
    "cloudSync": MessageLookupByLibrary.simpleMessage("المزامنة السحابية"),
    "comingSoon": MessageLookupByLibrary.simpleMessage("قريباً"),
    "completed": MessageLookupByLibrary.simpleMessage("مكتمل"),
    "completedLabel": MessageLookupByLibrary.simpleMessage("مكتمل"),
    "completionRate": MessageLookupByLibrary.simpleMessage("نسبة الإنجاز"),
    "configureApiKey": MessageLookupByLibrary.simpleMessage("إعداد المفتاح"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage(
      "تأكيد كلمة المرور",
    ),
    "confirmPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى تأكيد كلمة المرور",
    ),
    "continueButton": MessageLookupByLibrary.simpleMessage("متابعة"),
    "createAccount": MessageLookupByLibrary.simpleMessage("إنشاء حساب جديد"),
    "currentlySelected": MessageLookupByLibrary.simpleMessage("المحدد حالياً"),
    "customApiKeyActive": MessageLookupByLibrary.simpleMessage(
      "المفتاح المخصص مفعّل",
    ),
    "customApiKeyDialogDesc": MessageLookupByLibrary.simpleMessage(
      "يمكنك إدخال مفتاح API الخاص بك من Google Gemini لاستخدامه بدل المفتاح الافتراضي.",
    ),
    "customApiKeyDialogTitle": MessageLookupByLibrary.simpleMessage(
      "مفتاح Gemini API",
    ),
    "customModel": MessageLookupByLibrary.simpleMessage("موديل مخصص"),
    "customModelDesc": MessageLookupByLibrary.simpleMessage(
      "أدخل أي معرّف موديل Gemini متاح لحسابك",
    ),
    "customModelHint": MessageLookupByLibrary.simpleMessage(
      "أدخل معرّف الموديل (مثل: gemini-3.5-flash)",
    ),
    "dailyReminder": MessageLookupByLibrary.simpleMessage("التذكير اليومي"),
    "dailyReminderAllCompleted": MessageLookupByLibrary.simpleMessage(
      "رائع جداً! لقد أكملت جميع مهامك اليوم بنجاح.",
    ),
    "dailyReminderBody": MessageLookupByLibrary.simpleMessage(
      "حان وقت التحقق من عاداتك اليومية!",
    ),
    "dailyReminderNoTasks": MessageLookupByLibrary.simpleMessage(
      "لا توجد مهام مسجلة بعد، ابدأ بإضافة عاداتك اليومية.",
    ),
    "dailyReminderPendingTasks": m6,
    "dailyReminderTitle": MessageLookupByLibrary.simpleMessage("متتبع العادات"),
    "dataClearedSuccess": MessageLookupByLibrary.simpleMessage(
      "تم مسح البيانات بنجاح! جاري إعادة تشغيل التطبيق...",
    ),
    "daysAgo": m7,
    "defaultApiKeyActive": MessageLookupByLibrary.simpleMessage(
      "المفتاح الافتراضي نشط",
    ),
    "defaultHabits1": MessageLookupByLibrary.simpleMessage("انقر هنا"),
    "defaultHabits2": MessageLookupByLibrary.simpleMessage(
      "<== اسحب لليسار للتعديل",
    ),
    "defaultHabits3": MessageLookupByLibrary.simpleMessage(
      "اسحب لليمين للحذف ==>",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("حذف"),
    "deleteAllHabitsAndSettings": MessageLookupByLibrary.simpleMessage(
      "حذف جميع العادات والإعدادات",
    ),
    "deleteHabit": MessageLookupByLibrary.simpleMessage("حذف العادة"),
    "deleteSelected": MessageLookupByLibrary.simpleMessage("حذف المحدد"),
    "deleteSelectedConfirm": m8,
    "detectedHabits": MessageLookupByLibrary.simpleMessage("العادات المكتشفة"),
    "dontHaveAccount": MessageLookupByLibrary.simpleMessage("ليس لديك حساب؟"),
    "drawer": MessageLookupByLibrary.simpleMessage(""),
    "drawerProfile": MessageLookupByLibrary.simpleMessage("البروفايل والترتيب"),
    "drawerReat": MessageLookupByLibrary.simpleMessage("الإحصائيات"),
    "drawerSetting": MessageLookupByLibrary.simpleMessage("الإعدادات"),
    "drawerTheme": MessageLookupByLibrary.simpleMessage("لون الثيم"),
    "drawerTopTenRank": MessageLookupByLibrary.simpleMessage("ترتيب أفضل 10"),
    "editThisHabit": MessageLookupByLibrary.simpleMessage("تعديل هذه العادة"),
    "email": MessageLookupByLibrary.simpleMessage("البريد الإلكتروني"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال بريد إلكتروني صالح",
    ),
    "emailRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال البريد الإلكتروني",
    ),
    "error": MessageLookupByLibrary.simpleMessage("خطأ"),
    "exportYourHabitData": MessageLookupByLibrary.simpleMessage(
      "تصدير بيانات العادات",
    ),
    "failedToClearData": m9,
    "fastestModel": MessageLookupByLibrary.simpleMessage("الأسرع • الافتراضي"),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("نسيت كلمة المرور؟"),
    "gallery": MessageLookupByLibrary.simpleMessage("المعرض"),
    "geminiApiKeyError": MessageLookupByLibrary.simpleMessage(
      "خطأ في إعدادات مفتاح API الخاص بـ Gemini.",
    ),
    "geminiQuotaExceeded": MessageLookupByLibrary.simpleMessage(
      "تم تجاوز حد الطلبات المسموح به. يرجى المحاولة بعد قليل.",
    ),
    "geminiServerError": MessageLookupByLibrary.simpleMessage(
      "حدث خطأ في خادم Gemini.",
    ),
    "generateMyPlan": MessageLookupByLibrary.simpleMessage("إنشاء خطتي ✨"),
    "generatePlan": MessageLookupByLibrary.simpleMessage("إنشاء خطة عادات"),
    "generatePlanSubtitle": MessageLookupByLibrary.simpleMessage(
      "اختر مجالاً وسنقوم بإنشاء خطة عادات مخصصة تناسبك تماماً.",
    ),
    "generatePlanTitle": MessageLookupByLibrary.simpleMessage(
      "ما الذي تريد\nالعمل عليه؟",
    ),
    "getKeyInfo": MessageLookupByLibrary.simpleMessage(
      "احصل على مفتاح مجاني من Google AI Studio",
    ),
    "habitNameTooLong": MessageLookupByLibrary.simpleMessage(
      "لا يمكن أن يتجاوز اسم العادة 100 حرف",
    ),
    "habitsGeneratedCount": m10,
    "hambitstate": MessageLookupByLibrary.simpleMessage("حالة العادة"),
    "hoursAgo": m11,
    "importPreviouslyExportedData": MessageLookupByLibrary.simpleMessage(
      "استيراد بيانات محفوظة مسبقاً",
    ),
    "incomplete": MessageLookupByLibrary.simpleMessage("غير مكتمل"),
    "initialGreeting": MessageLookupByLibrary.simpleMessage(
      "مرحبا. يرجى التعريف بنفسك باختصار كمدرب ذكاء اصطناعي خاص بي والتعليق على تقدم عاداتي والستريك اليوم.",
    ),
    "invalidApiKeyFormat": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال مفتاح API صالح",
    ),
    "invalidTimeDesc": MessageLookupByLibrary.simpleMessage(
      "تم اكتشاف عدم تطابق أو تلاعب في تاريخ أو وقت جهازك. لضمان دقة العادات والإحصائيات، يرجى تفعيل ضبط التاريخ والوقت تلقائياً من إعدادات الهاتف ثم إعادة المحاولة.",
    ),
    "invalidTimeDeviceTime": m12,
    "invalidTimeStillIncorrect": MessageLookupByLibrary.simpleMessage(
      "التاريخ والوقت لا يزالان غير متطابقين، يرجى ضبطهما من الإعدادات.",
    ),
    "invalidTimeTitle": MessageLookupByLibrary.simpleMessage("الوقت غير صحيح"),
    "isEmpty": MessageLookupByLibrary.simpleMessage("لا توجد عادات مسجلة بعد"),
    "itemsSelected": m13,
    "joinUs": MessageLookupByLibrary.simpleMessage("انضم إلينا"),
    "justAMoment": MessageLookupByLibrary.simpleMessage("لحظة واحدة"),
    "justNow": MessageLookupByLibrary.simpleMessage("الآن"),
    "lan": MessageLookupByLibrary.simpleMessage("اللغة"),
    "lastSync": MessageLookupByLibrary.simpleMessage("آخر مزامنة"),
    "leaderboardLevelProgress": m14,
    "leaderboardPageTitle": MessageLookupByLibrary.simpleMessage(
      "ترتيب أفضل 10 مشاركين",
    ),
    "leaderboardScoreProgress": m15,
    "leaderboardTopTenBadge": MessageLookupByLibrary.simpleMessage("أفضل 10"),
    "leaderboardTopTenTitle": MessageLookupByLibrary.simpleMessage(
      "أفضل 10 مشاركين",
    ),
    "leaderboardYourPosition": MessageLookupByLibrary.simpleMessage(
      "ترتيبك الحالي",
    ),
    "leagueBronze": MessageLookupByLibrary.simpleMessage("الدوري البرونزي"),
    "leagueDiamond": MessageLookupByLibrary.simpleMessage("الدوري الماسي"),
    "leagueGold": MessageLookupByLibrary.simpleMessage("الدوري الذهبي"),
    "leaguePlatinum": MessageLookupByLibrary.simpleMessage("الدوري البلاتيني"),
    "leagueSilver": MessageLookupByLibrary.simpleMessage("الدوري الفضي"),
    "loadingHabits": MessageLookupByLibrary.simpleMessage(
      "جاري تحميل عاداتك...",
    ),
    "login": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
    "loginRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى تسجيل الدخول أولاً",
    ),
    "loginToAccount": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
    "loginToEnableSync": MessageLookupByLibrary.simpleMessage(
      "سجل الدخول لتفعيل المزامنة والنسخ الاحتياطي",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("تسجيل الخروج"),
    "logoutConfirmMessage": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد من تسجيل الدخول؟",
    ),
    "logoutConfirmTitle": MessageLookupByLibrary.simpleMessage("تسجيل الخروج"),
    "logoutFromAccount": MessageLookupByLibrary.simpleMessage(
      "الخروج من حسابك",
    ),
    "minutesAgo": m16,
    "modelResetSuccess": MessageLookupByLibrary.simpleMessage(
      "تمت استعادة الموديل الافتراضي",
    ),
    "modelSavedSuccess": MessageLookupByLibrary.simpleMessage(
      "تم تحديث موديل الذكاء الاصطناعي بنجاح",
    ),
    "monthly": MessageLookupByLibrary.simpleMessage("تقدم الشهري"),
    "moreHabitsCount": m17,
    "name": MessageLookupByLibrary.simpleMessage("الاسم"),
    "nameRequired": MessageLookupByLibrary.simpleMessage("يرجى إدخال الاسم"),
    "noHabitsDetected": MessageLookupByLibrary.simpleMessage(
      "لم يتم العثور على عادات",
    ),
    "noHabitsDetectedDesc": MessageLookupByLibrary.simpleMessage(
      "لم نتمكن من العثور على أي مهام أو عادات واضحة في هذه الصورة. يرجى تجربة صورة أخرى.",
    ),
    "noHabitsYet": MessageLookupByLibrary.simpleMessage("لا توجد عادات بعد"),
    "notSyncedYet": MessageLookupByLibrary.simpleMessage("لم تتم المزامنة بعد"),
    "notificationTestSent": MessageLookupByLibrary.simpleMessage(
      "تم إرسال إشعار تجريبي! تفقد شريط الإشعارات.",
    ),
    "notificationTestTitle": MessageLookupByLibrary.simpleMessage(
      "تجربة الإشعار",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("الإشعارات"),
    "notificationsDisabled": MessageLookupByLibrary.simpleMessage(
      "تم تعطيل الإشعارات",
    ),
    "online": MessageLookupByLibrary.simpleMessage("متصل"),
    "optional": MessageLookupByLibrary.simpleMessage("اختياري"),
    "or": MessageLookupByLibrary.simpleMessage("أو"),
    "password": MessageLookupByLibrary.simpleMessage("كلمة المرور"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور غير متطابقة",
    ),
    "passwordRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال كلمة المرور",
    ),
    "passwordTooShort": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور يجب أن تكون 6 أحرف على الأقل",
    ),
    "paste": MessageLookupByLibrary.simpleMessage("لصق"),
    "pending": MessageLookupByLibrary.simpleMessage("قيد الانتظار"),
    "pieChartIsEmpty": MessageLookupByLibrary.simpleMessage(
      "لا توجد عادات لعرضها",
    ),
    "planActivatedDesc": m18,
    "planActivatedTitle": MessageLookupByLibrary.simpleMessage(
      "🎉 تم تفعيل الخطة!",
    ),
    "planGenerationFailed": MessageLookupByLibrary.simpleMessage(
      "فشل إنشاء الخطة. يرجى المحاولة مجدداً.",
    ),
    "pleaseAnswerToContinue": MessageLookupByLibrary.simpleMessage(
      "يرجى الإجابة عن هذا السؤال للمتابعة.",
    ),
    "profileActiveDays": MessageLookupByLibrary.simpleMessage("أيام النشاط"),
    "profileBadgeUnlockedBanner": m19,
    "profileBadges": MessageLookupByLibrary.simpleMessage("الأوسمة"),
    "profileBadgesTitle": MessageLookupByLibrary.simpleMessage(
      "الإنجازات والأوسمة",
    ),
    "profileBadgesUnlockedCount": m20,
    "profileBestStreak": MessageLookupByLibrary.simpleMessage("أفضل سلسلة"),
    "profileCloudSynced": MessageLookupByLibrary.simpleMessage("مزامنة مباشرة"),
    "profileCurrentStreak": MessageLookupByLibrary.simpleMessage(
      "السلسلة الحالية",
    ),
    "profileEditNameHint": MessageLookupByLibrary.simpleMessage(
      "أدخل اسمك أو اسمك المستعار",
    ),
    "profileEditNameTitle": MessageLookupByLibrary.simpleMessage(
      "تعديل الاسم المستعار",
    ),
    "profileEditNameTooltip": MessageLookupByLibrary.simpleMessage(
      "تعديل الاسم",
    ),
    "profileGuestBannerDesc": MessageLookupByLibrary.simpleMessage(
      "سجل الدخول لمزامنة نقاطك والدخول في الترتيب التنافسي مع الآخرين.",
    ),
    "profileGuestBannerTitle": MessageLookupByLibrary.simpleMessage(
      "نافس في لوحة المتصدرين",
    ),
    "profileGuestMode": MessageLookupByLibrary.simpleMessage("وضع الضيف"),
    "profileLeaderboardEmpty": MessageLookupByLibrary.simpleMessage(
      "لا يوجد منافسون بعد. واصل إنجاز عاداتك لتتصدر القائمة!",
    ),
    "profileLeaderboardTitle": MessageLookupByLibrary.simpleMessage(
      "لوحة المتصدرين",
    ),
    "profileLevelLabel": m21,
    "profileLevelUpBanner": m22,
    "profileLocalOnly": MessageLookupByLibrary.simpleMessage("وضع محلي"),
    "profileNameTooLong": MessageLookupByLibrary.simpleMessage(
      "يجب ألا يتجاوز الاسم 80 حرفاً",
    ),
    "profileNameUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تحديث الاسم بنجاح",
    ),
    "profilePageTitle": MessageLookupByLibrary.simpleMessage(
      "الملف الشخصي والترتيب",
    ),
    "profilePerfectDays": MessageLookupByLibrary.simpleMessage("أيام مثالية"),
    "profileRank": MessageLookupByLibrary.simpleMessage("الترتيب"),
    "profileTabAllTime": MessageLookupByLibrary.simpleMessage("الإجمالي"),
    "profileTabWeekly": MessageLookupByLibrary.simpleMessage("الأسبوعي"),
    "profileTotalXp": MessageLookupByLibrary.simpleMessage("إجمالي النقاط"),
    "profileViewButton": MessageLookupByLibrary.simpleMessage("عرض"),
    "profileWeeklyXp": MessageLookupByLibrary.simpleMessage("نقاط الأسبوع"),
    "profileXpGainedTitle": m23,
    "profileXpProgress": m24,
    "profileXpTotalHint": m25,
    "profileYouLabel": MessageLookupByLibrary.simpleMessage("أنت"),
    "quickHabitReading": MessageLookupByLibrary.simpleMessage("قراءة 15 دقيقة"),
    "quickHabitWalking": MessageLookupByLibrary.simpleMessage("مشي 20 دقيقة"),
    "quickHabitWater": MessageLookupByLibrary.simpleMessage("شرب 2 لتر ماء"),
    "rarityCommon": MessageLookupByLibrary.simpleMessage("عادي"),
    "rarityEpic": MessageLookupByLibrary.simpleMessage("ملحمي"),
    "rarityLegendary": MessageLookupByLibrary.simpleMessage("أسطوري"),
    "rarityRare": MessageLookupByLibrary.simpleMessage("نادر"),
    "ratepagetitle": MessageLookupByLibrary.simpleMessage("إحصائيات العادات"),
    "reasoningModel": MessageLookupByLibrary.simpleMessage("تفكير منطقي عميق"),
    "reliableAlarmsActive": MessageLookupByLibrary.simpleMessage(
      "التنبيهات الدقيقة مفعلة بنجاح",
    ),
    "reminderSetFor": m26,
    "remindersEnabledBody": MessageLookupByLibrary.simpleMessage(
      "ستصلك إشعارات متابعة عاداتك اليومية.",
    ),
    "remindersEnabledTitle": MessageLookupByLibrary.simpleMessage(
      "تم تفعيل التذكيرات!",
    ),
    "resetPassword": MessageLookupByLibrary.simpleMessage(
      "إعادة تعيين كلمة المرور",
    ),
    "resetPasswordDescription": MessageLookupByLibrary.simpleMessage(
      "أدخل بريدك الإلكتروني وسنرسل لك رابط لإعادة تعيين كلمة المرور",
    ),
    "resetPasswordSuccess": MessageLookupByLibrary.simpleMessage(
      "تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني",
    ),
    "resetPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "إعادة تعيين كلمة المرور",
    ),
    "resetToDefault": MessageLookupByLibrary.simpleMessage(
      "استعادة المفتاح الافتراضي",
    ),
    "restoreData": MessageLookupByLibrary.simpleMessage("استعادة البيانات"),
    "restoreFeatureWillBeAvailableInFutureUpdates":
        MessageLookupByLibrary.simpleMessage(
          "ستتوفر ميزة الاستعادة في التحديثات القادمة",
        ),
    "retry": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "sampleHabit1": MessageLookupByLibrary.simpleMessage("قراءة 15 دقيقة"),
    "sampleHabit2": MessageLookupByLibrary.simpleMessage("شرب 2 لتر ماء"),
    "save": MessageLookupByLibrary.simpleMessage("حفظ"),
    "saveSelected": MessageLookupByLibrary.simpleMessage("حفظ المحدد"),
    "scanHabitsDesc": MessageLookupByLibrary.simpleMessage(
      "استخراج المهام من الصورة تلقائياً.",
    ),
    "scanHabitsTitle": MessageLookupByLibrary.simpleMessage("مسح العادات"),
    "scanImage": MessageLookupByLibrary.simpleMessage("مسح الصورة"),
    "selectAll": MessageLookupByLibrary.simpleMessage("تحديد الكل"),
    "selectAtLeastOneHabit": MessageLookupByLibrary.simpleMessage(
      "اختر عادة واحدة على الأقل",
    ),
    "sendResetLink": MessageLookupByLibrary.simpleMessage(
      "إرسال رابط إعادة التعيين",
    ),
    "setDailyReminder": MessageLookupByLibrary.simpleMessage(
      "تعيين تذكير يومي للعادات",
    ),
    "settingPageTitle": MessageLookupByLibrary.simpleMessage("الإعدادات"),
    "showcaseAddDialogHint": MessageLookupByLibrary.simpleMessage(
      "اكتب اسم عادتك أو اختر اقتراحاً ثم اضغط إضافة.",
    ),
    "showcaseAddHabitDesc": MessageLookupByLibrary.simpleMessage(
      "اضغط على زر (+) لإنشاء عادتك الأولى خطوة بخطوة.",
    ),
    "showcaseAddHabitTitle": MessageLookupByLibrary.simpleMessage(
      "إضافة عادة جديدة",
    ),
    "showcaseCompleteHabitDesc": MessageLookupByLibrary.simpleMessage(
      "اضغط نقرة واحدة على العادة لتعليمها كمنجزة لليوم.",
    ),
    "showcaseCompleteHabitTitle": MessageLookupByLibrary.simpleMessage(
      "إنجاز العادة بالضغط",
    ),
    "showcaseCompletedToast": MessageLookupByLibrary.simpleMessage(
      "🎉 رائع! أتقنت الآن جميع خطوات إدارة العادات بنجاح.",
    ),
    "showcaseDeleteHabitDesc": MessageLookupByLibrary.simpleMessage(
      "اسحب العادة بالاتجاه المعاكس واضغط 🗑️ لحذفها.",
    ),
    "showcaseDeleteHabitTitle": MessageLookupByLibrary.simpleMessage(
      "حذف العادة بالسحب",
    ),
    "showcaseEditDialogHint": MessageLookupByLibrary.simpleMessage(
      "عدّل اسم العادة ثم اضغط تعديل لحفظ التغييرات.",
    ),
    "showcaseEditHabitDesc": MessageLookupByLibrary.simpleMessage(
      "اسحب العادة واضغط على أيقونة التعديل ✏️ لتغيير تفاصيلها.",
    ),
    "showcaseEditHabitTitle": MessageLookupByLibrary.simpleMessage(
      "تعديل العادة بالسحب",
    ),
    "showcaseFinish": MessageLookupByLibrary.simpleMessage("ابدأ الآن"),
    "showcaseNext": MessageLookupByLibrary.simpleMessage("التالي"),
    "showcasePrev": MessageLookupByLibrary.simpleMessage("السابق"),
    "showcaseReorderHabitDesc": MessageLookupByLibrary.simpleMessage(
      "اضغط مطولاً على أي عادة واسحبها لأعلى أو لأسفل لتغيير ترتيب أولوياتك.",
    ),
    "showcaseReorderHabitTitle": MessageLookupByLibrary.simpleMessage(
      "إعادة الترتيب بالضغط المطول",
    ),
    "showcaseSkip": MessageLookupByLibrary.simpleMessage("تخطي"),
    "showcaseStepIndicator": m27,
    "showcaseTutorial": MessageLookupByLibrary.simpleMessage(
      "دليل استخدام التطبيق",
    ),
    "signInWithGoogle": MessageLookupByLibrary.simpleMessage(
      "تسجيل الدخول بواسطة Google",
    ),
    "signUpWithGoogle": MessageLookupByLibrary.simpleMessage(
      "التسجيل بواسطة Google",
    ),
    "signup": MessageLookupByLibrary.simpleMessage("إنشاء حساب"),
    "skipNow": MessageLookupByLibrary.simpleMessage("تخطي الآن"),
    "smartestModel": MessageLookupByLibrary.simpleMessage("ذكاء متقدم"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage("حدث خطأ ما"),
    "streak": MessageLookupByLibrary.simpleMessage("الاستمرارية"),
    "streakDay": m28,
    "streakDayShort": m29,
    "streakDaysProgress": m30,
    "streakMysteryDesc": MessageLookupByLibrary.simpleMessage(
      "حافظ على اشتعال شعلتك لتكشف سر هذا الشعار الكوني.",
    ),
    "streakMysteryTitle": MessageLookupByLibrary.simpleMessage("وسام غامض"),
    "streakNextMilestone": MessageLookupByLibrary.simpleMessage("الهدف القادم"),
    "streakPageTitle": MessageLookupByLibrary.simpleMessage("سلسلة الالتزام"),
    "streakSectionTitle": MessageLookupByLibrary.simpleMessage(
      "سلسلة الالتزام",
    ),
    "streakUnlockedCount": m31,
    "streakViewAll": MessageLookupByLibrary.simpleMessage("عرض الكل"),
    "success": MessageLookupByLibrary.simpleMessage("معدل النجاح"),
    "summary": MessageLookupByLibrary.simpleMessage("ملخص العادات"),
    "syncError": MessageLookupByLibrary.simpleMessage("فشلت المزامنة"),
    "syncFailed": MessageLookupByLibrary.simpleMessage("فشلت المزامنة"),
    "syncNow": MessageLookupByLibrary.simpleMessage("مزامنة الآن"),
    "syncSuccess": MessageLookupByLibrary.simpleMessage("تمت المزامنة بنجاح"),
    "syncing": MessageLookupByLibrary.simpleMessage("جاري المزامنة..."),
    "systemLanguage": MessageLookupByLibrary.simpleMessage("لغة النظام"),
    "tapToApply": MessageLookupByLibrary.simpleMessage("اضغط للتطبيق"),
    "tapToEdit": MessageLookupByLibrary.simpleMessage("اضغط للإعداد"),
    "testNotification": MessageLookupByLibrary.simpleMessage("تجربة الإشعار"),
    "testNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "إرسال إشعار فوري للتحقق من عمل الإشعارات",
    ),
    "theFieldCantBeEmpty": MessageLookupByLibrary.simpleMessage(
      "لا يمكن ترك الحقل فارغاً",
    ),
    "themeNotFound": MessageLookupByLibrary.simpleMessage("الثيم غير موجود"),
    "themepage": MessageLookupByLibrary.simpleMessage("تخصيص الثيم"),
    "themepagetitle": MessageLookupByLibrary.simpleMessage("إعدادات الثيم"),
    "today": MessageLookupByLibrary.simpleMessage("تقدم اليوم"),
    "tooltipItem": MessageLookupByLibrary.simpleMessage("نفذه الآن"),
    "tooltipItemCompleted": MessageLookupByLibrary.simpleMessage("تم إنجازه"),
    "total": MessageLookupByLibrary.simpleMessage("المجموع"),
    "trendChartIsEmpty": MessageLookupByLibrary.simpleMessage(
      "بيانات غير كافية لعرض الإحصائيات",
    ),
    "tryAgain": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "typeMessage": MessageLookupByLibrary.simpleMessage("اكتب رسالة..."),
    "unexpectedError": MessageLookupByLibrary.simpleMessage(
      "حدث خطأ غير متوقع.",
    ),
    "user": MessageLookupByLibrary.simpleMessage("مستخدم"),
    "weekly": MessageLookupByLibrary.simpleMessage("تقدم الأسبوعي"),
    "yourPlanTitle": m32,
  };
}
