// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(count) => "Add ${count} Habit(s) to Tracker";

  static String m1(version) => "Current v${version} • Tap to download";

  static String m2(version) => "New Update Available: v${version}";

  static String m3(latestVersion, currentVersion) =>
      "A new version (v${latestVersion}) is available on GitHub.\nYour current version: (v${currentVersion}).\nWould you like to download the update now?";

  static String m4(current, target) => "Progress: ${current} / ${target}";

  static String m5(count) => "+${count} more";

  static String m6(count) =>
      "${Intl.plural(count, one: 'You have 1 task left to complete today.', other: 'You have ${count} tasks left to complete today.')}";

  static String m7(days) => "${days} days ago";

  static String m8(count) =>
      "Are you sure you want to delete ${count} habit(s)? This action cannot be undone.";

  static String m9(message) => "Failed to clear data: ${message}";

  static String m10(count) => "${count} habits generated for you";

  static String m11(hours) => "${hours} hours ago";

  static String m12(time) => "Device Time: ${time}";

  static String m13(count) => "${count} Selected";

  static String m14(level, percent) => "Lv ${level} • ${percent}%";

  static String m15(percent) => "${percent}% of #1";

  static String m16(minutes) => "${minutes} minutes ago";

  static String m17(count) => "+${count} more habits...";

  static String m18(count) => "${count} habits added to your tracker.";

  static String m19(badge) => "New Badge Unlocked: ${badge}";

  static String m20(unlocked, total) => "${unlocked} / ${total} Unlocked";

  static String m21(level) => "Level ${level}";

  static String m22(level) => "Level Up! You reached Level ${level}";

  static String m23(xp) => "+${xp} XP";

  static String m24(current, target) => "${current} / ${target} XP";

  static String m25(level, total) => "Level ${level} • ${total} XP";

  static String m26(time) => "Reminder set for ${time}";

  static String m27(current, total) => "Step ${current} of ${total}";

  static String m28(streak) => "Day ${streak}";

  static String m29(days) => "${days}d";

  static String m30(current, target) => "${current}/${target} days";

  static String m31(unlocked, total) => "${unlocked} of ${total} unlocked";

  static String m32(category) => "Your ${category} Plan";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "account": MessageLookupByLibrary.simpleMessage("Account"),
    "add": MessageLookupByLibrary.simpleMessage("Add new habit"),
    "addFirstHabitSubtitle": MessageLookupByLibrary.simpleMessage(
      "Add your first habit with the + button",
    ),
    "addHabitsToTracker": m0,
    "addNewHabit": MessageLookupByLibrary.simpleMessage("Add new Habit..."),
    "addedSelectedHabitsSuccess": MessageLookupByLibrary.simpleMessage(
      "Added the selected habits successfully.",
    ),
    "aiActionCelebrationTitle": MessageLookupByLibrary.simpleMessage(
      "Great Win! A step toward your identity 🔥",
    ),
    "aiActionHabitCompleted": MessageLookupByLibrary.simpleMessage(
      "Habit Completed Successfully!",
    ),
    "aiActionHabitCreated": MessageLookupByLibrary.simpleMessage("Habit Added"),
    "aiActionHabitDeleted": MessageLookupByLibrary.simpleMessage(
      "Habit Deleted",
    ),
    "aiActionHabitUpdated": MessageLookupByLibrary.simpleMessage(
      "Habit Updated",
    ),
    "aiActionPerformanceAnalyzed": MessageLookupByLibrary.simpleMessage(
      "Performance Analyzed",
    ),
    "aiActionReminderScheduled": MessageLookupByLibrary.simpleMessage(
      "Daily Reminder Scheduled",
    ),
    "aiActionRoutineCreated": MessageLookupByLibrary.simpleMessage(
      "Routine Created Successfully",
    ),
    "aiActionUndo": MessageLookupByLibrary.simpleMessage("Undo"),
    "aiActionUndone": MessageLookupByLibrary.simpleMessage("Undone"),
    "aiActionUndoneSuccess": MessageLookupByLibrary.simpleMessage(
      "Action undone successfully",
    ),
    "aiActionViewInHome": MessageLookupByLibrary.simpleMessage("View in Home"),
    "aiApiKeySubtitle": MessageLookupByLibrary.simpleMessage(
      "Custom Gemini API key for AI features",
    ),
    "aiApiKeyTitle": MessageLookupByLibrary.simpleMessage("AI API Key"),
    "aiCoach": MessageLookupByLibrary.simpleMessage("AI Coach"),
    "aiGreeting": MessageLookupByLibrary.simpleMessage(
      "I\'m here to support you in your journey towards your goals.",
    ),
    "aiModelDialogDesc": MessageLookupByLibrary.simpleMessage(
      "Select the Gemini AI model to use for habit coaching, plan generation, and AI chat.",
    ),
    "aiModelDialogTitle": MessageLookupByLibrary.simpleMessage(
      "Choose AI Model",
    ),
    "aiModelSubtitle": MessageLookupByLibrary.simpleMessage(
      "Select Gemini model for AI features",
    ),
    "aiModelTitle": MessageLookupByLibrary.simpleMessage("AI Model"),
    "aiServiceUnavailableTitle": MessageLookupByLibrary.simpleMessage(
      "AI Service Unavailable",
    ),
    "allHabitsCompletedToday": MessageLookupByLibrary.simpleMessage(
      "All habits completed today! 🎉",
    ),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Already have an account?",
    ),
    "answerRequired": MessageLookupByLibrary.simpleMessage("Answer required"),
    "apiKeyChecking": MessageLookupByLibrary.simpleMessage("Checking..."),
    "apiKeyClearedSuccess": MessageLookupByLibrary.simpleMessage(
      "Custom API key removed. Using default key.",
    ),
    "apiKeyHint": MessageLookupByLibrary.simpleMessage(
      "Paste your Gemini API key (AIza...)",
    ),
    "apiKeyInvalidError": MessageLookupByLibrary.simpleMessage(
      "The API key is invalid or has expired. Please verify and try again.",
    ),
    "apiKeyNotWorking": MessageLookupByLibrary.simpleMessage("Not Working"),
    "apiKeyRequired": MessageLookupByLibrary.simpleMessage("API Key Required"),
    "apiKeyRequiredDialogMessage": MessageLookupByLibrary.simpleMessage(
      "There is an issue with the AI API key. A valid API key must be added for AI services to work.",
    ),
    "apiKeySavedSuccess": MessageLookupByLibrary.simpleMessage(
      "API key saved successfully",
    ),
    "apiKeyValid": MessageLookupByLibrary.simpleMessage("Working"),
    "apiKeyValidating": MessageLookupByLibrary.simpleMessage(
      "Validating key...",
    ),
    "appUpdateAvailableSubtitle": m1,
    "appUpdateAvailableTitle": m2,
    "appUpdateBadge": MessageLookupByLibrary.simpleMessage("UPDATE"),
    "appUpdateDialogMessage": m3,
    "appUpdateDialogTitle": MessageLookupByLibrary.simpleMessage(
      "New Update Available",
    ),
    "appUpdateDownloadButton": MessageLookupByLibrary.simpleMessage(
      "Download Update",
    ),
    "appUpdateLaterButton": MessageLookupByLibrary.simpleMessage("Later"),
    "appVersionAndInformation": MessageLookupByLibrary.simpleMessage(
      "for more information",
    ),
    "appearance": MessageLookupByLibrary.simpleMessage("Appearance"),
    "areYouSureYouWantToDeleteThisHabit": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this habit?",
    ),
    "authErrorDefault": MessageLookupByLibrary.simpleMessage(
      "An error occurred",
    ),
    "authErrorEmailInUse": MessageLookupByLibrary.simpleMessage(
      "Email already in use",
    ),
    "authErrorGoogle": MessageLookupByLibrary.simpleMessage(
      "An error occurred during Google sign-in",
    ),
    "authErrorInvalidEmail": MessageLookupByLibrary.simpleMessage(
      "Invalid email",
    ),
    "authErrorNetworkFailed": MessageLookupByLibrary.simpleMessage(
      "Network connection failed",
    ),
    "authErrorSignOut": MessageLookupByLibrary.simpleMessage(
      "An error occurred during sign-out",
    ),
    "authErrorTooManyRequests": MessageLookupByLibrary.simpleMessage(
      "Too many requests, please try again later",
    ),
    "authErrorUserNotFound": MessageLookupByLibrary.simpleMessage(
      "No user found with this email",
    ),
    "authErrorWeakPassword": MessageLookupByLibrary.simpleMessage(
      "Password is too weak",
    ),
    "authErrorWrongPassword": MessageLookupByLibrary.simpleMessage(
      "Wrong password",
    ),
    "backToLogin": MessageLookupByLibrary.simpleMessage("Back to Login"),
    "backupData": MessageLookupByLibrary.simpleMessage("Backup Data"),
    "badgeActive14Desc": MessageLookupByLibrary.simpleMessage(
      "Stay active across 14 different days.",
    ),
    "badgeActive14Title": MessageLookupByLibrary.simpleMessage("Habit Builder"),
    "badgeFirstStepDesc": MessageLookupByLibrary.simpleMessage(
      "Complete your habits on at least 1 active day.",
    ),
    "badgeFirstStepTitle": MessageLookupByLibrary.simpleMessage("First Step"),
    "badgeLockedStatus": MessageLookupByLibrary.simpleMessage("Locked"),
    "badgePerfectDayDesc": MessageLookupByLibrary.simpleMessage(
      "Complete 100% of your habits in a single day.",
    ),
    "badgePerfectDayTitle": MessageLookupByLibrary.simpleMessage("Clean Sweep"),
    "badgePerfectWeekDesc": MessageLookupByLibrary.simpleMessage(
      "Achieve 7 perfect 100% completion days.",
    ),
    "badgePerfectWeekTitle": MessageLookupByLibrary.simpleMessage(
      "Perfectionist",
    ),
    "badgeProgressLabel": m4,
    "badgeStreak100Desc": MessageLookupByLibrary.simpleMessage(
      "Maintain a 100-day habit streak.",
    ),
    "badgeStreak100Title": MessageLookupByLibrary.simpleMessage(
      "Unstoppable Legend",
    ),
    "badgeStreak14Desc": MessageLookupByLibrary.simpleMessage(
      "Maintain your momentum for 14 consecutive days.",
    ),
    "badgeStreak14Title": MessageLookupByLibrary.simpleMessage("14-Day Streak"),
    "badgeStreak30Desc": MessageLookupByLibrary.simpleMessage(
      "Maintain a 30-day habit streak.",
    ),
    "badgeStreak30Title": MessageLookupByLibrary.simpleMessage(
      "Iron Discipline",
    ),
    "badgeStreak365Desc": MessageLookupByLibrary.simpleMessage(
      "Complete an entire orbit of 365 consecutive days.",
    ),
    "badgeStreak365Title": MessageLookupByLibrary.simpleMessage(
      "365-Day Streak",
    ),
    "badgeStreak3Desc": MessageLookupByLibrary.simpleMessage(
      "Maintain a 3-day habit streak.",
    ),
    "badgeStreak3Title": MessageLookupByLibrary.simpleMessage("Spark Ignited"),
    "badgeStreak50Desc": MessageLookupByLibrary.simpleMessage(
      "Reach the singularity with a 50-day streak.",
    ),
    "badgeStreak50Title": MessageLookupByLibrary.simpleMessage("50-Day Streak"),
    "badgeStreak5Desc": MessageLookupByLibrary.simpleMessage(
      "Keep your habit flame lit for 5 consecutive days.",
    ),
    "badgeStreak5Title": MessageLookupByLibrary.simpleMessage("5-Day Streak"),
    "badgeStreak7Desc": MessageLookupByLibrary.simpleMessage(
      "Maintain a 7-day habit streak.",
    ),
    "badgeStreak7Title": MessageLookupByLibrary.simpleMessage("Week Warrior"),
    "badgeUnlockedStatus": MessageLookupByLibrary.simpleMessage("Unlocked"),
    "badgeWeeklyChampDesc": MessageLookupByLibrary.simpleMessage(
      "Earn 350 XP in a single week.",
    ),
    "badgeWeeklyChampTitle": MessageLookupByLibrary.simpleMessage(
      "Gold Contender",
    ),
    "badgeXpMasterDesc": MessageLookupByLibrary.simpleMessage(
      "Accumulate 2,000 Total XP.",
    ),
    "badgeXpMasterTitle": MessageLookupByLibrary.simpleMessage("XP Master"),
    "badgesFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "badgesMoreCount": m5,
    "balancedModel": MessageLookupByLibrary.simpleMessage(
      "Balanced • High Speed",
    ),
    "barChartIsEmpty": MessageLookupByLibrary.simpleMessage(
      "No habit data available",
    ),
    "batteryOptimizationExemptAction": MessageLookupByLibrary.simpleMessage(
      "Fix Alarms",
    ),
    "batteryOptimizationExemptSuccess": MessageLookupByLibrary.simpleMessage(
      "Battery optimization exempted. Alarms will trigger reliably on time.",
    ),
    "batteryOptimizationWarningSubtitle": MessageLookupByLibrary.simpleMessage(
      "OEM battery savers (Samsung, Xiaomi) may silence your alarms. Tap to exempt the app from power restrictions.",
    ),
    "batteryOptimizationWarningTitle": MessageLookupByLibrary.simpleMessage(
      "Battery Optimization Active",
    ),
    "camera": MessageLookupByLibrary.simpleMessage("Camera"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "categoryLearning": MessageLookupByLibrary.simpleMessage(
      "Learn a New Skill",
    ),
    "categoryLearningDesc": MessageLookupByLibrary.simpleMessage(
      "Master any skill step by step",
    ),
    "categoryNutrition": MessageLookupByLibrary.simpleMessage("Nutrition"),
    "categoryNutritionDesc": MessageLookupByLibrary.simpleMessage(
      "Improve your diet and reach your health goals",
    ),
    "categorySports": MessageLookupByLibrary.simpleMessage("Sports & Fitness"),
    "categorySportsDesc": MessageLookupByLibrary.simpleMessage(
      "Build a consistent fitness routine",
    ),
    "categoryStudy": MessageLookupByLibrary.simpleMessage("Study"),
    "categoryStudyDesc": MessageLookupByLibrary.simpleMessage(
      "Boost your academic performance",
    ),
    "changeAppTheme": MessageLookupByLibrary.simpleMessage(
      "Change app theme and color",
    ),
    "chooseColor": MessageLookupByLibrary.simpleMessage("Choose Color"),
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearAllData": MessageLookupByLibrary.simpleMessage("Clear All Data"),
    "clearAllDataConfirm": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete all habits and settings? This action cannot be undone.",
    ),
    "clearChatConfirm": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to clear the conversation?",
    ),
    "clearChatTitle": MessageLookupByLibrary.simpleMessage("Clear Chat"),
    "clearingData": MessageLookupByLibrary.simpleMessage("Clearing data..."),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "cloudSync": MessageLookupByLibrary.simpleMessage("Cloud Sync"),
    "comingSoon": MessageLookupByLibrary.simpleMessage("Coming Soon"),
    "completed": MessageLookupByLibrary.simpleMessage("Completed"),
    "completedLabel": MessageLookupByLibrary.simpleMessage("Completed"),
    "completionRate": MessageLookupByLibrary.simpleMessage("Completion Rate"),
    "configureApiKey": MessageLookupByLibrary.simpleMessage("Configure Key"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("Confirm Password"),
    "confirmPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "Please confirm your password",
    ),
    "continueButton": MessageLookupByLibrary.simpleMessage("Continue"),
    "createAccount": MessageLookupByLibrary.simpleMessage("Create Account"),
    "currentlySelected": MessageLookupByLibrary.simpleMessage(
      "Currently Selected",
    ),
    "customApiKeyActive": MessageLookupByLibrary.simpleMessage(
      "Custom key active",
    ),
    "customApiKeyDialogDesc": MessageLookupByLibrary.simpleMessage(
      "You can provide your own Gemini API key to use for AI features instead of the default key.",
    ),
    "customApiKeyDialogTitle": MessageLookupByLibrary.simpleMessage(
      "Gemini API Key",
    ),
    "customModel": MessageLookupByLibrary.simpleMessage("Custom Model"),
    "customModelDesc": MessageLookupByLibrary.simpleMessage(
      "Specify any other accessible Gemini model ID",
    ),
    "customModelHint": MessageLookupByLibrary.simpleMessage(
      "Enter model ID (e.g. gemini-3.5-flash)",
    ),
    "dailyReminder": MessageLookupByLibrary.simpleMessage("Daily Reminder"),
    "dailyReminderAllCompleted": MessageLookupByLibrary.simpleMessage(
      "Awesome! You have completed all your tasks for today.",
    ),
    "dailyReminderBody": MessageLookupByLibrary.simpleMessage(
      "Time to check your habits!",
    ),
    "dailyReminderNoTasks": MessageLookupByLibrary.simpleMessage(
      "No tasks registered yet. Start adding your daily habits today.",
    ),
    "dailyReminderPendingTasks": m6,
    "dailyReminderTitle": MessageLookupByLibrary.simpleMessage("Habit Tracker"),
    "dataClearedSuccess": MessageLookupByLibrary.simpleMessage(
      "Data cleared successfully! Restarting app...",
    ),
    "daysAgo": m7,
    "defaultApiKeyActive": MessageLookupByLibrary.simpleMessage(
      "Default system key active",
    ),
    "defaultHabits1": MessageLookupByLibrary.simpleMessage("Click here"),
    "defaultHabits2": MessageLookupByLibrary.simpleMessage(
      "<== Swipe left to edit",
    ),
    "defaultHabits3": MessageLookupByLibrary.simpleMessage(
      "Swipe right to delete ==>",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteAllHabitsAndSettings": MessageLookupByLibrary.simpleMessage(
      "Delete all habits and settings",
    ),
    "deleteHabit": MessageLookupByLibrary.simpleMessage("Delete Habit"),
    "deleteSelected": MessageLookupByLibrary.simpleMessage("Delete Selected"),
    "deleteSelectedConfirm": m8,
    "detectedHabits": MessageLookupByLibrary.simpleMessage("Detected Habits"),
    "dontHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Don\'t have an account?",
    ),
    "drawer": MessageLookupByLibrary.simpleMessage(""),
    "drawerProfile": MessageLookupByLibrary.simpleMessage("Profile & Ranks"),
    "drawerReat": MessageLookupByLibrary.simpleMessage("Statistics"),
    "drawerSetting": MessageLookupByLibrary.simpleMessage("Setting"),
    "drawerTheme": MessageLookupByLibrary.simpleMessage("Theme Color"),
    "drawerTopTenRank": MessageLookupByLibrary.simpleMessage("Top 10 Rank"),
    "editThisHabit": MessageLookupByLibrary.simpleMessage("Edit This Habit"),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid email",
    ),
    "emailRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter your email",
    ),
    "error": MessageLookupByLibrary.simpleMessage("Error"),
    "exportYourHabitData": MessageLookupByLibrary.simpleMessage(
      "Export your habit data",
    ),
    "failedToClearData": m9,
    "fastestModel": MessageLookupByLibrary.simpleMessage("Fastest • Default"),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("Forgot Password?"),
    "gallery": MessageLookupByLibrary.simpleMessage("Gallery"),
    "geminiApiKeyError": MessageLookupByLibrary.simpleMessage(
      "Invalid Gemini API key configuration.",
    ),
    "geminiQuotaExceeded": MessageLookupByLibrary.simpleMessage(
      "API rate limit exceeded. Please try again in a moment.",
    ),
    "geminiServerError": MessageLookupByLibrary.simpleMessage(
      "Gemini server error.",
    ),
    "generateMyPlan": MessageLookupByLibrary.simpleMessage(
      "Generate My Plan ✨",
    ),
    "generatePlan": MessageLookupByLibrary.simpleMessage("Generate a Plan"),
    "generatePlanSubtitle": MessageLookupByLibrary.simpleMessage(
      "Choose a category and we\'ll build a personalized habit plan just for you.",
    ),
    "generatePlanTitle": MessageLookupByLibrary.simpleMessage(
      "What do you want\nto work on?",
    ),
    "getKeyInfo": MessageLookupByLibrary.simpleMessage(
      "Get a free API key from Google AI Studio",
    ),
    "habitNameTooLong": MessageLookupByLibrary.simpleMessage(
      "Habit name cannot exceed 100 characters",
    ),
    "habitsGeneratedCount": m10,
    "hambitstate": MessageLookupByLibrary.simpleMessage("Habit State"),
    "hoursAgo": m11,
    "importPreviouslyExportedData": MessageLookupByLibrary.simpleMessage(
      "Import previously exported data",
    ),
    "incomplete": MessageLookupByLibrary.simpleMessage("Incomplete"),
    "initialGreeting": MessageLookupByLibrary.simpleMessage(
      "Hello. Please introduce yourself briefly as my AI coach and comment on my habit progress and streak today.",
    ),
    "invalidApiKeyFormat": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid API key",
    ),
    "invalidTimeDesc": MessageLookupByLibrary.simpleMessage(
      "A date or time discrepancy was detected on your device. Please enable automatic date & time in your device settings, then try again.",
    ),
    "invalidTimeDeviceTime": m12,
    "invalidTimeStillIncorrect": MessageLookupByLibrary.simpleMessage(
      "Date and time are still not synchronized. Please adjust them in Settings.",
    ),
    "invalidTimeTitle": MessageLookupByLibrary.simpleMessage(
      "Incorrect Date & Time",
    ),
    "isEmpty": MessageLookupByLibrary.simpleMessage("No habits tracked yet"),
    "itemsSelected": m13,
    "joinUs": MessageLookupByLibrary.simpleMessage("Join Us"),
    "justAMoment": MessageLookupByLibrary.simpleMessage("Just a moment"),
    "justNow": MessageLookupByLibrary.simpleMessage("Just now"),
    "lan": MessageLookupByLibrary.simpleMessage("Language"),
    "lastSync": MessageLookupByLibrary.simpleMessage("Last sync"),
    "leaderboardLevelProgress": m14,
    "leaderboardPageTitle": MessageLookupByLibrary.simpleMessage(
      "Top 10 Ranking",
    ),
    "leaderboardScoreProgress": m15,
    "leaderboardTopTenBadge": MessageLookupByLibrary.simpleMessage("Top 10"),
    "leaderboardTopTenTitle": MessageLookupByLibrary.simpleMessage(
      "Top 10 Participants",
    ),
    "leaderboardYourPosition": MessageLookupByLibrary.simpleMessage(
      "Your Rank",
    ),
    "leagueBronze": MessageLookupByLibrary.simpleMessage("Bronze League"),
    "leagueDiamond": MessageLookupByLibrary.simpleMessage("Diamond League"),
    "leagueGold": MessageLookupByLibrary.simpleMessage("Gold League"),
    "leaguePlatinum": MessageLookupByLibrary.simpleMessage("Platinum League"),
    "leagueSilver": MessageLookupByLibrary.simpleMessage("Silver League"),
    "loadingHabits": MessageLookupByLibrary.simpleMessage(
      "Loading your habits...",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "loginRequired": MessageLookupByLibrary.simpleMessage("Please login first"),
    "loginToAccount": MessageLookupByLibrary.simpleMessage("Login to Account"),
    "loginToEnableSync": MessageLookupByLibrary.simpleMessage(
      "Login to enable cloud sync and backup",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "logoutConfirmMessage": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to logout?",
    ),
    "logoutConfirmTitle": MessageLookupByLibrary.simpleMessage("Logout"),
    "logoutFromAccount": MessageLookupByLibrary.simpleMessage(
      "Logout from your account",
    ),
    "minutesAgo": m16,
    "modelResetSuccess": MessageLookupByLibrary.simpleMessage(
      "Reset to default AI model",
    ),
    "modelSavedSuccess": MessageLookupByLibrary.simpleMessage(
      "AI model updated successfully",
    ),
    "monthly": MessageLookupByLibrary.simpleMessage("Monthly Progress"),
    "moreHabitsCount": m17,
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter your name",
    ),
    "noHabitsDetected": MessageLookupByLibrary.simpleMessage(
      "No Habits Detected",
    ),
    "noHabitsDetectedDesc": MessageLookupByLibrary.simpleMessage(
      "We could not find any clear tasks or habits in this image. Please try another one.",
    ),
    "noHabitsYet": MessageLookupByLibrary.simpleMessage("No habits yet"),
    "notSyncedYet": MessageLookupByLibrary.simpleMessage("Not synced yet"),
    "notificationTestSent": MessageLookupByLibrary.simpleMessage(
      "Test notification sent! Check your notification bar.",
    ),
    "notificationTestTitle": MessageLookupByLibrary.simpleMessage(
      "Notification Test",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "notificationsDisabled": MessageLookupByLibrary.simpleMessage(
      "Notifications disabled",
    ),
    "online": MessageLookupByLibrary.simpleMessage("Online"),
    "optional": MessageLookupByLibrary.simpleMessage("Optional"),
    "or": MessageLookupByLibrary.simpleMessage("OR"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
    "passwordRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter your password",
    ),
    "passwordTooShort": MessageLookupByLibrary.simpleMessage(
      "Password must be at least 6 characters",
    ),
    "paste": MessageLookupByLibrary.simpleMessage("Paste"),
    "pending": MessageLookupByLibrary.simpleMessage("Pending"),
    "pieChartIsEmpty": MessageLookupByLibrary.simpleMessage(
      "No habits to display",
    ),
    "planActivatedDesc": m18,
    "planActivatedTitle": MessageLookupByLibrary.simpleMessage(
      "🎉 Plan activated!",
    ),
    "planGenerationFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to generate plan. Please try again.",
    ),
    "pleaseAnswerToContinue": MessageLookupByLibrary.simpleMessage(
      "Please answer this question to continue.",
    ),
    "profileActiveDays": MessageLookupByLibrary.simpleMessage("Active Days"),
    "profileBadgeUnlockedBanner": m19,
    "profileBadges": MessageLookupByLibrary.simpleMessage("Badges"),
    "profileBadgesTitle": MessageLookupByLibrary.simpleMessage(
      "Achievements & Badges",
    ),
    "profileBadgesUnlockedCount": m20,
    "profileBestStreak": MessageLookupByLibrary.simpleMessage("Best Streak"),
    "profileCloudSynced": MessageLookupByLibrary.simpleMessage("Live Synced"),
    "profileCurrentStreak": MessageLookupByLibrary.simpleMessage(
      "Current Streak",
    ),
    "profileEditNameHint": MessageLookupByLibrary.simpleMessage(
      "Enter your display name or nickname",
    ),
    "profileEditNameTitle": MessageLookupByLibrary.simpleMessage(
      "Edit Nickname",
    ),
    "profileEditNameTooltip": MessageLookupByLibrary.simpleMessage("Edit name"),
    "profileGuestBannerDesc": MessageLookupByLibrary.simpleMessage(
      "Sign in to sync your score, earn ranks, and compete with others.",
    ),
    "profileGuestBannerTitle": MessageLookupByLibrary.simpleMessage(
      "Compete on the Leaderboard",
    ),
    "profileGuestMode": MessageLookupByLibrary.simpleMessage("Guest Mode"),
    "profileLeaderboardEmpty": MessageLookupByLibrary.simpleMessage(
      "No competitors yet. Keep completing habits to lead the board!",
    ),
    "profileLeaderboardTitle": MessageLookupByLibrary.simpleMessage(
      "Leaderboard",
    ),
    "profileLevelLabel": m21,
    "profileLevelUpBanner": m22,
    "profileLocalOnly": MessageLookupByLibrary.simpleMessage("Local Mode"),
    "profileNameTooLong": MessageLookupByLibrary.simpleMessage(
      "Name must be 80 characters or fewer",
    ),
    "profileNameUpdated": MessageLookupByLibrary.simpleMessage(
      "Display name updated",
    ),
    "profilePageTitle": MessageLookupByLibrary.simpleMessage(
      "Profile & Ranking",
    ),
    "profilePerfectDays": MessageLookupByLibrary.simpleMessage("Perfect Days"),
    "profileRank": MessageLookupByLibrary.simpleMessage("Rank"),
    "profileTabAllTime": MessageLookupByLibrary.simpleMessage("All Time"),
    "profileTabWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "profileTotalXp": MessageLookupByLibrary.simpleMessage("Total XP"),
    "profileViewButton": MessageLookupByLibrary.simpleMessage("View"),
    "profileWeeklyXp": MessageLookupByLibrary.simpleMessage("Weekly XP"),
    "profileXpGainedTitle": m23,
    "profileXpProgress": m24,
    "profileXpTotalHint": m25,
    "profileYouLabel": MessageLookupByLibrary.simpleMessage("You"),
    "quickHabitReading": MessageLookupByLibrary.simpleMessage(
      "Read for 15 mins",
    ),
    "quickHabitWalking": MessageLookupByLibrary.simpleMessage(
      "Walk for 20 mins",
    ),
    "quickHabitWater": MessageLookupByLibrary.simpleMessage("Drink 2L water"),
    "rarityCommon": MessageLookupByLibrary.simpleMessage("Common"),
    "rarityEpic": MessageLookupByLibrary.simpleMessage("Epic"),
    "rarityLegendary": MessageLookupByLibrary.simpleMessage("Legendary"),
    "rarityRare": MessageLookupByLibrary.simpleMessage("Rare"),
    "ratepagetitle": MessageLookupByLibrary.simpleMessage("Habit Statistics"),
    "reasoningModel": MessageLookupByLibrary.simpleMessage(
      "Advanced Reasoning",
    ),
    "reliableAlarmsActive": MessageLookupByLibrary.simpleMessage(
      "Reliable alarms active",
    ),
    "reminderSetFor": m26,
    "remindersEnabledBody": MessageLookupByLibrary.simpleMessage(
      "You will receive daily habit checks.",
    ),
    "remindersEnabledTitle": MessageLookupByLibrary.simpleMessage(
      "Reminders Enabled!",
    ),
    "resetPassword": MessageLookupByLibrary.simpleMessage("Reset Password"),
    "resetPasswordDescription": MessageLookupByLibrary.simpleMessage(
      "Enter your email and we\'ll send you a link to reset your password",
    ),
    "resetPasswordSuccess": MessageLookupByLibrary.simpleMessage(
      "Password reset link sent to your email",
    ),
    "resetPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Reset Password",
    ),
    "resetToDefault": MessageLookupByLibrary.simpleMessage("Reset to Default"),
    "restoreData": MessageLookupByLibrary.simpleMessage("Restore Data"),
    "restoreFeatureWillBeAvailableInFutureUpdates":
        MessageLookupByLibrary.simpleMessage(
          "Restore feature will be available in future updates",
        ),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "sampleHabit1": MessageLookupByLibrary.simpleMessage("Read for 15 minutes"),
    "sampleHabit2": MessageLookupByLibrary.simpleMessage("Drink 2L of water"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveSelected": MessageLookupByLibrary.simpleMessage("Save Selected"),
    "scanHabitsDesc": MessageLookupByLibrary.simpleMessage(
      "Extract tasks from an image automatically.",
    ),
    "scanHabitsTitle": MessageLookupByLibrary.simpleMessage("Scan Habits"),
    "scanImage": MessageLookupByLibrary.simpleMessage("Scan Image"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "selectAtLeastOneHabit": MessageLookupByLibrary.simpleMessage(
      "Select at least one habit",
    ),
    "sendResetLink": MessageLookupByLibrary.simpleMessage("Send Reset Link"),
    "setDailyReminder": MessageLookupByLibrary.simpleMessage(
      "Set a daily reminder for your habits",
    ),
    "settingPageTitle": MessageLookupByLibrary.simpleMessage("Settings"),
    "showcaseAddDialogHint": MessageLookupByLibrary.simpleMessage(
      "Type a habit name or pick a suggestion, then tap Add.",
    ),
    "showcaseAddHabitDesc": MessageLookupByLibrary.simpleMessage(
      "Tap the (+) button to create your first habit step by step.",
    ),
    "showcaseAddHabitTitle": MessageLookupByLibrary.simpleMessage(
      "Add a New Habit",
    ),
    "showcaseCompleteHabitDesc": MessageLookupByLibrary.simpleMessage(
      "Tap once on the habit to mark it completed for today.",
    ),
    "showcaseCompleteHabitTitle": MessageLookupByLibrary.simpleMessage(
      "Complete Habit by Tap",
    ),
    "showcaseCompletedToast": MessageLookupByLibrary.simpleMessage(
      "🎉 Well done! You have mastered all habit actions successfully.",
    ),
    "showcaseDeleteHabitDesc": MessageLookupByLibrary.simpleMessage(
      "Swipe the habit the other way and tap 🗑️ to delete it.",
    ),
    "showcaseDeleteHabitTitle": MessageLookupByLibrary.simpleMessage(
      "Swipe to Delete",
    ),
    "showcaseEditDialogHint": MessageLookupByLibrary.simpleMessage(
      "Edit the habit name, then tap Edit to save changes.",
    ),
    "showcaseEditHabitDesc": MessageLookupByLibrary.simpleMessage(
      "Swipe the habit and tap ✏️ to edit its details.",
    ),
    "showcaseEditHabitTitle": MessageLookupByLibrary.simpleMessage(
      "Swipe to Edit",
    ),
    "showcaseFinish": MessageLookupByLibrary.simpleMessage("Get Started"),
    "showcaseNext": MessageLookupByLibrary.simpleMessage("Next"),
    "showcasePrev": MessageLookupByLibrary.simpleMessage("Previous"),
    "showcaseReorderHabitDesc": MessageLookupByLibrary.simpleMessage(
      "Long press and drag any habit up or down to reorganize your priorities.",
    ),
    "showcaseReorderHabitTitle": MessageLookupByLibrary.simpleMessage(
      "Long Press to Reorder",
    ),
    "showcaseSkip": MessageLookupByLibrary.simpleMessage("Skip"),
    "showcaseStepIndicator": m27,
    "showcaseTutorial": MessageLookupByLibrary.simpleMessage("App Tour"),
    "signInWithGoogle": MessageLookupByLibrary.simpleMessage(
      "Sign in with Google",
    ),
    "signUpWithGoogle": MessageLookupByLibrary.simpleMessage(
      "Sign up with Google",
    ),
    "signup": MessageLookupByLibrary.simpleMessage("Sign Up"),
    "skipNow": MessageLookupByLibrary.simpleMessage("Skip Now"),
    "smartestModel": MessageLookupByLibrary.simpleMessage("High Intelligence"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Something went wrong",
    ),
    "streak": MessageLookupByLibrary.simpleMessage("Streak"),
    "streakDay": m28,
    "streakDayShort": m29,
    "streakDaysProgress": m30,
    "streakMysteryDesc": MessageLookupByLibrary.simpleMessage(
      "Keep your flame alive to reveal this secret cosmic emblem.",
    ),
    "streakMysteryTitle": MessageLookupByLibrary.simpleMessage("Mystery Crest"),
    "streakNextMilestone": MessageLookupByLibrary.simpleMessage(
      "Next Milestone",
    ),
    "streakPageTitle": MessageLookupByLibrary.simpleMessage("Habit Streak"),
    "streakSectionTitle": MessageLookupByLibrary.simpleMessage("Habit Streak"),
    "streakUnlockedCount": m31,
    "streakViewAll": MessageLookupByLibrary.simpleMessage("View all"),
    "success": MessageLookupByLibrary.simpleMessage("Habit Success"),
    "summary": MessageLookupByLibrary.simpleMessage("Habit Summary"),
    "syncError": MessageLookupByLibrary.simpleMessage("Sync failed"),
    "syncFailed": MessageLookupByLibrary.simpleMessage("Sync failed"),
    "syncNow": MessageLookupByLibrary.simpleMessage("Sync Now"),
    "syncSuccess": MessageLookupByLibrary.simpleMessage("Sync successful"),
    "syncing": MessageLookupByLibrary.simpleMessage("Syncing..."),
    "systemLanguage": MessageLookupByLibrary.simpleMessage("System Language"),
    "tapToApply": MessageLookupByLibrary.simpleMessage("Tap to apply"),
    "tapToEdit": MessageLookupByLibrary.simpleMessage("Tap to configure"),
    "testNotification": MessageLookupByLibrary.simpleMessage(
      "Test Notification",
    ),
    "testNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "Send a test notification to verify delivery",
    ),
    "theFieldCantBeEmpty": MessageLookupByLibrary.simpleMessage(
      "The field can\'t be empty :)",
    ),
    "themeNotFound": MessageLookupByLibrary.simpleMessage("Theme not found"),
    "themepage": MessageLookupByLibrary.simpleMessage("Custom Theme"),
    "themepagetitle": MessageLookupByLibrary.simpleMessage("Theme Setting"),
    "today": MessageLookupByLibrary.simpleMessage("Today Progress"),
    "tooltipItem": MessageLookupByLibrary.simpleMessage("Go do it now"),
    "tooltipItemCompleted": MessageLookupByLibrary.simpleMessage("Completed"),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "trendChartIsEmpty": MessageLookupByLibrary.simpleMessage(
      "Not enough data to display trends",
    ),
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try Again"),
    "typeMessage": MessageLookupByLibrary.simpleMessage("Type a message..."),
    "unexpectedError": MessageLookupByLibrary.simpleMessage(
      "An unexpected error occurred.",
    ),
    "user": MessageLookupByLibrary.simpleMessage("User"),
    "weekly": MessageLookupByLibrary.simpleMessage("weekly Progress"),
    "yourPlanTitle": m32,
  };
}
