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

  static String m4(percent) => "Downloaded ${percent}% • Tap to view progress";

  static String m5(time) =>
      "GitHub rate limit reached. Try again after ${time}.";

  static String m6(version) => "Current v${version} • Tap to check GitHub";

  static String m7(version) =>
      "You\'re already on the latest version (v${version})";

  static String m8(version) => "You\'re up to date (v${version})";

  static String m9(current, latest) => "Current v${current} → New v${latest}";

  static String m10(name) => "Challenge ${name}";

  static String m11(unlocked, total) => "${unlocked}/${total} Frames";

  static String m12(badge) => "Next Trophy: ${badge}";

  static String m13(steps) => "+${steps} vs last week";

  static String m14(mult) => "${mult}x Streak Boost Active";

  static String m15(current, target) => "Progress: ${current} / ${target}";

  static String m16(frame) => "Unlocks Frame: ${frame}";

  static String m17(count) => "+${count} more";

  static String m18(count) => "${count} Cheers";

  static String m19(me, opponent) => "${me} vs ${opponent}";

  static String m20(count) =>
      "${Intl.plural(count, one: 'You have 1 task left to complete today.', other: 'You have ${count} tasks left to complete today.')}";

  static String m21(days) => "${days} days ago";

  static String m22(count) =>
      "Are you sure you want to delete ${count} habit(s)? This action cannot be undone.";

  static String m23(name) => "${name} accepted your weekly duel!";

  static String m24(name) => "${name} declined your weekly duel";

  static String m25(name) => "${name} challenged you to a weekly duel";

  static String m26(xp) => "Leading by ${xp} XP";

  static String m27(xp) => "Ahead by ${xp} XP — reclaim your lead!";

  static String m28(name) => "${name} Took the Lead!";

  static String m29(xp) => "Behind by ${xp} XP";

  static String m30(message) => "Failed to clear data: ${message}";

  static String m31(name) => "${name} sent you a friend request";

  static String m32(count) => "${count} habits generated for you";

  static String m33(hours) => "${hours} hours ago";

  static String m34(time) => "Device Time: ${time}";

  static String m35(count) => "${count} Selected";

  static String m36(level, percent) => "Lv ${level} • ${percent}%";

  static String m37(percent) => "${percent}% of #1";

  static String m38(time) => "Ends in ${time}";

  static String m39(xp, name, rank) =>
      "Need ${xp} XP to pass ${name} for #${rank}";

  static String m40(xp, league) => "${xp} XP to ${league}";

  static String m41(minutes) => "${minutes} minutes ago";

  static String m42(count) => "+${count} more habits...";

  static String m43(count) => "${count} habits added to your tracker.";

  static String m44(badge) => "New Badge Unlocked: ${badge}";

  static String m45(unlocked, total) => "${unlocked} / ${total} Unlocked";

  static String m46(badge) => "Badge: ${badge}";

  static String m47(level) => "Lv ${level}";

  static String m48(count) => "Complete ${count} Weekly Quests";

  static String m49(frame) => "Unlocked ${frame} frame — tap to customize!";

  static String m50(code) => "Code: ${code}";

  static String m51(league) => "Your weekly grind pushed you into ${league}";

  static String m52(league) => "Promoted to ${league}!";

  static String m53(level) => "Level ${level}";

  static String m54(level) => "Level Up! You reached Level ${level}";

  static String m55(requirement) => "Unlock requirement: ${requirement}";

  static String m56(days) => "New Best Streak: ${days}d!";

  static String m57(count) => "Showcase Badges (${count}/3)";

  static String m58(rank) => "Rank Up: #${rank}!";

  static String m59(code) => "\n🤝 Add me with Friend Code: ${code}";

  static String m60(
    name,
    title,
    league,
    level,
    weeklyXp,
    totalXp,
    currentStreak,
    bestStreak,
  ) =>
      "🏆 ${name} — ${title}\n🎖️ ${league} • ${level}\n⚡ ${weeklyXp} Weekly XP | ${totalXp} Total XP\n🔥 Streak: ${currentStreak}d (Best: ${bestStreak}d)";

  static String m61(xp) => "+${xp} XP";

  static String m62(current, target) => "${current} / ${target} XP";

  static String m63(level, total) => "Level ${level} • ${total} XP";

  static String m64(xp) => "+${xp} XP";

  static String m65(time) => "Reminder set for ${time}";

  static String m66(current, total) => "Step ${current} of ${total}";

  static String m67(streak) => "Day ${streak}";

  static String m68(days) => "${days}d";

  static String m69(current, target) => "${current}/${target} days";

  static String m70(unlocked, total) => "${unlocked} of ${total} unlocked";

  static String m71(count) =>
      "${Intl.plural(count, one: 'You still have 1 habit left today. Complete it now to keep your streak alive.', other: 'You still have ${count} habits left today. Complete them now to keep your streak alive.')}";

  static String m72(name) =>
      "Are you sure you want to unfriend ${name}? You won\'t be able to see their progress if their account is private.";

  static String m73(done, total) => "${done} / ${total} Done";

  static String m74(mult) => "Streak Multiplier (${mult}x)";

  static String m75(category) => "Your ${category} Plan";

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
    "appUpdateCancelButton": MessageLookupByLibrary.simpleMessage("Cancel"),
    "appUpdateCheckDebounceMessage": MessageLookupByLibrary.simpleMessage(
      "Please wait a few seconds before checking again.",
    ),
    "appUpdateCheckFailedSubtitle": MessageLookupByLibrary.simpleMessage(
      "Check failed • Tap to retry",
    ),
    "appUpdateCheckTitle": MessageLookupByLibrary.simpleMessage("App Update"),
    "appUpdateCheckingSubtitle": MessageLookupByLibrary.simpleMessage(
      "Checking for updates...",
    ),
    "appUpdateChecksumMismatchError": MessageLookupByLibrary.simpleMessage(
      "SHA-256 verification failed. The downloaded file was deleted for your safety.",
    ),
    "appUpdateChecksumMissingMessage": MessageLookupByLibrary.simpleMessage(
      "The APK was downloaded from GitHub, but this release does not include a SHA-256 checksum for extra verification. Do you want to continue to the installer?",
    ),
    "appUpdateChecksumMissingTitle": MessageLookupByLibrary.simpleMessage(
      "No SHA-256 checksum available",
    ),
    "appUpdateCloseWarning": MessageLookupByLibrary.simpleMessage(
      "Cancel the active download and close this sheet?",
    ),
    "appUpdateDialogMessage": m3,
    "appUpdateDialogTitle": MessageLookupByLibrary.simpleMessage(
      "New Update Available",
    ),
    "appUpdateDiskSpaceError": MessageLookupByLibrary.simpleMessage(
      "Not enough storage space to download the update.",
    ),
    "appUpdateDownloadButton": MessageLookupByLibrary.simpleMessage(
      "Download Update",
    ),
    "appUpdateDownloadingSubtitle": m4,
    "appUpdateDownloadingTitle": MessageLookupByLibrary.simpleMessage(
      "Downloading update...",
    ),
    "appUpdateFileMissingError": MessageLookupByLibrary.simpleMessage(
      "The cached update file was removed by the system. Please download it again.",
    ),
    "appUpdateInstallNowButton": MessageLookupByLibrary.simpleMessage(
      "Install Update Now",
    ),
    "appUpdateInstallingMessage": MessageLookupByLibrary.simpleMessage(
      "Opened Android installer to complete the update...",
    ),
    "appUpdateInvalidApkError": MessageLookupByLibrary.simpleMessage(
      "The downloaded APK is corrupted or invalid. Please download it again.",
    ),
    "appUpdateLaterButton": MessageLookupByLibrary.simpleMessage("Later"),
    "appUpdateNetworkError": MessageLookupByLibrary.simpleMessage(
      "Unable to connect. Check your internet connection and try again.",
    ),
    "appUpdateNoApkAssetNotice": MessageLookupByLibrary.simpleMessage(
      "No direct APK file is attached to this release. You can open the release page on GitHub.",
    ),
    "appUpdateNoReleaseNotes": MessageLookupByLibrary.simpleMessage(
      "No release notes provided.",
    ),
    "appUpdateNoReleasesError": MessageLookupByLibrary.simpleMessage(
      "No published releases found on GitHub yet.",
    ),
    "appUpdateNonAndroidNotice": MessageLookupByLibrary.simpleMessage(
      "Direct APK installation is only available on Android. You can open the release page on GitHub.",
    ),
    "appUpdateOpenGithubButton": MessageLookupByLibrary.simpleMessage(
      "Open Release on GitHub",
    ),
    "appUpdateOpenSettingsButton": MessageLookupByLibrary.simpleMessage(
      "Open Permission Settings",
    ),
    "appUpdatePackageMismatchError": MessageLookupByLibrary.simpleMessage(
      "The downloaded package belongs to a different app and installation was blocked.",
    ),
    "appUpdatePermissionMessage": MessageLookupByLibrary.simpleMessage(
      "Allow this app to install updates in system settings, then return to continue automatically.",
    ),
    "appUpdatePermissionStillDenied": MessageLookupByLibrary.simpleMessage(
      "Install permission is still disabled. You can try again.",
    ),
    "appUpdatePermissionTitle": MessageLookupByLibrary.simpleMessage(
      "Install Permission Required",
    ),
    "appUpdateProceedInstallButton": MessageLookupByLibrary.simpleMessage(
      "Continue & Install",
    ),
    "appUpdateRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "GitHub API rate limit reached temporarily. Please try again shortly.",
    ),
    "appUpdateRateLimitedRetryAt": m5,
    "appUpdateReadyToInstallSubtitle": MessageLookupByLibrary.simpleMessage(
      "Verified • Tap to install",
    ),
    "appUpdateReadyToInstallTitle": MessageLookupByLibrary.simpleMessage(
      "Update Ready to Install",
    ),
    "appUpdateReleaseNotesTitle": MessageLookupByLibrary.simpleMessage(
      "What\'s new in this release",
    ),
    "appUpdateRetryButton": MessageLookupByLibrary.simpleMessage("Retry"),
    "appUpdateServerError": MessageLookupByLibrary.simpleMessage(
      "GitHub server returned an error.",
    ),
    "appUpdateSignatureMismatchError": MessageLookupByLibrary.simpleMessage(
      "The update signing key does not match the installed app (for example, migrating from a debug build to an official release). Open the release page and reinstall after uninstalling the old build.",
    ),
    "appUpdateStartNowButton": MessageLookupByLibrary.simpleMessage(
      "Update Now",
    ),
    "appUpdateTapToCheckSubtitle": m6,
    "appUpdateTimeoutError": MessageLookupByLibrary.simpleMessage(
      "Connection timed out. Please try again.",
    ),
    "appUpdateUpToDateSnack": m7,
    "appUpdateUpToDateSubtitle": m8,
    "appUpdateVerifyingMessage": MessageLookupByLibrary.simpleMessage(
      "Verifying file integrity (SHA-256)...",
    ),
    "appUpdateVersionComparison": m9,
    "appVersionAndInformation": MessageLookupByLibrary.simpleMessage(
      "for more information",
    ),
    "appearance": MessageLookupByLibrary.simpleMessage("Appearance"),
    "areYouSureYouWantToDeleteThisHabit": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this habit?",
    ),
    "arenaAllBadgesUnlocked": MessageLookupByLibrary.simpleMessage(
      "All trophies unlocked — true legend!",
    ),
    "arenaChallengePlayer": m10,
    "arenaDuelPromptDesc": MessageLookupByLibrary.simpleMessage(
      "Start a weekly XP duel to spark competition and climb faster.",
    ),
    "arenaDuelPromptTitle": MessageLookupByLibrary.simpleMessage(
      "Challenge a Rival 1v1",
    ),
    "arenaFramesCount": m11,
    "arenaMyTrophiesTitle": MessageLookupByLibrary.simpleMessage(
      "Arena Trophies",
    ),
    "arenaNextBadgeLabel": m12,
    "arenaNextGoalTitle": MessageLookupByLibrary.simpleMessage(
      "Next Competitive Goal",
    ),
    "arenaRankDeltaUp": m13,
    "arenaStreakBoostActive": m14,
    "arenaWeeklyRankLabel": MessageLookupByLibrary.simpleMessage("Weekly Rank"),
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
    "badgeActive100Desc": MessageLookupByLibrary.simpleMessage(
      "Stay active across 100 different days.",
    ),
    "badgeActive100Title": MessageLookupByLibrary.simpleMessage(
      "Centurion of Habits",
    ),
    "badgeActive14Desc": MessageLookupByLibrary.simpleMessage(
      "Stay active across 14 different days.",
    ),
    "badgeActive14Title": MessageLookupByLibrary.simpleMessage("Habit Builder"),
    "badgeActive30Desc": MessageLookupByLibrary.simpleMessage(
      "Stay active across 30 different days.",
    ),
    "badgeActive30Title": MessageLookupByLibrary.simpleMessage(
      "Monthly Pillar",
    ),
    "badgeDiamondTierDesc": MessageLookupByLibrary.simpleMessage(
      "Earn 1,000 XP in a single week to reach Diamond League.",
    ),
    "badgeDiamondTierTitle": MessageLookupByLibrary.simpleMessage(
      "Diamond Sovereign",
    ),
    "badgeFirstStepDesc": MessageLookupByLibrary.simpleMessage(
      "Complete your habits on at least 1 active day.",
    ),
    "badgeFirstStepTitle": MessageLookupByLibrary.simpleMessage("First Step"),
    "badgeLockedStatus": MessageLookupByLibrary.simpleMessage("Locked"),
    "badgePerfect14Desc": MessageLookupByLibrary.simpleMessage(
      "Achieve 14 perfect 100% completion days.",
    ),
    "badgePerfect14Title": MessageLookupByLibrary.simpleMessage(
      "Fortnight Master",
    ),
    "badgePerfect30Desc": MessageLookupByLibrary.simpleMessage(
      "Achieve 30 perfect 100% completion days.",
    ),
    "badgePerfect30Title": MessageLookupByLibrary.simpleMessage(
      "Month of Perfection",
    ),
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
    "badgePlatinumTierDesc": MessageLookupByLibrary.simpleMessage(
      "Earn 600 XP in a single week to reach Platinum League.",
    ),
    "badgePlatinumTierTitle": MessageLookupByLibrary.simpleMessage(
      "Platinum Vanguard",
    ),
    "badgeProgressLabel": m15,
    "badgeRewardFrameLabel": m16,
    "badgeRewardTitle": MessageLookupByLibrary.simpleMessage(
      "Completion Reward",
    ),
    "badgeSocialBeaconDesc": MessageLookupByLibrary.simpleMessage(
      "Receive 5 cheers from friends and rivals.",
    ),
    "badgeSocialBeaconTitle": MessageLookupByLibrary.simpleMessage(
      "Community Spark",
    ),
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
    "badgeXpImmortalDesc": MessageLookupByLibrary.simpleMessage(
      "Accumulate 10,000 Total XP across your journey.",
    ),
    "badgeXpImmortalTitle": MessageLookupByLibrary.simpleMessage(
      "Immortal Discipline",
    ),
    "badgeXpMasterDesc": MessageLookupByLibrary.simpleMessage(
      "Accumulate 2,000 Total XP.",
    ),
    "badgeXpMasterTitle": MessageLookupByLibrary.simpleMessage("XP Master"),
    "badgeXpTitanDesc": MessageLookupByLibrary.simpleMessage(
      "Accumulate 5,000 Total XP across your journey.",
    ),
    "badgeXpTitanTitle": MessageLookupByLibrary.simpleMessage("XP Titan"),
    "badgesEmptyLocked": MessageLookupByLibrary.simpleMessage(
      "Amazing! You unlocked all badges.",
    ),
    "badgesEmptyUnlocked": MessageLookupByLibrary.simpleMessage(
      "No unlocked badges yet. Keep going!",
    ),
    "badgesFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "badgesMoreCount": m17,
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
    "cheerButtonLabel": MessageLookupByLibrary.simpleMessage("Cheer"),
    "cheerSentSuccess": MessageLookupByLibrary.simpleMessage("Cheer sent!"),
    "cheeredTodayLabel": MessageLookupByLibrary.simpleMessage("Cheered"),
    "cheersCountLabel": m18,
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
    "competitorCompareYou": MessageLookupByLibrary.simpleMessage("You"),
    "competitorVersus": m19,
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
      "Enter model ID (e.g. gemini-3.8-flash)",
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
    "dailyReminderPendingTasks": m20,
    "dailyReminderTitle": MessageLookupByLibrary.simpleMessage("Habit Tracker"),
    "dataClearedSuccess": MessageLookupByLibrary.simpleMessage(
      "Data cleared successfully! Restarting app...",
    ),
    "daysAgo": m21,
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
    "deleteSelectedConfirm": m22,
    "detectedHabits": MessageLookupByLibrary.simpleMessage("Detected Habits"),
    "dontHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Don\'t have an account?",
    ),
    "drawer": MessageLookupByLibrary.simpleMessage(""),
    "drawerProfile": MessageLookupByLibrary.simpleMessage("Profile"),
    "drawerReat": MessageLookupByLibrary.simpleMessage("Statistics"),
    "drawerSetting": MessageLookupByLibrary.simpleMessage("Setting"),
    "drawerTheme": MessageLookupByLibrary.simpleMessage("Theme Color"),
    "drawerTopTenRank": MessageLookupByLibrary.simpleMessage("Arena & Ranking"),
    "duelAccept": MessageLookupByLibrary.simpleMessage("Accept"),
    "duelAcceptedNotifBody": m23,
    "duelAcceptedNotifTitle": MessageLookupByLibrary.simpleMessage(
      "Duel Accepted!",
    ),
    "duelChallengeButton": MessageLookupByLibrary.simpleMessage("1v1 Duel"),
    "duelDecline": MessageLookupByLibrary.simpleMessage("Decline"),
    "duelDeclinedNotifBody": m24,
    "duelDeclinedNotifTitle": MessageLookupByLibrary.simpleMessage(
      "Duel Declined",
    ),
    "duelIncomingInvite": MessageLookupByLibrary.simpleMessage(
      "Challenged you to a weekly duel!",
    ),
    "duelInviteNotifBody": m25,
    "duelInviteNotifTitle": MessageLookupByLibrary.simpleMessage(
      "New 1v1 Duel!",
    ),
    "duelLeadingStatus": m26,
    "duelOvertakenNotifBody": m27,
    "duelOvertakenNotifTitle": m28,
    "duelSentSuccess": MessageLookupByLibrary.simpleMessage(
      "Weekly 1v1 duel challenge sent!",
    ),
    "duelStatusActive": MessageLookupByLibrary.simpleMessage("Active"),
    "duelStatusDeclined": MessageLookupByLibrary.simpleMessage("Declined"),
    "duelStatusPending": MessageLookupByLibrary.simpleMessage("Pending"),
    "duelTiedStatus": MessageLookupByLibrary.simpleMessage("Tied!"),
    "duelTrailingStatus": m29,
    "duelsSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Weekly 1v1 Duels",
    ),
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
    "failedToClearData": m30,
    "fastestModel": MessageLookupByLibrary.simpleMessage("Fastest • Default"),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("Forgot Password?"),
    "frameApexHorizon": MessageLookupByLibrary.simpleMessage("Apex Horizon"),
    "frameClassic": MessageLookupByLibrary.simpleMessage("Classic"),
    "frameCosmicAmethyst": MessageLookupByLibrary.simpleMessage(
      "Cosmic Amethyst",
    ),
    "frameEmeraldAura": MessageLookupByLibrary.simpleMessage("Emerald Aura"),
    "frameFocusPrism": MessageLookupByLibrary.simpleMessage("Focus Prism"),
    "frameIgniteSpark": MessageLookupByLibrary.simpleMessage("Ignition Spark"),
    "frameLegendCrest": MessageLookupByLibrary.simpleMessage("Legend\'s Crest"),
    "frameMasterySeals": MessageLookupByLibrary.simpleMessage("Mastery Seals"),
    "frameMomentumSurge": MessageLookupByLibrary.simpleMessage(
      "Momentum Surge",
    ),
    "frameMythicPrism": MessageLookupByLibrary.simpleMessage("Mythic Prism"),
    "frameRoutineClockwork": MessageLookupByLibrary.simpleMessage(
      "Routine Clockwork",
    ),
    "frameRoyalCobalt": MessageLookupByLibrary.simpleMessage("Royal Cobalt"),
    "frameShieldOfResolve": MessageLookupByLibrary.simpleMessage(
      "Shield of Resolve",
    ),
    "frameSolarFlare": MessageLookupByLibrary.simpleMessage("Solar Flare"),
    "frameVelvetBunny": MessageLookupByLibrary.simpleMessage("Velvet Bunny"),
    "frameWillpowerBlades": MessageLookupByLibrary.simpleMessage(
      "Willpower Blades",
    ),
    "friendRequestAccept": MessageLookupByLibrary.simpleMessage("Accept"),
    "friendRequestAcceptedSuccess": MessageLookupByLibrary.simpleMessage(
      "Friend request accepted!",
    ),
    "friendRequestCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "friendRequestDecline": MessageLookupByLibrary.simpleMessage("Decline"),
    "friendRequestDeclinedSuccess": MessageLookupByLibrary.simpleMessage(
      "Friend request declined",
    ),
    "friendRequestNotifBody": m31,
    "friendRequestNotifTitle": MessageLookupByLibrary.simpleMessage(
      "New Friend Request",
    ),
    "friendRequestNotifViewAction": MessageLookupByLibrary.simpleMessage(
      "View",
    ),
    "friendRequestPendingBadge": MessageLookupByLibrary.simpleMessage(
      "Pending",
    ),
    "friendRequestSend": MessageLookupByLibrary.simpleMessage(
      "Send Friend Request",
    ),
    "friendRequestSentSuccess": MessageLookupByLibrary.simpleMessage(
      "Friend request sent!",
    ),
    "friendRequestsButtonLabel": MessageLookupByLibrary.simpleMessage(
      "Requests",
    ),
    "friendRequestsEmpty": MessageLookupByLibrary.simpleMessage(
      "No pending friend requests",
    ),
    "friendRequestsIncomingTab": MessageLookupByLibrary.simpleMessage(
      "Incoming",
    ),
    "friendRequestsOutgoingTab": MessageLookupByLibrary.simpleMessage("Sent"),
    "friendRequestsTitle": MessageLookupByLibrary.simpleMessage(
      "Friend Requests",
    ),
    "friendsAndRequestsTitle": MessageLookupByLibrary.simpleMessage(
      "Friends & Requests",
    ),
    "friendsEmpty": MessageLookupByLibrary.simpleMessage(
      "No friends added yet",
    ),
    "friendsEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "Add friends using their Friend Code or from the leaderboard to compete together!",
    ),
    "friendsTabTitle": MessageLookupByLibrary.simpleMessage("Friends"),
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
    "habitsGeneratedCount": m32,
    "hambitstate": MessageLookupByLibrary.simpleMessage("Habit State"),
    "hoursAgo": m33,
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
    "invalidTimeDeviceTime": m34,
    "invalidTimeStillIncorrect": MessageLookupByLibrary.simpleMessage(
      "Date and time are still not synchronized. Please adjust them in Settings.",
    ),
    "invalidTimeTitle": MessageLookupByLibrary.simpleMessage(
      "Incorrect Date & Time",
    ),
    "isEmpty": MessageLookupByLibrary.simpleMessage("No habits tracked yet"),
    "itemsSelected": m35,
    "joinUs": MessageLookupByLibrary.simpleMessage("Join Us"),
    "justAMoment": MessageLookupByLibrary.simpleMessage("Just a moment"),
    "justNow": MessageLookupByLibrary.simpleMessage("Just now"),
    "lan": MessageLookupByLibrary.simpleMessage("Language"),
    "lastSync": MessageLookupByLibrary.simpleMessage("Last sync"),
    "leaderboardLevelProgress": m36,
    "leaderboardPageTitle": MessageLookupByLibrary.simpleMessage(
      "Arena & Ranking",
    ),
    "leaderboardPromotionZone": MessageLookupByLibrary.simpleMessage(
      "Promotion Zone",
    ),
    "leaderboardScoreProgress": m37,
    "leaderboardTopTenBadge": MessageLookupByLibrary.simpleMessage("Top 10"),
    "leaderboardTopTenTitle": MessageLookupByLibrary.simpleMessage(
      "Top 10 Participants",
    ),
    "leaderboardTopThreeBadge": MessageLookupByLibrary.simpleMessage("Top 3"),
    "leaderboardYourPosition": MessageLookupByLibrary.simpleMessage(
      "Your Rank",
    ),
    "leagueArenaTitle": MessageLookupByLibrary.simpleMessage(
      "Weekly League Arena",
    ),
    "leagueBronze": MessageLookupByLibrary.simpleMessage("Bronze League"),
    "leagueDiamond": MessageLookupByLibrary.simpleMessage("Diamond League"),
    "leagueEndsIn": m38,
    "leagueGold": MessageLookupByLibrary.simpleMessage("Gold League"),
    "leagueLeadingFirst": MessageLookupByLibrary.simpleMessage(
      "Leading #1! Defend your crown",
    ),
    "leagueMaxReached": MessageLookupByLibrary.simpleMessage(
      "Highest league reached!",
    ),
    "leagueNextRivalGap": m39,
    "leaguePlatinum": MessageLookupByLibrary.simpleMessage("Platinum League"),
    "leagueSilver": MessageLookupByLibrary.simpleMessage("Silver League"),
    "leagueViewLeaderboardHint": MessageLookupByLibrary.simpleMessage(
      "Leaderboard",
    ),
    "leagueXpToNext": m40,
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
    "minutesAgo": m41,
    "modelResetSuccess": MessageLookupByLibrary.simpleMessage(
      "Reset to default AI model",
    ),
    "modelSavedSuccess": MessageLookupByLibrary.simpleMessage(
      "AI model updated successfully",
    ),
    "monthly": MessageLookupByLibrary.simpleMessage("Monthly Progress"),
    "moreHabitsCount": m42,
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
    "planActivatedDesc": m43,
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
    "profileBadgeUnlockedBanner": m44,
    "profileBadges": MessageLookupByLibrary.simpleMessage("Badges"),
    "profileBadgesTitle": MessageLookupByLibrary.simpleMessage(
      "Achievements & Badges",
    ),
    "profileBadgesUnlockedCount": m45,
    "profileBestStreak": MessageLookupByLibrary.simpleMessage("Best Streak"),
    "profileBioHint": MessageLookupByLibrary.simpleMessage(
      "Share your habit motto (max 80 chars)",
    ),
    "profileBioLabel": MessageLookupByLibrary.simpleMessage("Motto / Bio"),
    "profileCloudSynced": MessageLookupByLibrary.simpleMessage("Live Synced"),
    "profileCompetitionTab": MessageLookupByLibrary.simpleMessage(
      "Competition",
    ),
    "profileCurrentStreak": MessageLookupByLibrary.simpleMessage(
      "Current Streak",
    ),
    "profileCustomizationSaved": MessageLookupByLibrary.simpleMessage(
      "Profile identity updated",
    ),
    "profileCustomizeButton": MessageLookupByLibrary.simpleMessage("Customize"),
    "profileCustomizeTitle": MessageLookupByLibrary.simpleMessage(
      "Customize Identity",
    ),
    "profileEditNameHint": MessageLookupByLibrary.simpleMessage(
      "Enter your display name or nickname",
    ),
    "profileEditNameTitle": MessageLookupByLibrary.simpleMessage(
      "Edit Nickname",
    ),
    "profileEditNameTooltip": MessageLookupByLibrary.simpleMessage("Edit name"),
    "profileFrameAutoLabel": MessageLookupByLibrary.simpleMessage(
      "Auto (Highest)",
    ),
    "profileFrameRequiredBadge": m46,
    "profileFrameRequiredLevel": m47,
    "profileFrameRequiredQuests": m48,
    "profileFrameUnlockedBanner": m49,
    "profileFrameUnlockedTitle": MessageLookupByLibrary.simpleMessage(
      "New Frame Unlocked!",
    ),
    "profileFramesFilterAchievements": MessageLookupByLibrary.simpleMessage(
      "Achievements",
    ),
    "profileFramesFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "profileFramesFilterLevel": MessageLookupByLibrary.simpleMessage(
      "By Level",
    ),
    "profileFramesSection": MessageLookupByLibrary.simpleMessage(
      "Avatar Frames (Unlock by Level)",
    ),
    "profileFriendCodeCopied": MessageLookupByLibrary.simpleMessage(
      "Friend code copied!",
    ),
    "profileFriendCodeLabel": m50,
    "profileGuestBannerDesc": MessageLookupByLibrary.simpleMessage(
      "Sign in to sync your score, earn ranks, and compete with others.",
    ),
    "profileGuestBannerTitle": MessageLookupByLibrary.simpleMessage(
      "Compete on the Leaderboard",
    ),
    "profileGuestMode": MessageLookupByLibrary.simpleMessage("Guest Mode"),
    "profileGuestPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "Sign in to sync your profile and control visibility. You can still view public profiles on the leaderboard.",
    ),
    "profileLeaderboardEmpty": MessageLookupByLibrary.simpleMessage(
      "No competitors yet. Keep completing habits to lead the board!",
    ),
    "profileLeaderboardTitle": MessageLookupByLibrary.simpleMessage(
      "Leaderboard",
    ),
    "profileLeaguePromotedBanner": m51,
    "profileLeaguePromotedTitle": m52,
    "profileLevelLabel": m53,
    "profileLevelUpBanner": m54,
    "profileLocalOnly": MessageLookupByLibrary.simpleMessage("Local Mode"),
    "profileLockedItemHint": m55,
    "profileNameTooLong": MessageLookupByLibrary.simpleMessage(
      "Name must be 80 characters or fewer",
    ),
    "profileNameUpdated": MessageLookupByLibrary.simpleMessage(
      "Display name updated",
    ),
    "profileNewBestStreakBanner": MessageLookupByLibrary.simpleMessage(
      "Personal record broken — keep the flame alive",
    ),
    "profileNewBestStreakTitle": m56,
    "profileOverviewTab": MessageLookupByLibrary.simpleMessage("Overview"),
    "profilePageTitle": MessageLookupByLibrary.simpleMessage("Profile"),
    "profilePerfectDays": MessageLookupByLibrary.simpleMessage("Perfect Days"),
    "profilePinBadgeHint": MessageLookupByLibrary.simpleMessage(
      "Pin up to 3 unlocked badges",
    ),
    "profilePinnedBadgesTitle": m57,
    "profilePrivacyPrivate": MessageLookupByLibrary.simpleMessage(
      "Private Account",
    ),
    "profilePrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "Account Privacy",
    ),
    "profilePrivateAccount": MessageLookupByLibrary.simpleMessage(
      "Private Account",
    ),
    "profilePrivateAccountDesc": MessageLookupByLibrary.simpleMessage(
      "Only accepted friends can see your progress and streak.",
    ),
    "profilePrivateBadge": MessageLookupByLibrary.simpleMessage("Private"),
    "profilePrivateNotice": MessageLookupByLibrary.simpleMessage(
      "This account is private. Become rivals to see full progress!",
    ),
    "profilePublicAccount": MessageLookupByLibrary.simpleMessage(
      "Public Account",
    ),
    "profilePublicAccountDesc": MessageLookupByLibrary.simpleMessage(
      "Everyone can view your rank and progress on the leaderboard.",
    ),
    "profileRank": MessageLookupByLibrary.simpleMessage("Rank"),
    "profileRankImprovedBanner": MessageLookupByLibrary.simpleMessage(
      "Climbing the weekly leaderboard",
    ),
    "profileRankImprovedTitle": m58,
    "profileShareCardTitle": MessageLookupByLibrary.simpleMessage(
      "Achievement Card",
    ),
    "profileShareCardTooltip": MessageLookupByLibrary.simpleMessage(
      "Share profile card",
    ),
    "profileShareCopied": MessageLookupByLibrary.simpleMessage(
      "Profile summary copied to clipboard!",
    ),
    "profileShareCopySummary": MessageLookupByLibrary.simpleMessage(
      "Copy Summary",
    ),
    "profileShareSummaryFriendLine": m59,
    "profileShareSummaryText": m60,
    "profileTabAllTime": MessageLookupByLibrary.simpleMessage("All Time"),
    "profileTabMyLeague": MessageLookupByLibrary.simpleMessage("My League"),
    "profileTabRivals": MessageLookupByLibrary.simpleMessage("Rivals"),
    "profileTabWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "profileTitlesSection": MessageLookupByLibrary.simpleMessage(
      "Competitive Titles",
    ),
    "profileTotalXp": MessageLookupByLibrary.simpleMessage("Total XP"),
    "profileViewButton": MessageLookupByLibrary.simpleMessage("View"),
    "profileWeeklyXp": MessageLookupByLibrary.simpleMessage("Weekly XP"),
    "profileXpGainedTitle": m61,
    "profileXpProgress": m62,
    "profileXpTotalHint": m63,
    "profileYouLabel": MessageLookupByLibrary.simpleMessage("You"),
    "questRewardXpLabel": m64,
    "questWeeklyActiveDesc": MessageLookupByLibrary.simpleMessage(
      "Complete habits on 5 days this week",
    ),
    "questWeeklyActiveTitle": MessageLookupByLibrary.simpleMessage(
      "Weekly Runner",
    ),
    "questWeeklyFlameDesc": MessageLookupByLibrary.simpleMessage(
      "Keep a 7+ day streak for 1.1x+ XP",
    ),
    "questWeeklyFlameTitle": MessageLookupByLibrary.simpleMessage(
      "Flame Multiplier",
    ),
    "questWeeklyPerfect4Desc": MessageLookupByLibrary.simpleMessage(
      "Achieve 4 perfect 100% days this week",
    ),
    "questWeeklyPerfect4Title": MessageLookupByLibrary.simpleMessage(
      "Flawless Focus",
    ),
    "questWeeklyPerfectDesc": MessageLookupByLibrary.simpleMessage(
      "Achieve 2 perfect 100% days this week",
    ),
    "questWeeklyPerfectTitle": MessageLookupByLibrary.simpleMessage(
      "Weekly Perfection",
    ),
    "questWeeklyXp600Desc": MessageLookupByLibrary.simpleMessage(
      "Earn 600 XP this week for Platinum League",
    ),
    "questWeeklyXp600Title": MessageLookupByLibrary.simpleMessage(
      "Platinum Surge",
    ),
    "questWeeklyXpDesc": MessageLookupByLibrary.simpleMessage(
      "Earn 350 XP this week for Gold League",
    ),
    "questWeeklyXpTitle": MessageLookupByLibrary.simpleMessage(
      "Gold Contender",
    ),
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
    "reminderSetFor": m65,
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
    "rivalsAddButton": MessageLookupByLibrary.simpleMessage("Add Rival"),
    "rivalsAddDialogHint": MessageLookupByLibrary.simpleMessage(
      "Enter code (e.g. HT4K9M2P)",
    ),
    "rivalsAddDialogTitle": MessageLookupByLibrary.simpleMessage(
      "Add Rival by Friend Code",
    ),
    "rivalsAddedSuccess": MessageLookupByLibrary.simpleMessage("Rival added!"),
    "rivalsEmptyHint": MessageLookupByLibrary.simpleMessage(
      "Add friends with their Friend Code or from the leaderboard to track head-to-head progress.",
    ),
    "rivalsRemoveTooltip": MessageLookupByLibrary.simpleMessage("Remove rival"),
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
    "showcaseStepIndicator": m66,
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
    "streakDay": m67,
    "streakDayShort": m68,
    "streakDaysProgress": m69,
    "streakMysteryDesc": MessageLookupByLibrary.simpleMessage(
      "Keep your flame alive to reveal this secret cosmic emblem.",
    ),
    "streakMysteryTitle": MessageLookupByLibrary.simpleMessage("Mystery Crest"),
    "streakNextMilestone": MessageLookupByLibrary.simpleMessage(
      "Next Milestone",
    ),
    "streakPageTitle": MessageLookupByLibrary.simpleMessage("Habit Streak"),
    "streakSaverSubtitle": MessageLookupByLibrary.simpleMessage(
      "Two-stage evening reminder at 9:00 PM & 10:00 PM",
    ),
    "streakSaverTitle": MessageLookupByLibrary.simpleMessage(
      "Streak Saver Alerts",
    ),
    "streakSectionTitle": MessageLookupByLibrary.simpleMessage("Habit Streak"),
    "streakUnlockedCount": m70,
    "streakViewAll": MessageLookupByLibrary.simpleMessage("View all"),
    "streakWarning10PmBody": MessageLookupByLibrary.simpleMessage(
      "Only 2 hours left before the day ends! Finish your remaining habits now so your streak does not reset.",
    ),
    "streakWarning10PmTitle": MessageLookupByLibrary.simpleMessage(
      "Last Chance Before Midnight",
    ),
    "streakWarning9PmBody": m71,
    "streakWarning9PmDefaultBody": MessageLookupByLibrary.simpleMessage(
      "Check your remaining habits before the day ends to keep your streak alive.",
    ),
    "streakWarning9PmTitle": MessageLookupByLibrary.simpleMessage(
      "Protect Your Streak",
    ),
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
    "titleActiveCenturion": MessageLookupByLibrary.simpleMessage(
      "Active Centurion",
    ),
    "titleActiveCenturionReq": MessageLookupByLibrary.simpleMessage(
      "100 total active days",
    ),
    "titleCenturyLegend": MessageLookupByLibrary.simpleMessage(
      "Century Legend",
    ),
    "titleCenturyLegendReq": MessageLookupByLibrary.simpleMessage(
      "30-day streak or 2,000 XP",
    ),
    "titleDiamondElite": MessageLookupByLibrary.simpleMessage("Diamond Elite"),
    "titleDiamondEliteReq": MessageLookupByLibrary.simpleMessage(
      "Diamond League or Level 10",
    ),
    "titleHabitBuilder": MessageLookupByLibrary.simpleMessage("Habit Builder"),
    "titleHabitBuilderReq": MessageLookupByLibrary.simpleMessage(
      "7 active days or Level 2",
    ),
    "titlePerfectSovereign": MessageLookupByLibrary.simpleMessage(
      "Perfect Sovereign",
    ),
    "titlePerfectSovereignReq": MessageLookupByLibrary.simpleMessage(
      "30 perfect 100% days",
    ),
    "titlePerfectionist": MessageLookupByLibrary.simpleMessage("Perfectionist"),
    "titlePerfectionistReq": MessageLookupByLibrary.simpleMessage(
      "5 perfect days",
    ),
    "titleRookie": MessageLookupByLibrary.simpleMessage("Habit Rookie"),
    "titleRookieReq": MessageLookupByLibrary.simpleMessage(
      "Unlocked at Level 1",
    ),
    "titleSocialBeacon": MessageLookupByLibrary.simpleMessage("Social Beacon"),
    "titleSocialBeaconReq": MessageLookupByLibrary.simpleMessage(
      "5+ Cheers or Platinum League",
    ),
    "titleStreakWarrior": MessageLookupByLibrary.simpleMessage(
      "Streak Warrior",
    ),
    "titleStreakWarriorReq": MessageLookupByLibrary.simpleMessage(
      "7-day streak",
    ),
    "titleUnbreakable": MessageLookupByLibrary.simpleMessage("The Unbreakable"),
    "titleUnbreakableReq": MessageLookupByLibrary.simpleMessage(
      "100-day streak or 10,000 XP",
    ),
    "titleWeeklyTitan": MessageLookupByLibrary.simpleMessage("Weekly Titan"),
    "titleWeeklyTitanReq": MessageLookupByLibrary.simpleMessage(
      "350 Weekly XP (Gold League)",
    ),
    "titleXpTitan": MessageLookupByLibrary.simpleMessage("XP Titan"),
    "titleXpTitanReq": MessageLookupByLibrary.simpleMessage("5,000 Total XP"),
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
    "unfriendButton": MessageLookupByLibrary.simpleMessage("Unfriend"),
    "unfriendConfirmMessage": m72,
    "unfriendConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Remove Friend",
    ),
    "unfriendSuccess": MessageLookupByLibrary.simpleMessage(
      "Friend removed successfully",
    ),
    "user": MessageLookupByLibrary.simpleMessage("User"),
    "weekly": MessageLookupByLibrary.simpleMessage("weekly Progress"),
    "weeklyQuestsAllRewardHint": MessageLookupByLibrary.simpleMessage(
      "Complete all 6 quests to unlock the Routine Clockwork frame!",
    ),
    "weeklyQuestsProgress": m73,
    "weeklyQuestsTitle": MessageLookupByLibrary.simpleMessage("Weekly Quests"),
    "xpBreakdownAchievements": MessageLookupByLibrary.simpleMessage(
      "Achievements Bonus",
    ),
    "xpBreakdownBase": MessageLookupByLibrary.simpleMessage("Base Completions"),
    "xpBreakdownPerfect": MessageLookupByLibrary.simpleMessage(
      "Perfect Day Bonus",
    ),
    "xpBreakdownStreak": m74,
    "xpBreakdownTitle": MessageLookupByLibrary.simpleMessage("XP Breakdown"),
    "yourPlanTitle": m75,
  };
}
