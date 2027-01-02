// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// ``
  String get drawer {
    return Intl.message('', name: 'drawer', desc: '', args: []);
  }

  /// `Theme Color`
  String get drawerTheme {
    return Intl.message('Theme Color', name: 'drawerTheme', desc: '', args: []);
  }

  /// `Statistics`
  String get drawerReat {
    return Intl.message('Statistics', name: 'drawerReat', desc: '', args: []);
  }

  /// `Setting`
  String get drawerSetting {
    return Intl.message('Setting', name: 'drawerSetting', desc: '', args: []);
  }

  /// `Theme Setting`
  String get themepagetitle {
    return Intl.message(
      'Theme Setting',
      name: 'themepagetitle',
      desc: '',
      args: [],
    );
  }

  /// `Custom Theme`
  String get themepage {
    return Intl.message('Custom Theme', name: 'themepage', desc: '', args: []);
  }

  /// `Habit Summary`
  String get summary {
    return Intl.message('Habit Summary', name: 'summary', desc: '', args: []);
  }

  /// `Habit Statistics`
  String get ratepagetitle {
    return Intl.message(
      'Habit Statistics',
      name: 'ratepagetitle',
      desc: '',
      args: [],
    );
  }

  /// `Total`
  String get total {
    return Intl.message('Total', name: 'total', desc: '', args: []);
  }

  /// `Completed`
  String get completed {
    return Intl.message('Completed', name: 'completed', desc: '', args: []);
  }

  /// `Habit Success`
  String get success {
    return Intl.message('Habit Success', name: 'success', desc: '', args: []);
  }

  /// `Today Progress`
  String get today {
    return Intl.message('Today Progress', name: 'today', desc: '', args: []);
  }

  /// `Monthly Progress`
  String get monthly {
    return Intl.message(
      'Monthly Progress',
      name: 'monthly',
      desc: '',
      args: [],
    );
  }

  /// `weekly Progress`
  String get weekly {
    return Intl.message('weekly Progress', name: 'weekly', desc: '', args: []);
  }

  /// `Habit State`
  String get hambitstate {
    return Intl.message('Habit State', name: 'hambitstate', desc: '', args: []);
  }

  /// `Pending`
  String get pending {
    return Intl.message('Pending', name: 'pending', desc: '', args: []);
  }

  /// `No habits tracked yet`
  String get isEmpty {
    return Intl.message(
      'No habits tracked yet',
      name: 'isEmpty',
      desc: '',
      args: [],
    );
  }

  /// `No habit data available`
  String get barChartIsEmpty {
    return Intl.message(
      'No habit data available',
      name: 'barChartIsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `No habits to display`
  String get pieChartIsEmpty {
    return Intl.message(
      'No habits to display',
      name: 'pieChartIsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Not enough data to display trends`
  String get trendChartIsEmpty {
    return Intl.message(
      'Not enough data to display trends',
      name: 'trendChartIsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get completedLabel {
    return Intl.message(
      'Completed',
      name: 'completedLabel',
      desc: '',
      args: [],
    );
  }

  /// `Incomplete`
  String get incomplete {
    return Intl.message('Incomplete', name: 'incomplete', desc: '', args: []);
  }

  /// `Completed`
  String get tooltipItemCompleted {
    return Intl.message(
      'Completed',
      name: 'tooltipItemCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Go do it now`
  String get tooltipItem {
    return Intl.message(
      'Go do it now',
      name: 'tooltipItem',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settingPageTitle {
    return Intl.message(
      'Settings',
      name: 'settingPageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Appearance`
  String get appearance {
    return Intl.message('Appearance', name: 'appearance', desc: '', args: []);
  }

  /// `Change app theme and color`
  String get changeAppTheme {
    return Intl.message(
      'Change app theme and color',
      name: 'changeAppTheme',
      desc: '',
      args: [],
    );
  }

  /// `Notifications`
  String get notifications {
    return Intl.message(
      'Notifications',
      name: 'notifications',
      desc: '',
      args: [],
    );
  }

  /// `Daily Reminder`
  String get dailyReminder {
    return Intl.message(
      'Daily Reminder',
      name: 'dailyReminder',
      desc: '',
      args: [],
    );
  }

  /// `Set a daily reminder for your habits`
  String get setDailyReminder {
    return Intl.message(
      'Set a daily reminder for your habits',
      name: 'setDailyReminder',
      desc: '',
      args: [],
    );
  }

  /// `Backup Data`
  String get backupData {
    return Intl.message('Backup Data', name: 'backupData', desc: '', args: []);
  }

  /// `Export your habit data`
  String get exportYourHabitData {
    return Intl.message(
      'Export your habit data',
      name: 'exportYourHabitData',
      desc: '',
      args: [],
    );
  }

  /// `Restore Data`
  String get restoreData {
    return Intl.message(
      'Restore Data',
      name: 'restoreData',
      desc: '',
      args: [],
    );
  }

  /// `Import previously exported data`
  String get importPreviouslyExportedData {
    return Intl.message(
      'Import previously exported data',
      name: 'importPreviouslyExportedData',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get lan {
    return Intl.message('Language', name: 'lan', desc: '', args: []);
  }

  /// `Scan Image`
  String get scanImage {
    return Intl.message('Scan Image', name: 'scanImage', desc: '', args: []);
  }

  /// `Clear All Data`
  String get clearAllData {
    return Intl.message(
      'Clear All Data',
      name: 'clearAllData',
      desc: '',
      args: [],
    );
  }

  /// `Delete all habits and settings`
  String get deleteAllHabitsAndSettings {
    return Intl.message(
      'Delete all habits and settings',
      name: 'deleteAllHabitsAndSettings',
      desc: '',
      args: [],
    );
  }

  /// `Coming Soon`
  String get comingSoon {
    return Intl.message('Coming Soon', name: 'comingSoon', desc: '', args: []);
  }

  /// `Restore feature will be available in future updates`
  String get restoreFeatureWillBeAvailableInFutureUpdates {
    return Intl.message(
      'Restore feature will be available in future updates',
      name: 'restoreFeatureWillBeAvailableInFutureUpdates',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `for more information`
  String get appVersionAndInformation {
    return Intl.message(
      'for more information',
      name: 'appVersionAndInformation',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Add new habit`
  String get add {
    return Intl.message('Add new habit', name: 'add', desc: '', args: []);
  }

  /// `The field can't be empty :)`
  String get theFieldCantBeEmpty {
    return Intl.message(
      'The field can\'t be empty :)',
      name: 'theFieldCantBeEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Habit name cannot exceed 100 characters`
  String get habitNameTooLong {
    return Intl.message(
      'Habit name cannot exceed 100 characters',
      name: 'habitNameTooLong',
      desc: '',
      args: [],
    );
  }

  /// `Add new Habit...`
  String get addNewHabit {
    return Intl.message(
      'Add new Habit...',
      name: 'addNewHabit',
      desc: '',
      args: [],
    );
  }

  /// `Edit This Habit`
  String get editThisHabit {
    return Intl.message(
      'Edit This Habit',
      name: 'editThisHabit',
      desc: '',
      args: [],
    );
  }

  /// `Error`
  String get error {
    return Intl.message('Error', name: 'error', desc: '', args: []);
  }

  /// `Delete Habit`
  String get deleteHabit {
    return Intl.message(
      'Delete Habit',
      name: 'deleteHabit',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this habit?`
  String get areYouSureYouWantToDeleteThisHabit {
    return Intl.message(
      'Are you sure you want to delete this habit?',
      name: 'areYouSureYouWantToDeleteThisHabit',
      desc: '',
      args: [],
    );
  }

  /// `Click here`
  String get defaultHabits1 {
    return Intl.message(
      'Click here',
      name: 'defaultHabits1',
      desc: '',
      args: [],
    );
  }

  /// `<== Swipe left to edit`
  String get defaultHabits2 {
    return Intl.message(
      '<== Swipe left to edit',
      name: 'defaultHabits2',
      desc: '',
      args: [],
    );
  }

  /// `Swipe right to delete ==>`
  String get defaultHabits3 {
    return Intl.message(
      'Swipe right to delete ==>',
      name: 'defaultHabits3',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get login {
    return Intl.message('Login', name: 'login', desc: '', args: []);
  }

  /// `Sign Up`
  String get signup {
    return Intl.message('Sign Up', name: 'signup', desc: '', args: []);
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Confirm Password`
  String get confirmPassword {
    return Intl.message(
      'Confirm Password',
      name: 'confirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get name {
    return Intl.message('Name', name: 'name', desc: '', args: []);
  }

  /// `Forgot Password?`
  String get forgotPassword {
    return Intl.message(
      'Forgot Password?',
      name: 'forgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `Reset Password`
  String get resetPassword {
    return Intl.message(
      'Reset Password',
      name: 'resetPassword',
      desc: '',
      args: [],
    );
  }

  /// `Send Reset Link`
  String get sendResetLink {
    return Intl.message(
      'Send Reset Link',
      name: 'sendResetLink',
      desc: '',
      args: [],
    );
  }

  /// `Back to Login`
  String get backToLogin {
    return Intl.message(
      'Back to Login',
      name: 'backToLogin',
      desc: '',
      args: [],
    );
  }

  /// `OR`
  String get or {
    return Intl.message('OR', name: 'or', desc: '', args: []);
  }

  /// `Sign in with Google`
  String get signInWithGoogle {
    return Intl.message(
      'Sign in with Google',
      name: 'signInWithGoogle',
      desc: '',
      args: [],
    );
  }

  /// `Sign up with Google`
  String get signUpWithGoogle {
    return Intl.message(
      'Sign up with Google',
      name: 'signUpWithGoogle',
      desc: '',
      args: [],
    );
  }

  /// `Don't have an account?`
  String get dontHaveAccount {
    return Intl.message(
      'Don\'t have an account?',
      name: 'dontHaveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Skip Now`
  String get skipNow {
    return Intl.message('Skip Now', name: 'skipNow', desc: '', args: []);
  }

  /// `Already have an account?`
  String get alreadyHaveAccount {
    return Intl.message(
      'Already have an account?',
      name: 'alreadyHaveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Create Account`
  String get createAccount {
    return Intl.message(
      'Create Account',
      name: 'createAccount',
      desc: '',
      args: [],
    );
  }

  /// `Join Us`
  String get joinUs {
    return Intl.message('Join Us', name: 'joinUs', desc: '', args: []);
  }

  /// `Account`
  String get account {
    return Intl.message('Account', name: 'account', desc: '', args: []);
  }

  /// `Login to Account`
  String get loginToAccount {
    return Intl.message(
      'Login to Account',
      name: 'loginToAccount',
      desc: '',
      args: [],
    );
  }

  /// `Login to enable cloud sync and backup`
  String get loginToEnableSync {
    return Intl.message(
      'Login to enable cloud sync and backup',
      name: 'loginToEnableSync',
      desc: '',
      args: [],
    );
  }

  /// `Logout`
  String get logout {
    return Intl.message('Logout', name: 'logout', desc: '', args: []);
  }

  /// `Logout from your account`
  String get logoutFromAccount {
    return Intl.message(
      'Logout from your account',
      name: 'logoutFromAccount',
      desc: '',
      args: [],
    );
  }

  /// `Logout`
  String get logoutConfirmTitle {
    return Intl.message(
      'Logout',
      name: 'logoutConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to logout?`
  String get logoutConfirmMessage {
    return Intl.message(
      'Are you sure you want to logout?',
      name: 'logoutConfirmMessage',
      desc: '',
      args: [],
    );
  }

  /// `User`
  String get user {
    return Intl.message('User', name: 'user', desc: '', args: []);
  }

  /// `Please enter your email`
  String get emailRequired {
    return Intl.message(
      'Please enter your email',
      name: 'emailRequired',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email`
  String get emailInvalid {
    return Intl.message(
      'Please enter a valid email',
      name: 'emailInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your password`
  String get passwordRequired {
    return Intl.message(
      'Please enter your password',
      name: 'passwordRequired',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 6 characters`
  String get passwordTooShort {
    return Intl.message(
      'Password must be at least 6 characters',
      name: 'passwordTooShort',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get passwordMismatch {
    return Intl.message(
      'Passwords do not match',
      name: 'passwordMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your name`
  String get nameRequired {
    return Intl.message(
      'Please enter your name',
      name: 'nameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Please confirm your password`
  String get confirmPasswordRequired {
    return Intl.message(
      'Please confirm your password',
      name: 'confirmPasswordRequired',
      desc: '',
      args: [],
    );
  }

  /// `Reset Password`
  String get resetPasswordTitle {
    return Intl.message(
      'Reset Password',
      name: 'resetPasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter your email and we'll send you a link to reset your password`
  String get resetPasswordDescription {
    return Intl.message(
      'Enter your email and we\'ll send you a link to reset your password',
      name: 'resetPasswordDescription',
      desc: '',
      args: [],
    );
  }

  /// `Password reset link sent to your email`
  String get resetPasswordSuccess {
    return Intl.message(
      'Password reset link sent to your email',
      name: 'resetPasswordSuccess',
      desc: '',
      args: [],
    );
  }

  /// `No user found with this email`
  String get authErrorUserNotFound {
    return Intl.message(
      'No user found with this email',
      name: 'authErrorUserNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Wrong password`
  String get authErrorWrongPassword {
    return Intl.message(
      'Wrong password',
      name: 'authErrorWrongPassword',
      desc: '',
      args: [],
    );
  }

  /// `Email already in use`
  String get authErrorEmailInUse {
    return Intl.message(
      'Email already in use',
      name: 'authErrorEmailInUse',
      desc: '',
      args: [],
    );
  }

  /// `Invalid email`
  String get authErrorInvalidEmail {
    return Intl.message(
      'Invalid email',
      name: 'authErrorInvalidEmail',
      desc: '',
      args: [],
    );
  }

  /// `Password is too weak`
  String get authErrorWeakPassword {
    return Intl.message(
      'Password is too weak',
      name: 'authErrorWeakPassword',
      desc: '',
      args: [],
    );
  }

  /// `Too many requests, please try again later`
  String get authErrorTooManyRequests {
    return Intl.message(
      'Too many requests, please try again later',
      name: 'authErrorTooManyRequests',
      desc: '',
      args: [],
    );
  }

  /// `Network connection failed`
  String get authErrorNetworkFailed {
    return Intl.message(
      'Network connection failed',
      name: 'authErrorNetworkFailed',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred`
  String get authErrorDefault {
    return Intl.message(
      'An error occurred',
      name: 'authErrorDefault',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred during Google sign-in`
  String get authErrorGoogle {
    return Intl.message(
      'An error occurred during Google sign-in',
      name: 'authErrorGoogle',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred during sign-out`
  String get authErrorSignOut {
    return Intl.message(
      'An error occurred during sign-out',
      name: 'authErrorSignOut',
      desc: '',
      args: [],
    );
  }

  /// `Cloud Sync`
  String get cloudSync {
    return Intl.message('Cloud Sync', name: 'cloudSync', desc: '', args: []);
  }

  /// `Sync Now`
  String get syncNow {
    return Intl.message('Sync Now', name: 'syncNow', desc: '', args: []);
  }

  /// `Syncing...`
  String get syncing {
    return Intl.message('Syncing...', name: 'syncing', desc: '', args: []);
  }

  /// `Sync successful`
  String get syncSuccess {
    return Intl.message(
      'Sync successful',
      name: 'syncSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Sync failed`
  String get syncError {
    return Intl.message('Sync failed', name: 'syncError', desc: '', args: []);
  }

  /// `Please login first`
  String get loginRequired {
    return Intl.message(
      'Please login first',
      name: 'loginRequired',
      desc: '',
      args: [],
    );
  }

  /// `Sync failed`
  String get syncFailed {
    return Intl.message('Sync failed', name: 'syncFailed', desc: '', args: []);
  }

  /// `Last sync`
  String get lastSync {
    return Intl.message('Last sync', name: 'lastSync', desc: '', args: []);
  }

  /// `Not synced yet`
  String get notSyncedYet {
    return Intl.message(
      'Not synced yet',
      name: 'notSyncedYet',
      desc: '',
      args: [],
    );
  }

  /// `Just now`
  String get justNow {
    return Intl.message('Just now', name: 'justNow', desc: '', args: []);
  }

  /// `{minutes} minutes ago`
  String minutesAgo(int minutes) {
    return Intl.message(
      '$minutes minutes ago',
      name: 'minutesAgo',
      desc: '',
      args: [minutes],
    );
  }

  /// `{hours} hours ago`
  String hoursAgo(int hours) {
    return Intl.message(
      '$hours hours ago',
      name: 'hoursAgo',
      desc: '',
      args: [hours],
    );
  }

  /// `{days} days ago`
  String daysAgo(int days) {
    return Intl.message(
      '$days days ago',
      name: 'daysAgo',
      desc: '',
      args: [days],
    );
  }

  /// `AI Coach`
  String get aiCoach {
    return Intl.message('AI Coach', name: 'aiCoach', desc: '', args: []);
  }

  /// `Type a message...`
  String get typeMessage {
    return Intl.message(
      'Type a message...',
      name: 'typeMessage',
      desc: '',
      args: [],
    );
  }

  /// `Online`
  String get online {
    return Intl.message('Online', name: 'online', desc: '', args: []);
  }

  /// `I'm here to support you in your journey towards your goals.`
  String get aiGreeting {
    return Intl.message(
      'I\'m here to support you in your journey towards your goals.',
      name: 'aiGreeting',
      desc: '',
      args: [],
    );
  }

  /// `Completion Rate`
  String get completionRate {
    return Intl.message(
      'Completion Rate',
      name: 'completionRate',
      desc: '',
      args: [],
    );
  }

  /// `Streak`
  String get streak {
    return Intl.message('Streak', name: 'streak', desc: '', args: []);
  }

  /// `Hello. Please introduce yourself briefly as my AI coach and comment on my habit progress and streak today.`
  String get initialGreeting {
    return Intl.message(
      'Hello. Please introduce yourself briefly as my AI coach and comment on my habit progress and streak today.',
      name: 'initialGreeting',
      desc: '',
      args: [],
    );
  }

  /// `Clear Chat`
  String get clearChatTitle {
    return Intl.message(
      'Clear Chat',
      name: 'clearChatTitle',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to clear the conversation?`
  String get clearChatConfirm {
    return Intl.message(
      'Are you sure you want to clear the conversation?',
      name: 'clearChatConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `API rate limit exceeded. Please try again in a moment.`
  String get geminiQuotaExceeded {
    return Intl.message(
      'API rate limit exceeded. Please try again in a moment.',
      name: 'geminiQuotaExceeded',
      desc: '',
      args: [],
    );
  }

  /// `Invalid Gemini API key configuration.`
  String get geminiApiKeyError {
    return Intl.message(
      'Invalid Gemini API key configuration.',
      name: 'geminiApiKeyError',
      desc: '',
      args: [],
    );
  }

  /// `Gemini server error.`
  String get geminiServerError {
    return Intl.message(
      'Gemini server error.',
      name: 'geminiServerError',
      desc: '',
      args: [],
    );
  }

  /// `An unexpected error occurred.`
  String get unexpectedError {
    return Intl.message(
      'An unexpected error occurred.',
      name: 'unexpectedError',
      desc: '',
      args: [],
    );
  }

  /// `AI API Key`
  String get aiApiKeyTitle {
    return Intl.message(
      'AI API Key',
      name: 'aiApiKeyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Custom Gemini API key for AI features`
  String get aiApiKeySubtitle {
    return Intl.message(
      'Custom Gemini API key for AI features',
      name: 'aiApiKeySubtitle',
      desc: '',
      args: [],
    );
  }

  /// `AI Model`
  String get aiModelTitle {
    return Intl.message('AI Model', name: 'aiModelTitle', desc: '', args: []);
  }

  /// `Select Gemini model for AI features`
  String get aiModelSubtitle {
    return Intl.message(
      'Select Gemini model for AI features',
      name: 'aiModelSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Choose AI Model`
  String get aiModelDialogTitle {
    return Intl.message(
      'Choose AI Model',
      name: 'aiModelDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Select the Gemini AI model to use for habit coaching, plan generation, and AI chat.`
  String get aiModelDialogDesc {
    return Intl.message(
      'Select the Gemini AI model to use for habit coaching, plan generation, and AI chat.',
      name: 'aiModelDialogDesc',
      desc: '',
      args: [],
    );
  }

  /// `Custom Model`
  String get customModel {
    return Intl.message(
      'Custom Model',
      name: 'customModel',
      desc: '',
      args: [],
    );
  }

  /// `Enter model ID (e.g. gemini-3.8-flash)`
  String get customModelHint {
    return Intl.message(
      'Enter model ID (e.g. gemini-3.8-flash)',
      name: 'customModelHint',
      desc: '',
      args: [],
    );
  }

  /// `Specify any other accessible Gemini model ID`
  String get customModelDesc {
    return Intl.message(
      'Specify any other accessible Gemini model ID',
      name: 'customModelDesc',
      desc: '',
      args: [],
    );
  }

  /// `AI model updated successfully`
  String get modelSavedSuccess {
    return Intl.message(
      'AI model updated successfully',
      name: 'modelSavedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Reset to default AI model`
  String get modelResetSuccess {
    return Intl.message(
      'Reset to default AI model',
      name: 'modelResetSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Fastest • Default`
  String get fastestModel {
    return Intl.message(
      'Fastest • Default',
      name: 'fastestModel',
      desc: '',
      args: [],
    );
  }

  /// `Balanced • High Speed`
  String get balancedModel {
    return Intl.message(
      'Balanced • High Speed',
      name: 'balancedModel',
      desc: '',
      args: [],
    );
  }

  /// `High Intelligence`
  String get smartestModel {
    return Intl.message(
      'High Intelligence',
      name: 'smartestModel',
      desc: '',
      args: [],
    );
  }

  /// `Advanced Reasoning`
  String get reasoningModel {
    return Intl.message(
      'Advanced Reasoning',
      name: 'reasoningModel',
      desc: '',
      args: [],
    );
  }

  /// `Custom key active`
  String get customApiKeyActive {
    return Intl.message(
      'Custom key active',
      name: 'customApiKeyActive',
      desc: '',
      args: [],
    );
  }

  /// `Default system key active`
  String get defaultApiKeyActive {
    return Intl.message(
      'Default system key active',
      name: 'defaultApiKeyActive',
      desc: '',
      args: [],
    );
  }

  /// `Gemini API Key`
  String get customApiKeyDialogTitle {
    return Intl.message(
      'Gemini API Key',
      name: 'customApiKeyDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `You can provide your own Gemini API key to use for AI features instead of the default key.`
  String get customApiKeyDialogDesc {
    return Intl.message(
      'You can provide your own Gemini API key to use for AI features instead of the default key.',
      name: 'customApiKeyDialogDesc',
      desc: '',
      args: [],
    );
  }

  /// `Paste your Gemini API key (AIza...)`
  String get apiKeyHint {
    return Intl.message(
      'Paste your Gemini API key (AIza...)',
      name: 'apiKeyHint',
      desc: '',
      args: [],
    );
  }

  /// `Reset to Default`
  String get resetToDefault {
    return Intl.message(
      'Reset to Default',
      name: 'resetToDefault',
      desc: '',
      args: [],
    );
  }

  /// `API key saved successfully`
  String get apiKeySavedSuccess {
    return Intl.message(
      'API key saved successfully',
      name: 'apiKeySavedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Custom API key removed. Using default key.`
  String get apiKeyClearedSuccess {
    return Intl.message(
      'Custom API key removed. Using default key.',
      name: 'apiKeyClearedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid API key`
  String get invalidApiKeyFormat {
    return Intl.message(
      'Please enter a valid API key',
      name: 'invalidApiKeyFormat',
      desc: '',
      args: [],
    );
  }

  /// `Get a free API key from Google AI Studio`
  String get getKeyInfo {
    return Intl.message(
      'Get a free API key from Google AI Studio',
      name: 'getKeyInfo',
      desc: '',
      args: [],
    );
  }

  /// `Tap to configure`
  String get tapToEdit {
    return Intl.message(
      'Tap to configure',
      name: 'tapToEdit',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Paste`
  String get paste {
    return Intl.message('Paste', name: 'paste', desc: '', args: []);
  }

  /// `API Key Required`
  String get apiKeyRequired {
    return Intl.message(
      'API Key Required',
      name: 'apiKeyRequired',
      desc: '',
      args: [],
    );
  }

  /// `Working`
  String get apiKeyValid {
    return Intl.message('Working', name: 'apiKeyValid', desc: '', args: []);
  }

  /// `Not Working`
  String get apiKeyNotWorking {
    return Intl.message(
      'Not Working',
      name: 'apiKeyNotWorking',
      desc: '',
      args: [],
    );
  }

  /// `Checking...`
  String get apiKeyChecking {
    return Intl.message(
      'Checking...',
      name: 'apiKeyChecking',
      desc: '',
      args: [],
    );
  }

  /// `AI Service Unavailable`
  String get aiServiceUnavailableTitle {
    return Intl.message(
      'AI Service Unavailable',
      name: 'aiServiceUnavailableTitle',
      desc: '',
      args: [],
    );
  }

  /// `There is an issue with the AI API key. A valid API key must be added for AI services to work.`
  String get apiKeyRequiredDialogMessage {
    return Intl.message(
      'There is an issue with the AI API key. A valid API key must be added for AI services to work.',
      name: 'apiKeyRequiredDialogMessage',
      desc: '',
      args: [],
    );
  }

  /// `Configure Key`
  String get configureApiKey {
    return Intl.message(
      'Configure Key',
      name: 'configureApiKey',
      desc: '',
      args: [],
    );
  }

  /// `The API key is invalid or has expired. Please verify and try again.`
  String get apiKeyInvalidError {
    return Intl.message(
      'The API key is invalid or has expired. Please verify and try again.',
      name: 'apiKeyInvalidError',
      desc: '',
      args: [],
    );
  }

  /// `Validating key...`
  String get apiKeyValidating {
    return Intl.message(
      'Validating key...',
      name: 'apiKeyValidating',
      desc: '',
      args: [],
    );
  }

  /// `System Language`
  String get systemLanguage {
    return Intl.message(
      'System Language',
      name: 'systemLanguage',
      desc: '',
      args: [],
    );
  }

  /// `No habits yet`
  String get noHabitsYet {
    return Intl.message(
      'No habits yet',
      name: 'noHabitsYet',
      desc: '',
      args: [],
    );
  }

  /// `Add your first habit with the + button`
  String get addFirstHabitSubtitle {
    return Intl.message(
      'Add your first habit with the + button',
      name: 'addFirstHabitSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `{count} Selected`
  String itemsSelected(int count) {
    return Intl.message(
      '$count Selected',
      name: 'itemsSelected',
      desc: '',
      args: [count],
    );
  }

  /// `Choose Color`
  String get chooseColor {
    return Intl.message(
      'Choose Color',
      name: 'chooseColor',
      desc: '',
      args: [],
    );
  }

  /// `Delete Selected`
  String get deleteSelected {
    return Intl.message(
      'Delete Selected',
      name: 'deleteSelected',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete {count} habit(s)? This action cannot be undone.`
  String deleteSelectedConfirm(int count) {
    return Intl.message(
      'Are you sure you want to delete $count habit(s)? This action cannot be undone.',
      name: 'deleteSelectedConfirm',
      desc: '',
      args: [count],
    );
  }

  /// `Scan Habits`
  String get scanHabitsTitle {
    return Intl.message(
      'Scan Habits',
      name: 'scanHabitsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Extract tasks from an image automatically.`
  String get scanHabitsDesc {
    return Intl.message(
      'Extract tasks from an image automatically.',
      name: 'scanHabitsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Camera`
  String get camera {
    return Intl.message('Camera', name: 'camera', desc: '', args: []);
  }

  /// `Gallery`
  String get gallery {
    return Intl.message('Gallery', name: 'gallery', desc: '', args: []);
  }

  /// `No Habits Detected`
  String get noHabitsDetected {
    return Intl.message(
      'No Habits Detected',
      name: 'noHabitsDetected',
      desc: '',
      args: [],
    );
  }

  /// `We could not find any clear tasks or habits in this image. Please try another one.`
  String get noHabitsDetectedDesc {
    return Intl.message(
      'We could not find any clear tasks or habits in this image. Please try another one.',
      name: 'noHabitsDetectedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Detected Habits`
  String get detectedHabits {
    return Intl.message(
      'Detected Habits',
      name: 'detectedHabits',
      desc: '',
      args: [],
    );
  }

  /// `Save Selected`
  String get saveSelected {
    return Intl.message(
      'Save Selected',
      name: 'saveSelected',
      desc: '',
      args: [],
    );
  }

  /// `Added the selected habits successfully.`
  String get addedSelectedHabitsSuccess {
    return Intl.message(
      'Added the selected habits successfully.',
      name: 'addedSelectedHabitsSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Something went wrong`
  String get somethingWentWrong {
    return Intl.message(
      'Something went wrong',
      name: 'somethingWentWrong',
      desc: '',
      args: [],
    );
  }

  /// `Try Again`
  String get tryAgain {
    return Intl.message('Try Again', name: 'tryAgain', desc: '', args: []);
  }

  /// `Loading your habits...`
  String get loadingHabits {
    return Intl.message(
      'Loading your habits...',
      name: 'loadingHabits',
      desc: '',
      args: [],
    );
  }

  /// `Just a moment`
  String get justAMoment {
    return Intl.message(
      'Just a moment',
      name: 'justAMoment',
      desc: '',
      args: [],
    );
  }

  /// `Clearing data...`
  String get clearingData {
    return Intl.message(
      'Clearing data...',
      name: 'clearingData',
      desc: '',
      args: [],
    );
  }

  /// `Data cleared successfully! Restarting app...`
  String get dataClearedSuccess {
    return Intl.message(
      'Data cleared successfully! Restarting app...',
      name: 'dataClearedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Failed to clear data: {message}`
  String failedToClearData(String message) {
    return Intl.message(
      'Failed to clear data: $message',
      name: 'failedToClearData',
      desc: '',
      args: [message],
    );
  }

  /// `Are you sure you want to delete all habits and settings? This action cannot be undone.`
  String get clearAllDataConfirm {
    return Intl.message(
      'Are you sure you want to delete all habits and settings? This action cannot be undone.',
      name: 'clearAllDataConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Notifications disabled`
  String get notificationsDisabled {
    return Intl.message(
      'Notifications disabled',
      name: 'notificationsDisabled',
      desc: '',
      args: [],
    );
  }

  /// `Reminder set for {time}`
  String reminderSetFor(String time) {
    return Intl.message(
      'Reminder set for $time',
      name: 'reminderSetFor',
      desc: '',
      args: [time],
    );
  }

  /// `Test Notification`
  String get testNotification {
    return Intl.message(
      'Test Notification',
      name: 'testNotification',
      desc: '',
      args: [],
    );
  }

  /// `Send a test notification to verify delivery`
  String get testNotificationDesc {
    return Intl.message(
      'Send a test notification to verify delivery',
      name: 'testNotificationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Notification Test`
  String get notificationTestTitle {
    return Intl.message(
      'Notification Test',
      name: 'notificationTestTitle',
      desc: '',
      args: [],
    );
  }

  /// `Test notification sent! Check your notification bar.`
  String get notificationTestSent {
    return Intl.message(
      'Test notification sent! Check your notification bar.',
      name: 'notificationTestSent',
      desc: '',
      args: [],
    );
  }

  /// `Reminders Enabled!`
  String get remindersEnabledTitle {
    return Intl.message(
      'Reminders Enabled!',
      name: 'remindersEnabledTitle',
      desc: '',
      args: [],
    );
  }

  /// `You will receive daily habit checks.`
  String get remindersEnabledBody {
    return Intl.message(
      'You will receive daily habit checks.',
      name: 'remindersEnabledBody',
      desc: '',
      args: [],
    );
  }

  /// `Protect Your Streak`
  String get streakWarning9PmTitle {
    return Intl.message(
      'Protect Your Streak',
      name: 'streakWarning9PmTitle',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{You still have 1 habit left today. Complete it now to keep your streak alive.} other{You still have {count} habits left today. Complete them now to keep your streak alive.}}`
  String streakWarning9PmBody(int count) {
    return Intl.plural(
      count,
      one: 'You still have 1 habit left today. Complete it now to keep your streak alive.',
      other:
          'You still have $count habits left today. Complete them now to keep your streak alive.',
      name: 'streakWarning9PmBody',
      desc: '',
      args: [count],
    );
  }

  /// `Check your remaining habits before the day ends to keep your streak alive.`
  String get streakWarning9PmDefaultBody {
    return Intl.message(
      'Check your remaining habits before the day ends to keep your streak alive.',
      name: 'streakWarning9PmDefaultBody',
      desc: '',
      args: [],
    );
  }

  /// `Last Chance Before Midnight`
  String get streakWarning10PmTitle {
    return Intl.message(
      'Last Chance Before Midnight',
      name: 'streakWarning10PmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Only 2 hours left before the day ends! Finish your remaining habits now so your streak does not reset.`
  String get streakWarning10PmBody {
    return Intl.message(
      'Only 2 hours left before the day ends! Finish your remaining habits now so your streak does not reset.',
      name: 'streakWarning10PmBody',
      desc: '',
      args: [],
    );
  }

  /// `Streak Saver Alerts`
  String get streakSaverTitle {
    return Intl.message(
      'Streak Saver Alerts',
      name: 'streakSaverTitle',
      desc: '',
      args: [],
    );
  }

  /// `Two-stage evening reminder at 9:00 PM & 10:00 PM`
  String get streakSaverSubtitle {
    return Intl.message(
      'Two-stage evening reminder at 9:00 PM & 10:00 PM',
      name: 'streakSaverSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Day {streak}`
  String streakDay(int streak) {
    return Intl.message(
      'Day $streak',
      name: 'streakDay',
      desc: '',
      args: [streak],
    );
  }

  /// `Currently Selected`
  String get currentlySelected {
    return Intl.message(
      'Currently Selected',
      name: 'currentlySelected',
      desc: '',
      args: [],
    );
  }

  /// `Tap to apply`
  String get tapToApply {
    return Intl.message('Tap to apply', name: 'tapToApply', desc: '', args: []);
  }

  /// `Theme not found`
  String get themeNotFound {
    return Intl.message(
      'Theme not found',
      name: 'themeNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `Generate a Plan`
  String get generatePlan {
    return Intl.message(
      'Generate a Plan',
      name: 'generatePlan',
      desc: '',
      args: [],
    );
  }

  /// `What do you want\nto work on?`
  String get generatePlanTitle {
    return Intl.message(
      'What do you want\nto work on?',
      name: 'generatePlanTitle',
      desc: '',
      args: [],
    );
  }

  /// `Choose a category and we'll build a personalized habit plan just for you.`
  String get generatePlanSubtitle {
    return Intl.message(
      'Choose a category and we\'ll build a personalized habit plan just for you.',
      name: 'generatePlanSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Generate My Plan ✨`
  String get generateMyPlan {
    return Intl.message(
      'Generate My Plan ✨',
      name: 'generateMyPlan',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get continueButton {
    return Intl.message('Continue', name: 'continueButton', desc: '', args: []);
  }

  /// `Optional`
  String get optional {
    return Intl.message('Optional', name: 'optional', desc: '', args: []);
  }

  /// `Your {category} Plan`
  String yourPlanTitle(String category) {
    return Intl.message(
      'Your $category Plan',
      name: 'yourPlanTitle',
      desc: '',
      args: [category],
    );
  }

  /// `{count} habits generated for you`
  String habitsGeneratedCount(int count) {
    return Intl.message(
      '$count habits generated for you',
      name: 'habitsGeneratedCount',
      desc: '',
      args: [count],
    );
  }

  /// `Select all`
  String get selectAll {
    return Intl.message('Select all', name: 'selectAll', desc: '', args: []);
  }

  /// `Clear`
  String get clear {
    return Intl.message('Clear', name: 'clear', desc: '', args: []);
  }

  /// `Add {count} Habit(s) to Tracker`
  String addHabitsToTracker(int count) {
    return Intl.message(
      'Add $count Habit(s) to Tracker',
      name: 'addHabitsToTracker',
      desc: '',
      args: [count],
    );
  }

  /// `Select at least one habit`
  String get selectAtLeastOneHabit {
    return Intl.message(
      'Select at least one habit',
      name: 'selectAtLeastOneHabit',
      desc: '',
      args: [],
    );
  }

  /// `Answer required`
  String get answerRequired {
    return Intl.message(
      'Answer required',
      name: 'answerRequired',
      desc: '',
      args: [],
    );
  }

  /// `Please answer this question to continue.`
  String get pleaseAnswerToContinue {
    return Intl.message(
      'Please answer this question to continue.',
      name: 'pleaseAnswerToContinue',
      desc: '',
      args: [],
    );
  }

  /// `Failed to generate plan. Please try again.`
  String get planGenerationFailed {
    return Intl.message(
      'Failed to generate plan. Please try again.',
      name: 'planGenerationFailed',
      desc: '',
      args: [],
    );
  }

  /// `🎉 Plan activated!`
  String get planActivatedTitle {
    return Intl.message(
      '🎉 Plan activated!',
      name: 'planActivatedTitle',
      desc: '',
      args: [],
    );
  }

  /// `{count} habits added to your tracker.`
  String planActivatedDesc(int count) {
    return Intl.message(
      '$count habits added to your tracker.',
      name: 'planActivatedDesc',
      desc: '',
      args: [count],
    );
  }

  /// `Sports & Fitness`
  String get categorySports {
    return Intl.message(
      'Sports & Fitness',
      name: 'categorySports',
      desc: '',
      args: [],
    );
  }

  /// `Build a consistent fitness routine`
  String get categorySportsDesc {
    return Intl.message(
      'Build a consistent fitness routine',
      name: 'categorySportsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Nutrition`
  String get categoryNutrition {
    return Intl.message(
      'Nutrition',
      name: 'categoryNutrition',
      desc: '',
      args: [],
    );
  }

  /// `Improve your diet and reach your health goals`
  String get categoryNutritionDesc {
    return Intl.message(
      'Improve your diet and reach your health goals',
      name: 'categoryNutritionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Study`
  String get categoryStudy {
    return Intl.message('Study', name: 'categoryStudy', desc: '', args: []);
  }

  /// `Boost your academic performance`
  String get categoryStudyDesc {
    return Intl.message(
      'Boost your academic performance',
      name: 'categoryStudyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Learn a New Skill`
  String get categoryLearning {
    return Intl.message(
      'Learn a New Skill',
      name: 'categoryLearning',
      desc: '',
      args: [],
    );
  }

  /// `Master any skill step by step`
  String get categoryLearningDesc {
    return Intl.message(
      'Master any skill step by step',
      name: 'categoryLearningDesc',
      desc: '',
      args: [],
    );
  }

  /// `Habit Tracker`
  String get dailyReminderTitle {
    return Intl.message(
      'Habit Tracker',
      name: 'dailyReminderTitle',
      desc: '',
      args: [],
    );
  }

  /// `Time to check your habits!`
  String get dailyReminderBody {
    return Intl.message(
      'Time to check your habits!',
      name: 'dailyReminderBody',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{You have 1 task left to complete today.} other{You have {count} tasks left to complete today.}}`
  String dailyReminderPendingTasks(int count) {
    return Intl.plural(
      count,
      one: 'You have 1 task left to complete today.',
      other: 'You have $count tasks left to complete today.',
      name: 'dailyReminderPendingTasks',
      desc: '',
      args: [count],
    );
  }

  /// `Awesome! You have completed all your tasks for today.`
  String get dailyReminderAllCompleted {
    return Intl.message(
      'Awesome! You have completed all your tasks for today.',
      name: 'dailyReminderAllCompleted',
      desc: '',
      args: [],
    );
  }

  /// `No tasks registered yet. Start adding your daily habits today.`
  String get dailyReminderNoTasks {
    return Intl.message(
      'No tasks registered yet. Start adding your daily habits today.',
      name: 'dailyReminderNoTasks',
      desc: '',
      args: [],
    );
  }

  /// `All habits completed today! 🎉`
  String get allHabitsCompletedToday {
    return Intl.message(
      'All habits completed today! 🎉',
      name: 'allHabitsCompletedToday',
      desc: '',
      args: [],
    );
  }

  /// `+{count} more habits...`
  String moreHabitsCount(int count) {
    return Intl.message(
      '+$count more habits...',
      name: 'moreHabitsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Battery Optimization Active`
  String get batteryOptimizationWarningTitle {
    return Intl.message(
      'Battery Optimization Active',
      name: 'batteryOptimizationWarningTitle',
      desc: '',
      args: [],
    );
  }

  /// `OEM battery savers (Samsung, Xiaomi) may silence your alarms. Tap to exempt the app from power restrictions.`
  String get batteryOptimizationWarningSubtitle {
    return Intl.message(
      'OEM battery savers (Samsung, Xiaomi) may silence your alarms. Tap to exempt the app from power restrictions.',
      name: 'batteryOptimizationWarningSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Fix Alarms`
  String get batteryOptimizationExemptAction {
    return Intl.message(
      'Fix Alarms',
      name: 'batteryOptimizationExemptAction',
      desc: '',
      args: [],
    );
  }

  /// `Battery optimization exempted. Alarms will trigger reliably on time.`
  String get batteryOptimizationExemptSuccess {
    return Intl.message(
      'Battery optimization exempted. Alarms will trigger reliably on time.',
      name: 'batteryOptimizationExemptSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Reliable alarms active`
  String get reliableAlarmsActive {
    return Intl.message(
      'Reliable alarms active',
      name: 'reliableAlarmsActive',
      desc: '',
      args: [],
    );
  }

  /// `New Update Available: v{version}`
  String appUpdateAvailableTitle(String version) {
    return Intl.message(
      'New Update Available: v$version',
      name: 'appUpdateAvailableTitle',
      desc: '',
      args: [version],
    );
  }

  /// `Current v{version} • Tap to download`
  String appUpdateAvailableSubtitle(String version) {
    return Intl.message(
      'Current v$version • Tap to download',
      name: 'appUpdateAvailableSubtitle',
      desc: '',
      args: [version],
    );
  }

  /// `UPDATE`
  String get appUpdateBadge {
    return Intl.message('UPDATE', name: 'appUpdateBadge', desc: '', args: []);
  }

  /// `New Update Available`
  String get appUpdateDialogTitle {
    return Intl.message(
      'New Update Available',
      name: 'appUpdateDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `A new version (v{latestVersion}) is available on GitHub.\nYour current version: (v{currentVersion}).\nWould you like to download the update now?`
  String appUpdateDialogMessage(String latestVersion, String currentVersion) {
    return Intl.message(
      'A new version (v$latestVersion) is available on GitHub.\nYour current version: (v$currentVersion).\nWould you like to download the update now?',
      name: 'appUpdateDialogMessage',
      desc: '',
      args: [latestVersion, currentVersion],
    );
  }

  /// `Download Update`
  String get appUpdateDownloadButton {
    return Intl.message(
      'Download Update',
      name: 'appUpdateDownloadButton',
      desc: '',
      args: [],
    );
  }

  /// `Later`
  String get appUpdateLaterButton {
    return Intl.message(
      'Later',
      name: 'appUpdateLaterButton',
      desc: '',
      args: [],
    );
  }

  /// `App Update`
  String get appUpdateCheckTitle {
    return Intl.message(
      'App Update',
      name: 'appUpdateCheckTitle',
      desc: '',
      args: [],
    );
  }

  /// `You're up to date (v{version})`
  String appUpdateUpToDateSubtitle(String version) {
    return Intl.message(
      'You\'re up to date (v$version)',
      name: 'appUpdateUpToDateSubtitle',
      desc: '',
      args: [version],
    );
  }

  /// `Current v{version} • Tap to check GitHub`
  String appUpdateTapToCheckSubtitle(String version) {
    return Intl.message(
      'Current v$version • Tap to check GitHub',
      name: 'appUpdateTapToCheckSubtitle',
      desc: '',
      args: [version],
    );
  }

  /// `Checking for updates...`
  String get appUpdateCheckingSubtitle {
    return Intl.message(
      'Checking for updates...',
      name: 'appUpdateCheckingSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Check failed • Tap to retry`
  String get appUpdateCheckFailedSubtitle {
    return Intl.message(
      'Check failed • Tap to retry',
      name: 'appUpdateCheckFailedSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `You're already on the latest version (v{version})`
  String appUpdateUpToDateSnack(String version) {
    return Intl.message(
      'You\'re already on the latest version (v$version)',
      name: 'appUpdateUpToDateSnack',
      desc: '',
      args: [version],
    );
  }

  /// `Downloading update...`
  String get appUpdateDownloadingTitle {
    return Intl.message(
      'Downloading update...',
      name: 'appUpdateDownloadingTitle',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded {percent}% • Tap to view progress`
  String appUpdateDownloadingSubtitle(int percent) {
    return Intl.message(
      'Downloaded $percent% • Tap to view progress',
      name: 'appUpdateDownloadingSubtitle',
      desc: '',
      args: [percent],
    );
  }

  /// `Verifying file integrity (SHA-256)...`
  String get appUpdateVerifyingMessage {
    return Intl.message(
      'Verifying file integrity (SHA-256)...',
      name: 'appUpdateVerifyingMessage',
      desc: '',
      args: [],
    );
  }

  /// `Opened Android installer to complete the update...`
  String get appUpdateInstallingMessage {
    return Intl.message(
      'Opened Android installer to complete the update...',
      name: 'appUpdateInstallingMessage',
      desc: '',
      args: [],
    );
  }

  /// `Update Ready to Install`
  String get appUpdateReadyToInstallTitle {
    return Intl.message(
      'Update Ready to Install',
      name: 'appUpdateReadyToInstallTitle',
      desc: '',
      args: [],
    );
  }

  /// `Verified • Tap to install`
  String get appUpdateReadyToInstallSubtitle {
    return Intl.message(
      'Verified • Tap to install',
      name: 'appUpdateReadyToInstallSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Install Update Now`
  String get appUpdateInstallNowButton {
    return Intl.message(
      'Install Update Now',
      name: 'appUpdateInstallNowButton',
      desc: '',
      args: [],
    );
  }

  /// `Update Now`
  String get appUpdateStartNowButton {
    return Intl.message(
      'Update Now',
      name: 'appUpdateStartNowButton',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get appUpdateCancelButton {
    return Intl.message(
      'Cancel',
      name: 'appUpdateCancelButton',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get appUpdateRetryButton {
    return Intl.message(
      'Retry',
      name: 'appUpdateRetryButton',
      desc: '',
      args: [],
    );
  }

  /// `Open Release on GitHub`
  String get appUpdateOpenGithubButton {
    return Intl.message(
      'Open Release on GitHub',
      name: 'appUpdateOpenGithubButton',
      desc: '',
      args: [],
    );
  }

  /// `What's new in this release`
  String get appUpdateReleaseNotesTitle {
    return Intl.message(
      'What\'s new in this release',
      name: 'appUpdateReleaseNotesTitle',
      desc: '',
      args: [],
    );
  }

  /// `No release notes provided.`
  String get appUpdateNoReleaseNotes {
    return Intl.message(
      'No release notes provided.',
      name: 'appUpdateNoReleaseNotes',
      desc: '',
      args: [],
    );
  }

  /// `Current v{current} → New v{latest}`
  String appUpdateVersionComparison(String current, String latest) {
    return Intl.message(
      'Current v$current → New v$latest',
      name: 'appUpdateVersionComparison',
      desc: '',
      args: [current, latest],
    );
  }

  /// `No direct APK file is attached to this release. You can open the release page on GitHub.`
  String get appUpdateNoApkAssetNotice {
    return Intl.message(
      'No direct APK file is attached to this release. You can open the release page on GitHub.',
      name: 'appUpdateNoApkAssetNotice',
      desc: '',
      args: [],
    );
  }

  /// `No SHA-256 checksum available`
  String get appUpdateChecksumMissingTitle {
    return Intl.message(
      'No SHA-256 checksum available',
      name: 'appUpdateChecksumMissingTitle',
      desc: '',
      args: [],
    );
  }

  /// `The APK was downloaded from GitHub, but this release does not include a SHA-256 checksum for extra verification. Do you want to continue to the installer?`
  String get appUpdateChecksumMissingMessage {
    return Intl.message(
      'The APK was downloaded from GitHub, but this release does not include a SHA-256 checksum for extra verification. Do you want to continue to the installer?',
      name: 'appUpdateChecksumMissingMessage',
      desc: '',
      args: [],
    );
  }

  /// `Continue & Install`
  String get appUpdateProceedInstallButton {
    return Intl.message(
      'Continue & Install',
      name: 'appUpdateProceedInstallButton',
      desc: '',
      args: [],
    );
  }

  /// `SHA-256 verification failed. The downloaded file was deleted for your safety.`
  String get appUpdateChecksumMismatchError {
    return Intl.message(
      'SHA-256 verification failed. The downloaded file was deleted for your safety.',
      name: 'appUpdateChecksumMismatchError',
      desc: '',
      args: [],
    );
  }

  /// `Install Permission Required`
  String get appUpdatePermissionTitle {
    return Intl.message(
      'Install Permission Required',
      name: 'appUpdatePermissionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Allow this app to install updates in system settings, then return to continue automatically.`
  String get appUpdatePermissionMessage {
    return Intl.message(
      'Allow this app to install updates in system settings, then return to continue automatically.',
      name: 'appUpdatePermissionMessage',
      desc: '',
      args: [],
    );
  }

  /// `Install permission is still disabled. You can try again.`
  String get appUpdatePermissionStillDenied {
    return Intl.message(
      'Install permission is still disabled. You can try again.',
      name: 'appUpdatePermissionStillDenied',
      desc: '',
      args: [],
    );
  }

  /// `Open Permission Settings`
  String get appUpdateOpenSettingsButton {
    return Intl.message(
      'Open Permission Settings',
      name: 'appUpdateOpenSettingsButton',
      desc: '',
      args: [],
    );
  }

  /// `The cached update file was removed by the system. Please download it again.`
  String get appUpdateFileMissingError {
    return Intl.message(
      'The cached update file was removed by the system. Please download it again.',
      name: 'appUpdateFileMissingError',
      desc: '',
      args: [],
    );
  }

  /// `The update signing key does not match the installed app (for example, migrating from a debug build to an official release). Open the release page and reinstall after uninstalling the old build.`
  String get appUpdateSignatureMismatchError {
    return Intl.message(
      'The update signing key does not match the installed app (for example, migrating from a debug build to an official release). Open the release page and reinstall after uninstalling the old build.',
      name: 'appUpdateSignatureMismatchError',
      desc: '',
      args: [],
    );
  }

  /// `The downloaded package belongs to a different app and installation was blocked.`
  String get appUpdatePackageMismatchError {
    return Intl.message(
      'The downloaded package belongs to a different app and installation was blocked.',
      name: 'appUpdatePackageMismatchError',
      desc: '',
      args: [],
    );
  }

  /// `The downloaded APK is corrupted or invalid. Please download it again.`
  String get appUpdateInvalidApkError {
    return Intl.message(
      'The downloaded APK is corrupted or invalid. Please download it again.',
      name: 'appUpdateInvalidApkError',
      desc: '',
      args: [],
    );
  }

  /// `Not enough storage space to download the update.`
  String get appUpdateDiskSpaceError {
    return Intl.message(
      'Not enough storage space to download the update.',
      name: 'appUpdateDiskSpaceError',
      desc: '',
      args: [],
    );
  }

  /// `GitHub API rate limit reached temporarily. Please try again shortly.`
  String get appUpdateRateLimitedError {
    return Intl.message(
      'GitHub API rate limit reached temporarily. Please try again shortly.',
      name: 'appUpdateRateLimitedError',
      desc: '',
      args: [],
    );
  }

  /// `GitHub rate limit reached. Try again after {time}.`
  String appUpdateRateLimitedRetryAt(String time) {
    return Intl.message(
      'GitHub rate limit reached. Try again after $time.',
      name: 'appUpdateRateLimitedRetryAt',
      desc: '',
      args: [time],
    );
  }

  /// `No published releases found on GitHub yet.`
  String get appUpdateNoReleasesError {
    return Intl.message(
      'No published releases found on GitHub yet.',
      name: 'appUpdateNoReleasesError',
      desc: '',
      args: [],
    );
  }

  /// `Unable to connect. Check your internet connection and try again.`
  String get appUpdateNetworkError {
    return Intl.message(
      'Unable to connect. Check your internet connection and try again.',
      name: 'appUpdateNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `Connection timed out. Please try again.`
  String get appUpdateTimeoutError {
    return Intl.message(
      'Connection timed out. Please try again.',
      name: 'appUpdateTimeoutError',
      desc: '',
      args: [],
    );
  }

  /// `GitHub server returned an error.`
  String get appUpdateServerError {
    return Intl.message(
      'GitHub server returned an error.',
      name: 'appUpdateServerError',
      desc: '',
      args: [],
    );
  }

  /// `Please wait a few seconds before checking again.`
  String get appUpdateCheckDebounceMessage {
    return Intl.message(
      'Please wait a few seconds before checking again.',
      name: 'appUpdateCheckDebounceMessage',
      desc: '',
      args: [],
    );
  }

  /// `Direct APK installation is only available on Android. You can open the release page on GitHub.`
  String get appUpdateNonAndroidNotice {
    return Intl.message(
      'Direct APK installation is only available on Android. You can open the release page on GitHub.',
      name: 'appUpdateNonAndroidNotice',
      desc: '',
      args: [],
    );
  }

  /// `Cancel the active download and close this sheet?`
  String get appUpdateCloseWarning {
    return Intl.message(
      'Cancel the active download and close this sheet?',
      name: 'appUpdateCloseWarning',
      desc: '',
      args: [],
    );
  }

  /// `App Tour`
  String get showcaseTutorial {
    return Intl.message(
      'App Tour',
      name: 'showcaseTutorial',
      desc: '',
      args: [],
    );
  }

  /// `Step {current} of {total}`
  String showcaseStepIndicator(int current, int total) {
    return Intl.message(
      'Step $current of $total',
      name: 'showcaseStepIndicator',
      desc: '',
      args: [current, total],
    );
  }

  /// `Add a New Habit`
  String get showcaseAddHabitTitle {
    return Intl.message(
      'Add a New Habit',
      name: 'showcaseAddHabitTitle',
      desc: '',
      args: [],
    );
  }

  /// `Tap the (+) button to create your first habit step by step.`
  String get showcaseAddHabitDesc {
    return Intl.message(
      'Tap the (+) button to create your first habit step by step.',
      name: 'showcaseAddHabitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Type a habit name or pick a suggestion, then tap Add.`
  String get showcaseAddDialogHint {
    return Intl.message(
      'Type a habit name or pick a suggestion, then tap Add.',
      name: 'showcaseAddDialogHint',
      desc: '',
      args: [],
    );
  }

  /// `Complete Habit by Tap`
  String get showcaseCompleteHabitTitle {
    return Intl.message(
      'Complete Habit by Tap',
      name: 'showcaseCompleteHabitTitle',
      desc: '',
      args: [],
    );
  }

  /// `Tap once on the habit to mark it completed for today.`
  String get showcaseCompleteHabitDesc {
    return Intl.message(
      'Tap once on the habit to mark it completed for today.',
      name: 'showcaseCompleteHabitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Swipe to Edit`
  String get showcaseEditHabitTitle {
    return Intl.message(
      'Swipe to Edit',
      name: 'showcaseEditHabitTitle',
      desc: '',
      args: [],
    );
  }

  /// `Swipe the habit and tap ✏️ to edit its details.`
  String get showcaseEditHabitDesc {
    return Intl.message(
      'Swipe the habit and tap ✏️ to edit its details.',
      name: 'showcaseEditHabitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Edit the habit name, then tap Edit to save changes.`
  String get showcaseEditDialogHint {
    return Intl.message(
      'Edit the habit name, then tap Edit to save changes.',
      name: 'showcaseEditDialogHint',
      desc: '',
      args: [],
    );
  }

  /// `Swipe to Delete`
  String get showcaseDeleteHabitTitle {
    return Intl.message(
      'Swipe to Delete',
      name: 'showcaseDeleteHabitTitle',
      desc: '',
      args: [],
    );
  }

  /// `Swipe the habit the other way and tap 🗑️ to delete it.`
  String get showcaseDeleteHabitDesc {
    return Intl.message(
      'Swipe the habit the other way and tap 🗑️ to delete it.',
      name: 'showcaseDeleteHabitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Long Press to Reorder`
  String get showcaseReorderHabitTitle {
    return Intl.message(
      'Long Press to Reorder',
      name: 'showcaseReorderHabitTitle',
      desc: '',
      args: [],
    );
  }

  /// `Long press and drag any habit up or down to reorganize your priorities.`
  String get showcaseReorderHabitDesc {
    return Intl.message(
      'Long press and drag any habit up or down to reorganize your priorities.',
      name: 'showcaseReorderHabitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Next`
  String get showcaseNext {
    return Intl.message('Next', name: 'showcaseNext', desc: '', args: []);
  }

  /// `Previous`
  String get showcasePrev {
    return Intl.message('Previous', name: 'showcasePrev', desc: '', args: []);
  }

  /// `Skip`
  String get showcaseSkip {
    return Intl.message('Skip', name: 'showcaseSkip', desc: '', args: []);
  }

  /// `Get Started`
  String get showcaseFinish {
    return Intl.message(
      'Get Started',
      name: 'showcaseFinish',
      desc: '',
      args: [],
    );
  }

  /// `🎉 Well done! You have mastered all habit actions successfully.`
  String get showcaseCompletedToast {
    return Intl.message(
      '🎉 Well done! You have mastered all habit actions successfully.',
      name: 'showcaseCompletedToast',
      desc: '',
      args: [],
    );
  }

  /// `Read for 15 mins`
  String get quickHabitReading {
    return Intl.message(
      'Read for 15 mins',
      name: 'quickHabitReading',
      desc: '',
      args: [],
    );
  }

  /// `Drink 2L water`
  String get quickHabitWater {
    return Intl.message(
      'Drink 2L water',
      name: 'quickHabitWater',
      desc: '',
      args: [],
    );
  }

  /// `Walk for 20 mins`
  String get quickHabitWalking {
    return Intl.message(
      'Walk for 20 mins',
      name: 'quickHabitWalking',
      desc: '',
      args: [],
    );
  }

  /// `Read for 15 minutes`
  String get sampleHabit1 {
    return Intl.message(
      'Read for 15 minutes',
      name: 'sampleHabit1',
      desc: '',
      args: [],
    );
  }

  /// `Drink 2L of water`
  String get sampleHabit2 {
    return Intl.message(
      'Drink 2L of water',
      name: 'sampleHabit2',
      desc: '',
      args: [],
    );
  }

  /// `Incorrect Date & Time`
  String get invalidTimeTitle {
    return Intl.message(
      'Incorrect Date & Time',
      name: 'invalidTimeTitle',
      desc: '',
      args: [],
    );
  }

  /// `A date or time discrepancy was detected on your device. Please enable automatic date & time in your device settings, then try again.`
  String get invalidTimeDesc {
    return Intl.message(
      'A date or time discrepancy was detected on your device. Please enable automatic date & time in your device settings, then try again.',
      name: 'invalidTimeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Date and time are still not synchronized. Please adjust them in Settings.`
  String get invalidTimeStillIncorrect {
    return Intl.message(
      'Date and time are still not synchronized. Please adjust them in Settings.',
      name: 'invalidTimeStillIncorrect',
      desc: '',
      args: [],
    );
  }

  /// `Device Time: {time}`
  String invalidTimeDeviceTime(String time) {
    return Intl.message(
      'Device Time: $time',
      name: 'invalidTimeDeviceTime',
      desc: '',
      args: [time],
    );
  }

  /// `Undo`
  String get aiActionUndo {
    return Intl.message('Undo', name: 'aiActionUndo', desc: '', args: []);
  }

  /// `Undone`
  String get aiActionUndone {
    return Intl.message('Undone', name: 'aiActionUndone', desc: '', args: []);
  }

  /// `View in Home`
  String get aiActionViewInHome {
    return Intl.message(
      'View in Home',
      name: 'aiActionViewInHome',
      desc: '',
      args: [],
    );
  }

  /// `Habit Added`
  String get aiActionHabitCreated {
    return Intl.message(
      'Habit Added',
      name: 'aiActionHabitCreated',
      desc: '',
      args: [],
    );
  }

  /// `Routine Created Successfully`
  String get aiActionRoutineCreated {
    return Intl.message(
      'Routine Created Successfully',
      name: 'aiActionRoutineCreated',
      desc: '',
      args: [],
    );
  }

  /// `Habit Completed Successfully!`
  String get aiActionHabitCompleted {
    return Intl.message(
      'Habit Completed Successfully!',
      name: 'aiActionHabitCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Habit Updated`
  String get aiActionHabitUpdated {
    return Intl.message(
      'Habit Updated',
      name: 'aiActionHabitUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Habit Deleted`
  String get aiActionHabitDeleted {
    return Intl.message(
      'Habit Deleted',
      name: 'aiActionHabitDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Daily Reminder Scheduled`
  String get aiActionReminderScheduled {
    return Intl.message(
      'Daily Reminder Scheduled',
      name: 'aiActionReminderScheduled',
      desc: '',
      args: [],
    );
  }

  /// `Performance Analyzed`
  String get aiActionPerformanceAnalyzed {
    return Intl.message(
      'Performance Analyzed',
      name: 'aiActionPerformanceAnalyzed',
      desc: '',
      args: [],
    );
  }

  /// `Great Win! A step toward your identity 🔥`
  String get aiActionCelebrationTitle {
    return Intl.message(
      'Great Win! A step toward your identity 🔥',
      name: 'aiActionCelebrationTitle',
      desc: '',
      args: [],
    );
  }

  /// `Action undone successfully`
  String get aiActionUndoneSuccess {
    return Intl.message(
      'Action undone successfully',
      name: 'aiActionUndoneSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get drawerProfile {
    return Intl.message('Profile', name: 'drawerProfile', desc: '', args: []);
  }

  /// `Profile`
  String get profilePageTitle {
    return Intl.message(
      'Profile',
      name: 'profilePageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Level {level}`
  String profileLevelLabel(int level) {
    return Intl.message(
      'Level $level',
      name: 'profileLevelLabel',
      desc: '',
      args: [level],
    );
  }

  /// `{current} / {target} XP`
  String profileXpProgress(int current, int target) {
    return Intl.message(
      '$current / $target XP',
      name: 'profileXpProgress',
      desc: '',
      args: [current, target],
    );
  }

  /// `Total XP`
  String get profileTotalXp {
    return Intl.message('Total XP', name: 'profileTotalXp', desc: '', args: []);
  }

  /// `Weekly XP`
  String get profileWeeklyXp {
    return Intl.message(
      'Weekly XP',
      name: 'profileWeeklyXp',
      desc: '',
      args: [],
    );
  }

  /// `Rank`
  String get profileRank {
    return Intl.message('Rank', name: 'profileRank', desc: '', args: []);
  }

  /// `Badges`
  String get profileBadges {
    return Intl.message('Badges', name: 'profileBadges', desc: '', args: []);
  }

  /// `Current Streak`
  String get profileCurrentStreak {
    return Intl.message(
      'Current Streak',
      name: 'profileCurrentStreak',
      desc: '',
      args: [],
    );
  }

  /// `Best Streak`
  String get profileBestStreak {
    return Intl.message(
      'Best Streak',
      name: 'profileBestStreak',
      desc: '',
      args: [],
    );
  }

  /// `Active Days`
  String get profileActiveDays {
    return Intl.message(
      'Active Days',
      name: 'profileActiveDays',
      desc: '',
      args: [],
    );
  }

  /// `Perfect Days`
  String get profilePerfectDays {
    return Intl.message(
      'Perfect Days',
      name: 'profilePerfectDays',
      desc: '',
      args: [],
    );
  }

  /// `Guest Mode`
  String get profileGuestMode {
    return Intl.message(
      'Guest Mode',
      name: 'profileGuestMode',
      desc: '',
      args: [],
    );
  }

  /// `Compete on the Leaderboard`
  String get profileGuestBannerTitle {
    return Intl.message(
      'Compete on the Leaderboard',
      name: 'profileGuestBannerTitle',
      desc: '',
      args: [],
    );
  }

  /// `Sign in to sync your score, earn ranks, and compete with others.`
  String get profileGuestBannerDesc {
    return Intl.message(
      'Sign in to sync your score, earn ranks, and compete with others.',
      name: 'profileGuestBannerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Achievements & Badges`
  String get profileBadgesTitle {
    return Intl.message(
      'Achievements & Badges',
      name: 'profileBadgesTitle',
      desc: '',
      args: [],
    );
  }

  /// `{unlocked} / {total} Unlocked`
  String profileBadgesUnlockedCount(int unlocked, int total) {
    return Intl.message(
      '$unlocked / $total Unlocked',
      name: 'profileBadgesUnlockedCount',
      desc: '',
      args: [unlocked, total],
    );
  }

  /// `Leaderboard`
  String get profileLeaderboardTitle {
    return Intl.message(
      'Leaderboard',
      name: 'profileLeaderboardTitle',
      desc: '',
      args: [],
    );
  }

  /// `Weekly`
  String get profileTabWeekly {
    return Intl.message('Weekly', name: 'profileTabWeekly', desc: '', args: []);
  }

  /// `All Time`
  String get profileTabAllTime {
    return Intl.message(
      'All Time',
      name: 'profileTabAllTime',
      desc: '',
      args: [],
    );
  }

  /// `Live Synced`
  String get profileCloudSynced {
    return Intl.message(
      'Live Synced',
      name: 'profileCloudSynced',
      desc: '',
      args: [],
    );
  }

  /// `Local Mode`
  String get profileLocalOnly {
    return Intl.message(
      'Local Mode',
      name: 'profileLocalOnly',
      desc: '',
      args: [],
    );
  }

  /// `You`
  String get profileYouLabel {
    return Intl.message('You', name: 'profileYouLabel', desc: '', args: []);
  }

  /// `No competitors yet. Keep completing habits to lead the board!`
  String get profileLeaderboardEmpty {
    return Intl.message(
      'No competitors yet. Keep completing habits to lead the board!',
      name: 'profileLeaderboardEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Bronze League`
  String get leagueBronze {
    return Intl.message(
      'Bronze League',
      name: 'leagueBronze',
      desc: '',
      args: [],
    );
  }

  /// `Silver League`
  String get leagueSilver {
    return Intl.message(
      'Silver League',
      name: 'leagueSilver',
      desc: '',
      args: [],
    );
  }

  /// `Gold League`
  String get leagueGold {
    return Intl.message('Gold League', name: 'leagueGold', desc: '', args: []);
  }

  /// `Platinum League`
  String get leaguePlatinum {
    return Intl.message(
      'Platinum League',
      name: 'leaguePlatinum',
      desc: '',
      args: [],
    );
  }

  /// `Diamond League`
  String get leagueDiamond {
    return Intl.message(
      'Diamond League',
      name: 'leagueDiamond',
      desc: '',
      args: [],
    );
  }

  /// `Common`
  String get rarityCommon {
    return Intl.message('Common', name: 'rarityCommon', desc: '', args: []);
  }

  /// `Rare`
  String get rarityRare {
    return Intl.message('Rare', name: 'rarityRare', desc: '', args: []);
  }

  /// `Epic`
  String get rarityEpic {
    return Intl.message('Epic', name: 'rarityEpic', desc: '', args: []);
  }

  /// `Legendary`
  String get rarityLegendary {
    return Intl.message(
      'Legendary',
      name: 'rarityLegendary',
      desc: '',
      args: [],
    );
  }

  /// `Unlocked`
  String get badgeUnlockedStatus {
    return Intl.message(
      'Unlocked',
      name: 'badgeUnlockedStatus',
      desc: '',
      args: [],
    );
  }

  /// `Locked`
  String get badgeLockedStatus {
    return Intl.message(
      'Locked',
      name: 'badgeLockedStatus',
      desc: '',
      args: [],
    );
  }

  /// `Progress: {current} / {target}`
  String badgeProgressLabel(int current, int target) {
    return Intl.message(
      'Progress: $current / $target',
      name: 'badgeProgressLabel',
      desc: '',
      args: [current, target],
    );
  }

  /// `First Step`
  String get badgeFirstStepTitle {
    return Intl.message(
      'First Step',
      name: 'badgeFirstStepTitle',
      desc: '',
      args: [],
    );
  }

  /// `Complete your habits on at least 1 active day.`
  String get badgeFirstStepDesc {
    return Intl.message(
      'Complete your habits on at least 1 active day.',
      name: 'badgeFirstStepDesc',
      desc: '',
      args: [],
    );
  }

  /// `Spark Ignited`
  String get badgeStreak3Title {
    return Intl.message(
      'Spark Ignited',
      name: 'badgeStreak3Title',
      desc: '',
      args: [],
    );
  }

  /// `Maintain a 3-day habit streak.`
  String get badgeStreak3Desc {
    return Intl.message(
      'Maintain a 3-day habit streak.',
      name: 'badgeStreak3Desc',
      desc: '',
      args: [],
    );
  }

  /// `Week Warrior`
  String get badgeStreak7Title {
    return Intl.message(
      'Week Warrior',
      name: 'badgeStreak7Title',
      desc: '',
      args: [],
    );
  }

  /// `Maintain a 7-day habit streak.`
  String get badgeStreak7Desc {
    return Intl.message(
      'Maintain a 7-day habit streak.',
      name: 'badgeStreak7Desc',
      desc: '',
      args: [],
    );
  }

  /// `Iron Discipline`
  String get badgeStreak30Title {
    return Intl.message(
      'Iron Discipline',
      name: 'badgeStreak30Title',
      desc: '',
      args: [],
    );
  }

  /// `Maintain a 30-day habit streak.`
  String get badgeStreak30Desc {
    return Intl.message(
      'Maintain a 30-day habit streak.',
      name: 'badgeStreak30Desc',
      desc: '',
      args: [],
    );
  }

  /// `Unstoppable Legend`
  String get badgeStreak100Title {
    return Intl.message(
      'Unstoppable Legend',
      name: 'badgeStreak100Title',
      desc: '',
      args: [],
    );
  }

  /// `Maintain a 100-day habit streak.`
  String get badgeStreak100Desc {
    return Intl.message(
      'Maintain a 100-day habit streak.',
      name: 'badgeStreak100Desc',
      desc: '',
      args: [],
    );
  }

  /// `Clean Sweep`
  String get badgePerfectDayTitle {
    return Intl.message(
      'Clean Sweep',
      name: 'badgePerfectDayTitle',
      desc: '',
      args: [],
    );
  }

  /// `Complete 100% of your habits in a single day.`
  String get badgePerfectDayDesc {
    return Intl.message(
      'Complete 100% of your habits in a single day.',
      name: 'badgePerfectDayDesc',
      desc: '',
      args: [],
    );
  }

  /// `Perfectionist`
  String get badgePerfectWeekTitle {
    return Intl.message(
      'Perfectionist',
      name: 'badgePerfectWeekTitle',
      desc: '',
      args: [],
    );
  }

  /// `Achieve 7 perfect 100% completion days.`
  String get badgePerfectWeekDesc {
    return Intl.message(
      'Achieve 7 perfect 100% completion days.',
      name: 'badgePerfectWeekDesc',
      desc: '',
      args: [],
    );
  }

  /// `Habit Builder`
  String get badgeActive14Title {
    return Intl.message(
      'Habit Builder',
      name: 'badgeActive14Title',
      desc: '',
      args: [],
    );
  }

  /// `Stay active across 14 different days.`
  String get badgeActive14Desc {
    return Intl.message(
      'Stay active across 14 different days.',
      name: 'badgeActive14Desc',
      desc: '',
      args: [],
    );
  }

  /// `Gold Contender`
  String get badgeWeeklyChampTitle {
    return Intl.message(
      'Gold Contender',
      name: 'badgeWeeklyChampTitle',
      desc: '',
      args: [],
    );
  }

  /// `Earn 350 XP in a single week.`
  String get badgeWeeklyChampDesc {
    return Intl.message(
      'Earn 350 XP in a single week.',
      name: 'badgeWeeklyChampDesc',
      desc: '',
      args: [],
    );
  }

  /// `XP Master`
  String get badgeXpMasterTitle {
    return Intl.message(
      'XP Master',
      name: 'badgeXpMasterTitle',
      desc: '',
      args: [],
    );
  }

  /// `Accumulate 2,000 Total XP.`
  String get badgeXpMasterDesc {
    return Intl.message(
      'Accumulate 2,000 Total XP.',
      name: 'badgeXpMasterDesc',
      desc: '',
      args: [],
    );
  }

  /// `Level Up! You reached Level {level}`
  String profileLevelUpBanner(int level) {
    return Intl.message(
      'Level Up! You reached Level $level',
      name: 'profileLevelUpBanner',
      desc: '',
      args: [level],
    );
  }

  /// `New Badge Unlocked: {badge}`
  String profileBadgeUnlockedBanner(String badge) {
    return Intl.message(
      'New Badge Unlocked: $badge',
      name: 'profileBadgeUnlockedBanner',
      desc: '',
      args: [badge],
    );
  }

  /// `View`
  String get profileViewButton {
    return Intl.message('View', name: 'profileViewButton', desc: '', args: []);
  }

  /// `Arena & Ranking`
  String get drawerTopTenRank {
    return Intl.message(
      'Arena & Ranking',
      name: 'drawerTopTenRank',
      desc: '',
      args: [],
    );
  }

  /// `Arena & Ranking`
  String get leaderboardPageTitle {
    return Intl.message(
      'Arena & Ranking',
      name: 'leaderboardPageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Top 10 Participants`
  String get leaderboardTopTenTitle {
    return Intl.message(
      'Top 10 Participants',
      name: 'leaderboardTopTenTitle',
      desc: '',
      args: [],
    );
  }

  /// `Top 10`
  String get leaderboardTopTenBadge {
    return Intl.message(
      'Top 10',
      name: 'leaderboardTopTenBadge',
      desc: '',
      args: [],
    );
  }

  /// `Your Rank`
  String get leaderboardYourPosition {
    return Intl.message(
      'Your Rank',
      name: 'leaderboardYourPosition',
      desc: '',
      args: [],
    );
  }

  /// `Lv {level} • {percent}%`
  String leaderboardLevelProgress(int level, int percent) {
    return Intl.message(
      'Lv $level • $percent%',
      name: 'leaderboardLevelProgress',
      desc: '',
      args: [level, percent],
    );
  }

  /// `{percent}% of #1`
  String leaderboardScoreProgress(int percent) {
    return Intl.message(
      '$percent% of #1',
      name: 'leaderboardScoreProgress',
      desc: '',
      args: [percent],
    );
  }

  /// `+{xp} XP`
  String profileXpGainedTitle(int xp) {
    return Intl.message(
      '+$xp XP',
      name: 'profileXpGainedTitle',
      desc: '',
      args: [xp],
    );
  }

  /// `Level {level} • {total} XP`
  String profileXpTotalHint(int level, int total) {
    return Intl.message(
      'Level $level • $total XP',
      name: 'profileXpTotalHint',
      desc: '',
      args: [level, total],
    );
  }

  /// `Habit Streak`
  String get streakSectionTitle {
    return Intl.message(
      'Habit Streak',
      name: 'streakSectionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Habit Streak`
  String get streakPageTitle {
    return Intl.message(
      'Habit Streak',
      name: 'streakPageTitle',
      desc: '',
      args: [],
    );
  }

  /// `View all`
  String get streakViewAll {
    return Intl.message('View all', name: 'streakViewAll', desc: '', args: []);
  }

  /// `{current}/{target} days`
  String streakDaysProgress(int current, int target) {
    return Intl.message(
      '$current/$target days',
      name: 'streakDaysProgress',
      desc: '',
      args: [current, target],
    );
  }

  /// `{unlocked} of {total} unlocked`
  String streakUnlockedCount(int unlocked, int total) {
    return Intl.message(
      '$unlocked of $total unlocked',
      name: 'streakUnlockedCount',
      desc: '',
      args: [unlocked, total],
    );
  }

  /// `Mystery Crest`
  String get streakMysteryTitle {
    return Intl.message(
      'Mystery Crest',
      name: 'streakMysteryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Keep your flame alive to reveal this secret cosmic emblem.`
  String get streakMysteryDesc {
    return Intl.message(
      'Keep your flame alive to reveal this secret cosmic emblem.',
      name: 'streakMysteryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Next Milestone`
  String get streakNextMilestone {
    return Intl.message(
      'Next Milestone',
      name: 'streakNextMilestone',
      desc: '',
      args: [],
    );
  }

  /// `{days}d`
  String streakDayShort(int days) {
    return Intl.message(
      '${days}d',
      name: 'streakDayShort',
      desc: '',
      args: [days],
    );
  }

  /// `5-Day Streak`
  String get badgeStreak5Title {
    return Intl.message(
      '5-Day Streak',
      name: 'badgeStreak5Title',
      desc: '',
      args: [],
    );
  }

  /// `Keep your habit flame lit for 5 consecutive days.`
  String get badgeStreak5Desc {
    return Intl.message(
      'Keep your habit flame lit for 5 consecutive days.',
      name: 'badgeStreak5Desc',
      desc: '',
      args: [],
    );
  }

  /// `14-Day Streak`
  String get badgeStreak14Title {
    return Intl.message(
      '14-Day Streak',
      name: 'badgeStreak14Title',
      desc: '',
      args: [],
    );
  }

  /// `Maintain your momentum for 14 consecutive days.`
  String get badgeStreak14Desc {
    return Intl.message(
      'Maintain your momentum for 14 consecutive days.',
      name: 'badgeStreak14Desc',
      desc: '',
      args: [],
    );
  }

  /// `50-Day Streak`
  String get badgeStreak50Title {
    return Intl.message(
      '50-Day Streak',
      name: 'badgeStreak50Title',
      desc: '',
      args: [],
    );
  }

  /// `Reach the singularity with a 50-day streak.`
  String get badgeStreak50Desc {
    return Intl.message(
      'Reach the singularity with a 50-day streak.',
      name: 'badgeStreak50Desc',
      desc: '',
      args: [],
    );
  }

  /// `365-Day Streak`
  String get badgeStreak365Title {
    return Intl.message(
      '365-Day Streak',
      name: 'badgeStreak365Title',
      desc: '',
      args: [],
    );
  }

  /// `Complete an entire orbit of 365 consecutive days.`
  String get badgeStreak365Desc {
    return Intl.message(
      'Complete an entire orbit of 365 consecutive days.',
      name: 'badgeStreak365Desc',
      desc: '',
      args: [],
    );
  }

  /// `Edit Nickname`
  String get profileEditNameTitle {
    return Intl.message(
      'Edit Nickname',
      name: 'profileEditNameTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter your display name or nickname`
  String get profileEditNameHint {
    return Intl.message(
      'Enter your display name or nickname',
      name: 'profileEditNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Edit name`
  String get profileEditNameTooltip {
    return Intl.message(
      'Edit name',
      name: 'profileEditNameTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Name must be 80 characters or fewer`
  String get profileNameTooLong {
    return Intl.message(
      'Name must be 80 characters or fewer',
      name: 'profileNameTooLong',
      desc: '',
      args: [],
    );
  }

  /// `Display name updated`
  String get profileNameUpdated {
    return Intl.message(
      'Display name updated',
      name: 'profileNameUpdated',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get badgesFilterAll {
    return Intl.message('All', name: 'badgesFilterAll', desc: '', args: []);
  }

  /// `+{count} more`
  String badgesMoreCount(int count) {
    return Intl.message(
      '+$count more',
      name: 'badgesMoreCount',
      desc: '',
      args: [count],
    );
  }

  /// `Promoted to {league}!`
  String profileLeaguePromotedTitle(String league) {
    return Intl.message(
      'Promoted to $league!',
      name: 'profileLeaguePromotedTitle',
      desc: '',
      args: [league],
    );
  }

  /// `Your weekly grind pushed you into {league}`
  String profileLeaguePromotedBanner(String league) {
    return Intl.message(
      'Your weekly grind pushed you into $league',
      name: 'profileLeaguePromotedBanner',
      desc: '',
      args: [league],
    );
  }

  /// `Rank Up: #{rank}!`
  String profileRankImprovedTitle(int rank) {
    return Intl.message(
      'Rank Up: #$rank!',
      name: 'profileRankImprovedTitle',
      desc: '',
      args: [rank],
    );
  }

  /// `Climbing the weekly leaderboard`
  String get profileRankImprovedBanner {
    return Intl.message(
      'Climbing the weekly leaderboard',
      name: 'profileRankImprovedBanner',
      desc: '',
      args: [],
    );
  }

  /// `New Best Streak: {days}d!`
  String profileNewBestStreakTitle(int days) {
    return Intl.message(
      'New Best Streak: ${days}d!',
      name: 'profileNewBestStreakTitle',
      desc: '',
      args: [days],
    );
  }

  /// `Personal record broken — keep the flame alive`
  String get profileNewBestStreakBanner {
    return Intl.message(
      'Personal record broken — keep the flame alive',
      name: 'profileNewBestStreakBanner',
      desc: '',
      args: [],
    );
  }

  /// `Customize`
  String get profileCustomizeButton {
    return Intl.message(
      'Customize',
      name: 'profileCustomizeButton',
      desc: '',
      args: [],
    );
  }

  /// `Customize Identity`
  String get profileCustomizeTitle {
    return Intl.message(
      'Customize Identity',
      name: 'profileCustomizeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Motto / Bio`
  String get profileBioLabel {
    return Intl.message(
      'Motto / Bio',
      name: 'profileBioLabel',
      desc: '',
      args: [],
    );
  }

  /// `Share your habit motto (max 80 chars)`
  String get profileBioHint {
    return Intl.message(
      'Share your habit motto (max 80 chars)',
      name: 'profileBioHint',
      desc: '',
      args: [],
    );
  }

  /// `Competitive Titles`
  String get profileTitlesSection {
    return Intl.message(
      'Competitive Titles',
      name: 'profileTitlesSection',
      desc: '',
      args: [],
    );
  }

  /// `Avatar Frames (Unlock by Level)`
  String get profileFramesSection {
    return Intl.message(
      'Avatar Frames (Unlock by Level)',
      name: 'profileFramesSection',
      desc: '',
      args: [],
    );
  }

  /// `Auto (Highest)`
  String get profileFrameAutoLabel {
    return Intl.message(
      'Auto (Highest)',
      name: 'profileFrameAutoLabel',
      desc: '',
      args: [],
    );
  }

  /// `Lv {level}`
  String profileFrameRequiredLevel(int level) {
    return Intl.message(
      'Lv $level',
      name: 'profileFrameRequiredLevel',
      desc: '',
      args: [level],
    );
  }

  /// `Showcase Badges ({count}/3)`
  String profilePinnedBadgesTitle(int count) {
    return Intl.message(
      'Showcase Badges ($count/3)',
      name: 'profilePinnedBadgesTitle',
      desc: '',
      args: [count],
    );
  }

  /// `Pin up to 3 unlocked badges`
  String get profilePinBadgeHint {
    return Intl.message(
      'Pin up to 3 unlocked badges',
      name: 'profilePinBadgeHint',
      desc: '',
      args: [],
    );
  }

  /// `Profile identity updated`
  String get profileCustomizationSaved {
    return Intl.message(
      'Profile identity updated',
      name: 'profileCustomizationSaved',
      desc: '',
      args: [],
    );
  }

  /// `Share profile card`
  String get profileShareCardTooltip {
    return Intl.message(
      'Share profile card',
      name: 'profileShareCardTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Achievement Card`
  String get profileShareCardTitle {
    return Intl.message(
      'Achievement Card',
      name: 'profileShareCardTitle',
      desc: '',
      args: [],
    );
  }

  /// `Copy Summary`
  String get profileShareCopySummary {
    return Intl.message(
      'Copy Summary',
      name: 'profileShareCopySummary',
      desc: '',
      args: [],
    );
  }

  /// `Profile summary copied to clipboard!`
  String get profileShareCopied {
    return Intl.message(
      'Profile summary copied to clipboard!',
      name: 'profileShareCopied',
      desc: '',
      args: [],
    );
  }

  /// `Code: {code}`
  String profileFriendCodeLabel(String code) {
    return Intl.message(
      'Code: $code',
      name: 'profileFriendCodeLabel',
      desc: '',
      args: [code],
    );
  }

  /// `Friend code copied!`
  String get profileFriendCodeCopied {
    return Intl.message(
      'Friend code copied!',
      name: 'profileFriendCodeCopied',
      desc: '',
      args: [],
    );
  }

  /// `Habit Rookie`
  String get titleRookie {
    return Intl.message(
      'Habit Rookie',
      name: 'titleRookie',
      desc: '',
      args: [],
    );
  }

  /// `Unlocked at Level 1`
  String get titleRookieReq {
    return Intl.message(
      'Unlocked at Level 1',
      name: 'titleRookieReq',
      desc: '',
      args: [],
    );
  }

  /// `Habit Builder`
  String get titleHabitBuilder {
    return Intl.message(
      'Habit Builder',
      name: 'titleHabitBuilder',
      desc: '',
      args: [],
    );
  }

  /// `7 active days or Level 2`
  String get titleHabitBuilderReq {
    return Intl.message(
      '7 active days or Level 2',
      name: 'titleHabitBuilderReq',
      desc: '',
      args: [],
    );
  }

  /// `Streak Warrior`
  String get titleStreakWarrior {
    return Intl.message(
      'Streak Warrior',
      name: 'titleStreakWarrior',
      desc: '',
      args: [],
    );
  }

  /// `7-day streak`
  String get titleStreakWarriorReq {
    return Intl.message(
      '7-day streak',
      name: 'titleStreakWarriorReq',
      desc: '',
      args: [],
    );
  }

  /// `Perfectionist`
  String get titlePerfectionist {
    return Intl.message(
      'Perfectionist',
      name: 'titlePerfectionist',
      desc: '',
      args: [],
    );
  }

  /// `5 perfect days`
  String get titlePerfectionistReq {
    return Intl.message(
      '5 perfect days',
      name: 'titlePerfectionistReq',
      desc: '',
      args: [],
    );
  }

  /// `Weekly Titan`
  String get titleWeeklyTitan {
    return Intl.message(
      'Weekly Titan',
      name: 'titleWeeklyTitan',
      desc: '',
      args: [],
    );
  }

  /// `350 Weekly XP (Gold League)`
  String get titleWeeklyTitanReq {
    return Intl.message(
      '350 Weekly XP (Gold League)',
      name: 'titleWeeklyTitanReq',
      desc: '',
      args: [],
    );
  }

  /// `Diamond Elite`
  String get titleDiamondElite {
    return Intl.message(
      'Diamond Elite',
      name: 'titleDiamondElite',
      desc: '',
      args: [],
    );
  }

  /// `Diamond League or Level 10`
  String get titleDiamondEliteReq {
    return Intl.message(
      'Diamond League or Level 10',
      name: 'titleDiamondEliteReq',
      desc: '',
      args: [],
    );
  }

  /// `Century Legend`
  String get titleCenturyLegend {
    return Intl.message(
      'Century Legend',
      name: 'titleCenturyLegend',
      desc: '',
      args: [],
    );
  }

  /// `30-day streak or 2,000 XP`
  String get titleCenturyLegendReq {
    return Intl.message(
      '30-day streak or 2,000 XP',
      name: 'titleCenturyLegendReq',
      desc: '',
      args: [],
    );
  }

  /// `Classic`
  String get frameClassic {
    return Intl.message('Classic', name: 'frameClassic', desc: '', args: []);
  }

  /// `Velvet Bunny`
  String get frameVelvetBunny {
    return Intl.message(
      'Velvet Bunny',
      name: 'frameVelvetBunny',
      desc: '',
      args: [],
    );
  }

  /// `Emerald Aura`
  String get frameEmeraldAura {
    return Intl.message(
      'Emerald Aura',
      name: 'frameEmeraldAura',
      desc: '',
      args: [],
    );
  }

  /// `Solar Flare`
  String get frameSolarFlare {
    return Intl.message(
      'Solar Flare',
      name: 'frameSolarFlare',
      desc: '',
      args: [],
    );
  }

  /// `Royal Cobalt`
  String get frameRoyalCobalt {
    return Intl.message(
      'Royal Cobalt',
      name: 'frameRoyalCobalt',
      desc: '',
      args: [],
    );
  }

  /// `Cosmic Amethyst`
  String get frameCosmicAmethyst {
    return Intl.message(
      'Cosmic Amethyst',
      name: 'frameCosmicAmethyst',
      desc: '',
      args: [],
    );
  }

  /// `Mythic Prism`
  String get frameMythicPrism {
    return Intl.message(
      'Mythic Prism',
      name: 'frameMythicPrism',
      desc: '',
      args: [],
    );
  }

  /// `Weekly League Arena`
  String get leagueArenaTitle {
    return Intl.message(
      'Weekly League Arena',
      name: 'leagueArenaTitle',
      desc: '',
      args: [],
    );
  }

  /// `Ends in {time}`
  String leagueEndsIn(String time) {
    return Intl.message(
      'Ends in $time',
      name: 'leagueEndsIn',
      desc: '',
      args: [time],
    );
  }

  /// `{xp} XP to {league}`
  String leagueXpToNext(int xp, String league) {
    return Intl.message(
      '$xp XP to $league',
      name: 'leagueXpToNext',
      desc: '',
      args: [xp, league],
    );
  }

  /// `Highest league reached!`
  String get leagueMaxReached {
    return Intl.message(
      'Highest league reached!',
      name: 'leagueMaxReached',
      desc: '',
      args: [],
    );
  }

  /// `Need {xp} XP to pass {name} for #{rank}`
  String leagueNextRivalGap(int xp, String name, int rank) {
    return Intl.message(
      'Need $xp XP to pass $name for #$rank',
      name: 'leagueNextRivalGap',
      desc: '',
      args: [xp, name, rank],
    );
  }

  /// `Leading #1! Defend your crown`
  String get leagueLeadingFirst {
    return Intl.message(
      'Leading #1! Defend your crown',
      name: 'leagueLeadingFirst',
      desc: '',
      args: [],
    );
  }

  /// `XP Breakdown`
  String get xpBreakdownTitle {
    return Intl.message(
      'XP Breakdown',
      name: 'xpBreakdownTitle',
      desc: '',
      args: [],
    );
  }

  /// `Base Completions`
  String get xpBreakdownBase {
    return Intl.message(
      'Base Completions',
      name: 'xpBreakdownBase',
      desc: '',
      args: [],
    );
  }

  /// `Perfect Day Bonus`
  String get xpBreakdownPerfect {
    return Intl.message(
      'Perfect Day Bonus',
      name: 'xpBreakdownPerfect',
      desc: '',
      args: [],
    );
  }

  /// `Streak Multiplier ({mult}x)`
  String xpBreakdownStreak(String mult) {
    return Intl.message(
      'Streak Multiplier (${mult}x)',
      name: 'xpBreakdownStreak',
      desc: '',
      args: [mult],
    );
  }

  /// `Weekly Quests`
  String get weeklyQuestsTitle {
    return Intl.message(
      'Weekly Quests',
      name: 'weeklyQuestsTitle',
      desc: '',
      args: [],
    );
  }

  /// `{done} / {total} Done`
  String weeklyQuestsProgress(int done, int total) {
    return Intl.message(
      '$done / $total Done',
      name: 'weeklyQuestsProgress',
      desc: '',
      args: [done, total],
    );
  }

  /// `Weekly Runner`
  String get questWeeklyActiveTitle {
    return Intl.message(
      'Weekly Runner',
      name: 'questWeeklyActiveTitle',
      desc: '',
      args: [],
    );
  }

  /// `Complete habits on 5 days this week`
  String get questWeeklyActiveDesc {
    return Intl.message(
      'Complete habits on 5 days this week',
      name: 'questWeeklyActiveDesc',
      desc: '',
      args: [],
    );
  }

  /// `Weekly Perfection`
  String get questWeeklyPerfectTitle {
    return Intl.message(
      'Weekly Perfection',
      name: 'questWeeklyPerfectTitle',
      desc: '',
      args: [],
    );
  }

  /// `Achieve 2 perfect 100% days this week`
  String get questWeeklyPerfectDesc {
    return Intl.message(
      'Achieve 2 perfect 100% days this week',
      name: 'questWeeklyPerfectDesc',
      desc: '',
      args: [],
    );
  }

  /// `Flame Multiplier`
  String get questWeeklyFlameTitle {
    return Intl.message(
      'Flame Multiplier',
      name: 'questWeeklyFlameTitle',
      desc: '',
      args: [],
    );
  }

  /// `Keep a 7+ day streak for 1.1x+ XP`
  String get questWeeklyFlameDesc {
    return Intl.message(
      'Keep a 7+ day streak for 1.1x+ XP',
      name: 'questWeeklyFlameDesc',
      desc: '',
      args: [],
    );
  }

  /// `Gold Contender`
  String get questWeeklyXpTitle {
    return Intl.message(
      'Gold Contender',
      name: 'questWeeklyXpTitle',
      desc: '',
      args: [],
    );
  }

  /// `Earn 350 XP this week for Gold League`
  String get questWeeklyXpDesc {
    return Intl.message(
      'Earn 350 XP this week for Gold League',
      name: 'questWeeklyXpDesc',
      desc: '',
      args: [],
    );
  }

  /// `My League`
  String get profileTabMyLeague {
    return Intl.message(
      'My League',
      name: 'profileTabMyLeague',
      desc: '',
      args: [],
    );
  }

  /// `Rivals`
  String get profileTabRivals {
    return Intl.message('Rivals', name: 'profileTabRivals', desc: '', args: []);
  }

  /// `Promotion Zone`
  String get leaderboardPromotionZone {
    return Intl.message(
      'Promotion Zone',
      name: 'leaderboardPromotionZone',
      desc: '',
      args: [],
    );
  }

  /// `Top 3`
  String get leaderboardTopThreeBadge {
    return Intl.message(
      'Top 3',
      name: 'leaderboardTopThreeBadge',
      desc: '',
      args: [],
    );
  }

  /// `Add Rival`
  String get rivalsAddButton {
    return Intl.message(
      'Add Rival',
      name: 'rivalsAddButton',
      desc: '',
      args: [],
    );
  }

  /// `Add Rival by Friend Code`
  String get rivalsAddDialogTitle {
    return Intl.message(
      'Add Rival by Friend Code',
      name: 'rivalsAddDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter code (e.g. HT4K9M2P)`
  String get rivalsAddDialogHint {
    return Intl.message(
      'Enter code (e.g. HT4K9M2P)',
      name: 'rivalsAddDialogHint',
      desc: '',
      args: [],
    );
  }

  /// `Rival added!`
  String get rivalsAddedSuccess {
    return Intl.message(
      'Rival added!',
      name: 'rivalsAddedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Remove rival`
  String get rivalsRemoveTooltip {
    return Intl.message(
      'Remove rival',
      name: 'rivalsRemoveTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Add friends with their Friend Code or from the leaderboard to track head-to-head progress.`
  String get rivalsEmptyHint {
    return Intl.message(
      'Add friends with their Friend Code or from the leaderboard to track head-to-head progress.',
      name: 'rivalsEmptyHint',
      desc: '',
      args: [],
    );
  }

  /// `Cheer`
  String get cheerButtonLabel {
    return Intl.message('Cheer', name: 'cheerButtonLabel', desc: '', args: []);
  }

  /// `Cheered`
  String get cheeredTodayLabel {
    return Intl.message(
      'Cheered',
      name: 'cheeredTodayLabel',
      desc: '',
      args: [],
    );
  }

  /// `Cheer sent!`
  String get cheerSentSuccess {
    return Intl.message(
      'Cheer sent!',
      name: 'cheerSentSuccess',
      desc: '',
      args: [],
    );
  }

  /// `{count} Cheers`
  String cheersCountLabel(int count) {
    return Intl.message(
      '$count Cheers',
      name: 'cheersCountLabel',
      desc: '',
      args: [count],
    );
  }

  /// `1v1 Duel`
  String get duelChallengeButton {
    return Intl.message(
      '1v1 Duel',
      name: 'duelChallengeButton',
      desc: '',
      args: [],
    );
  }

  /// `Weekly 1v1 duel challenge sent!`
  String get duelSentSuccess {
    return Intl.message(
      'Weekly 1v1 duel challenge sent!',
      name: 'duelSentSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Weekly 1v1 Duels`
  String get duelsSectionTitle {
    return Intl.message(
      'Weekly 1v1 Duels',
      name: 'duelsSectionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Pending`
  String get duelStatusPending {
    return Intl.message(
      'Pending',
      name: 'duelStatusPending',
      desc: '',
      args: [],
    );
  }

  /// `Active`
  String get duelStatusActive {
    return Intl.message('Active', name: 'duelStatusActive', desc: '', args: []);
  }

  /// `Declined`
  String get duelStatusDeclined {
    return Intl.message(
      'Declined',
      name: 'duelStatusDeclined',
      desc: '',
      args: [],
    );
  }

  /// `Accept`
  String get duelAccept {
    return Intl.message('Accept', name: 'duelAccept', desc: '', args: []);
  }

  /// `Decline`
  String get duelDecline {
    return Intl.message('Decline', name: 'duelDecline', desc: '', args: []);
  }

  /// `Challenged you to a weekly duel!`
  String get duelIncomingInvite {
    return Intl.message(
      'Challenged you to a weekly duel!',
      name: 'duelIncomingInvite',
      desc: '',
      args: [],
    );
  }

  /// `Leading by {xp} XP`
  String duelLeadingStatus(int xp) {
    return Intl.message(
      'Leading by $xp XP',
      name: 'duelLeadingStatus',
      desc: '',
      args: [xp],
    );
  }

  /// `Behind by {xp} XP`
  String duelTrailingStatus(int xp) {
    return Intl.message(
      'Behind by $xp XP',
      name: 'duelTrailingStatus',
      desc: '',
      args: [xp],
    );
  }

  /// `Tied!`
  String get duelTiedStatus {
    return Intl.message('Tied!', name: 'duelTiedStatus', desc: '', args: []);
  }

  /// `You`
  String get competitorCompareYou {
    return Intl.message(
      'You',
      name: 'competitorCompareYou',
      desc: '',
      args: [],
    );
  }

  /// `Account Privacy`
  String get profilePrivacyTitle {
    return Intl.message(
      'Account Privacy',
      name: 'profilePrivacyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Private Account`
  String get profilePrivateAccount {
    return Intl.message(
      'Private Account',
      name: 'profilePrivateAccount',
      desc: '',
      args: [],
    );
  }

  /// `Public Account`
  String get profilePublicAccount {
    return Intl.message(
      'Public Account',
      name: 'profilePublicAccount',
      desc: '',
      args: [],
    );
  }

  /// `Only accepted friends can see your progress and streak.`
  String get profilePrivateAccountDesc {
    return Intl.message(
      'Only accepted friends can see your progress and streak.',
      name: 'profilePrivateAccountDesc',
      desc: '',
      args: [],
    );
  }

  /// `Everyone can view your rank and progress on the leaderboard.`
  String get profilePublicAccountDesc {
    return Intl.message(
      'Everyone can view your rank and progress on the leaderboard.',
      name: 'profilePublicAccountDesc',
      desc: '',
      args: [],
    );
  }

  /// `This account is private. Become rivals to see full progress!`
  String get profilePrivateNotice {
    return Intl.message(
      'This account is private. Become rivals to see full progress!',
      name: 'profilePrivateNotice',
      desc: '',
      args: [],
    );
  }

  /// `Private`
  String get profilePrivateBadge {
    return Intl.message(
      'Private',
      name: 'profilePrivateBadge',
      desc: '',
      args: [],
    );
  }

  /// `Friend Requests`
  String get friendRequestsTitle {
    return Intl.message(
      'Friend Requests',
      name: 'friendRequestsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Incoming`
  String get friendRequestsIncomingTab {
    return Intl.message(
      'Incoming',
      name: 'friendRequestsIncomingTab',
      desc: '',
      args: [],
    );
  }

  /// `Sent`
  String get friendRequestsOutgoingTab {
    return Intl.message(
      'Sent',
      name: 'friendRequestsOutgoingTab',
      desc: '',
      args: [],
    );
  }

  /// `No pending friend requests`
  String get friendRequestsEmpty {
    return Intl.message(
      'No pending friend requests',
      name: 'friendRequestsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Accept`
  String get friendRequestAccept {
    return Intl.message(
      'Accept',
      name: 'friendRequestAccept',
      desc: '',
      args: [],
    );
  }

  /// `Decline`
  String get friendRequestDecline {
    return Intl.message(
      'Decline',
      name: 'friendRequestDecline',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get friendRequestCancel {
    return Intl.message(
      'Cancel',
      name: 'friendRequestCancel',
      desc: '',
      args: [],
    );
  }

  /// `Friend request sent!`
  String get friendRequestSentSuccess {
    return Intl.message(
      'Friend request sent!',
      name: 'friendRequestSentSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Friend request accepted!`
  String get friendRequestAcceptedSuccess {
    return Intl.message(
      'Friend request accepted!',
      name: 'friendRequestAcceptedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Friend request declined`
  String get friendRequestDeclinedSuccess {
    return Intl.message(
      'Friend request declined',
      name: 'friendRequestDeclinedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Requests`
  String get friendRequestsButtonLabel {
    return Intl.message(
      'Requests',
      name: 'friendRequestsButtonLabel',
      desc: '',
      args: [],
    );
  }

  /// `Send Friend Request`
  String get friendRequestSend {
    return Intl.message(
      'Send Friend Request',
      name: 'friendRequestSend',
      desc: '',
      args: [],
    );
  }

  /// `Pending`
  String get friendRequestPendingBadge {
    return Intl.message(
      'Pending',
      name: 'friendRequestPendingBadge',
      desc: '',
      args: [],
    );
  }

  /// `Private Account`
  String get profilePrivacyPrivate {
    return Intl.message(
      'Private Account',
      name: 'profilePrivacyPrivate',
      desc: '',
      args: [],
    );
  }

  /// `Friends`
  String get friendsTabTitle {
    return Intl.message('Friends', name: 'friendsTabTitle', desc: '', args: []);
  }

  /// `Friends & Requests`
  String get friendsAndRequestsTitle {
    return Intl.message(
      'Friends & Requests',
      name: 'friendsAndRequestsTitle',
      desc: '',
      args: [],
    );
  }

  /// `No friends added yet`
  String get friendsEmpty {
    return Intl.message(
      'No friends added yet',
      name: 'friendsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Add friends using their Friend Code or from the leaderboard to compete together!`
  String get friendsEmptyDesc {
    return Intl.message(
      'Add friends using their Friend Code or from the leaderboard to compete together!',
      name: 'friendsEmptyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Unfriend`
  String get unfriendButton {
    return Intl.message('Unfriend', name: 'unfriendButton', desc: '', args: []);
  }

  /// `Remove Friend`
  String get unfriendConfirmTitle {
    return Intl.message(
      'Remove Friend',
      name: 'unfriendConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to unfriend {name}? You won't be able to see their progress if their account is private.`
  String unfriendConfirmMessage(String name) {
    return Intl.message(
      'Are you sure you want to unfriend $name? You won\'t be able to see their progress if their account is private.',
      name: 'unfriendConfirmMessage',
      desc: '',
      args: [name],
    );
  }

  /// `Friend removed successfully`
  String get unfriendSuccess {
    return Intl.message(
      'Friend removed successfully',
      name: 'unfriendSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Overview`
  String get profileOverviewTab {
    return Intl.message(
      'Overview',
      name: 'profileOverviewTab',
      desc: '',
      args: [],
    );
  }

  /// `Competition`
  String get profileCompetitionTab {
    return Intl.message(
      'Competition',
      name: 'profileCompetitionTab',
      desc: '',
      args: [],
    );
  }

  /// `{me} vs {opponent}`
  String competitorVersus(String me, String opponent) {
    return Intl.message(
      '$me vs $opponent',
      name: 'competitorVersus',
      desc: '',
      args: [me, opponent],
    );
  }

  /// `No unlocked badges yet. Keep going!`
  String get badgesEmptyUnlocked {
    return Intl.message(
      'No unlocked badges yet. Keep going!',
      name: 'badgesEmptyUnlocked',
      desc: '',
      args: [],
    );
  }

  /// `Amazing! You unlocked all badges.`
  String get badgesEmptyLocked {
    return Intl.message(
      'Amazing! You unlocked all badges.',
      name: 'badgesEmptyLocked',
      desc: '',
      args: [],
    );
  }

  /// `Unlock requirement: {requirement}`
  String profileLockedItemHint(String requirement) {
    return Intl.message(
      'Unlock requirement: $requirement',
      name: 'profileLockedItemHint',
      desc: '',
      args: [requirement],
    );
  }

  /// `Sign in to sync your profile and control visibility. You can still view public profiles on the leaderboard.`
  String get profileGuestPrivacyNote {
    return Intl.message(
      'Sign in to sync your profile and control visibility. You can still view public profiles on the leaderboard.',
      name: 'profileGuestPrivacyNote',
      desc: '',
      args: [],
    );
  }

  /// `🏆 {name} — {title}\n🎖️ {league} • {level}\n⚡ {weeklyXp} Weekly XP | {totalXp} Total XP\n🔥 Streak: {currentStreak}d (Best: {bestStreak}d)`
  String profileShareSummaryText(
    String name,
    String title,
    String league,
    String level,
    int weeklyXp,
    int totalXp,
    int currentStreak,
    int bestStreak,
  ) {
    return Intl.message(
      '🏆 $name — $title\n🎖️ $league • $level\n⚡ $weeklyXp Weekly XP | $totalXp Total XP\n🔥 Streak: ${currentStreak}d (Best: ${bestStreak}d)',
      name: 'profileShareSummaryText',
      desc: '',
      args: [
        name,
        title,
        league,
        level,
        weeklyXp,
        totalXp,
        currentStreak,
        bestStreak,
      ],
    );
  }

  /// `\n🤝 Add me with Friend Code: {code}`
  String profileShareSummaryFriendLine(String code) {
    return Intl.message(
      '\n🤝 Add me with Friend Code: $code',
      name: 'profileShareSummaryFriendLine',
      desc: '',
      args: [code],
    );
  }

  /// `Leaderboard`
  String get leagueViewLeaderboardHint {
    return Intl.message(
      'Leaderboard',
      name: 'leagueViewLeaderboardHint',
      desc: '',
      args: [],
    );
  }

  /// `Ignition Spark`
  String get frameIgniteSpark {
    return Intl.message(
      'Ignition Spark',
      name: 'frameIgniteSpark',
      desc: '',
      args: [],
    );
  }

  /// `Momentum Surge`
  String get frameMomentumSurge {
    return Intl.message(
      'Momentum Surge',
      name: 'frameMomentumSurge',
      desc: '',
      args: [],
    );
  }

  /// `Shield of Resolve`
  String get frameShieldOfResolve {
    return Intl.message(
      'Shield of Resolve',
      name: 'frameShieldOfResolve',
      desc: '',
      args: [],
    );
  }

  /// `Routine Clockwork`
  String get frameRoutineClockwork {
    return Intl.message(
      'Routine Clockwork',
      name: 'frameRoutineClockwork',
      desc: '',
      args: [],
    );
  }

  /// `Focus Prism`
  String get frameFocusPrism {
    return Intl.message(
      'Focus Prism',
      name: 'frameFocusPrism',
      desc: '',
      args: [],
    );
  }

  /// `Mastery Seals`
  String get frameMasterySeals {
    return Intl.message(
      'Mastery Seals',
      name: 'frameMasterySeals',
      desc: '',
      args: [],
    );
  }

  /// `Willpower Blades`
  String get frameWillpowerBlades {
    return Intl.message(
      'Willpower Blades',
      name: 'frameWillpowerBlades',
      desc: '',
      args: [],
    );
  }

  /// `Apex Horizon`
  String get frameApexHorizon {
    return Intl.message(
      'Apex Horizon',
      name: 'frameApexHorizon',
      desc: '',
      args: [],
    );
  }

  /// `Legend's Crest`
  String get frameLegendCrest {
    return Intl.message(
      'Legend\'s Crest',
      name: 'frameLegendCrest',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get profileFramesFilterAll {
    return Intl.message(
      'All',
      name: 'profileFramesFilterAll',
      desc: '',
      args: [],
    );
  }

  /// `By Level`
  String get profileFramesFilterLevel {
    return Intl.message(
      'By Level',
      name: 'profileFramesFilterLevel',
      desc: '',
      args: [],
    );
  }

  /// `Achievements`
  String get profileFramesFilterAchievements {
    return Intl.message(
      'Achievements',
      name: 'profileFramesFilterAchievements',
      desc: '',
      args: [],
    );
  }

  /// `Badge: {badge}`
  String profileFrameRequiredBadge(String badge) {
    return Intl.message(
      'Badge: $badge',
      name: 'profileFrameRequiredBadge',
      desc: '',
      args: [badge],
    );
  }

  /// `Complete {count} Weekly Quests`
  String profileFrameRequiredQuests(int count) {
    return Intl.message(
      'Complete $count Weekly Quests',
      name: 'profileFrameRequiredQuests',
      desc: '',
      args: [count],
    );
  }

  /// `Social Beacon`
  String get titleSocialBeacon {
    return Intl.message(
      'Social Beacon',
      name: 'titleSocialBeacon',
      desc: '',
      args: [],
    );
  }

  /// `5+ Cheers or Platinum League`
  String get titleSocialBeaconReq {
    return Intl.message(
      '5+ Cheers or Platinum League',
      name: 'titleSocialBeaconReq',
      desc: '',
      args: [],
    );
  }

  /// `Active Centurion`
  String get titleActiveCenturion {
    return Intl.message(
      'Active Centurion',
      name: 'titleActiveCenturion',
      desc: '',
      args: [],
    );
  }

  /// `100 total active days`
  String get titleActiveCenturionReq {
    return Intl.message(
      '100 total active days',
      name: 'titleActiveCenturionReq',
      desc: '',
      args: [],
    );
  }

  /// `Perfect Sovereign`
  String get titlePerfectSovereign {
    return Intl.message(
      'Perfect Sovereign',
      name: 'titlePerfectSovereign',
      desc: '',
      args: [],
    );
  }

  /// `30 perfect 100% days`
  String get titlePerfectSovereignReq {
    return Intl.message(
      '30 perfect 100% days',
      name: 'titlePerfectSovereignReq',
      desc: '',
      args: [],
    );
  }

  /// `XP Titan`
  String get titleXpTitan {
    return Intl.message('XP Titan', name: 'titleXpTitan', desc: '', args: []);
  }

  /// `5,000 Total XP`
  String get titleXpTitanReq {
    return Intl.message(
      '5,000 Total XP',
      name: 'titleXpTitanReq',
      desc: '',
      args: [],
    );
  }

  /// `The Unbreakable`
  String get titleUnbreakable {
    return Intl.message(
      'The Unbreakable',
      name: 'titleUnbreakable',
      desc: '',
      args: [],
    );
  }

  /// `100-day streak or 10,000 XP`
  String get titleUnbreakableReq {
    return Intl.message(
      '100-day streak or 10,000 XP',
      name: 'titleUnbreakableReq',
      desc: '',
      args: [],
    );
  }

  /// `Fortnight Master`
  String get badgePerfect14Title {
    return Intl.message(
      'Fortnight Master',
      name: 'badgePerfect14Title',
      desc: '',
      args: [],
    );
  }

  /// `Achieve 14 perfect 100% completion days.`
  String get badgePerfect14Desc {
    return Intl.message(
      'Achieve 14 perfect 100% completion days.',
      name: 'badgePerfect14Desc',
      desc: '',
      args: [],
    );
  }

  /// `Month of Perfection`
  String get badgePerfect30Title {
    return Intl.message(
      'Month of Perfection',
      name: 'badgePerfect30Title',
      desc: '',
      args: [],
    );
  }

  /// `Achieve 30 perfect 100% completion days.`
  String get badgePerfect30Desc {
    return Intl.message(
      'Achieve 30 perfect 100% completion days.',
      name: 'badgePerfect30Desc',
      desc: '',
      args: [],
    );
  }

  /// `Monthly Pillar`
  String get badgeActive30Title {
    return Intl.message(
      'Monthly Pillar',
      name: 'badgeActive30Title',
      desc: '',
      args: [],
    );
  }

  /// `Stay active across 30 different days.`
  String get badgeActive30Desc {
    return Intl.message(
      'Stay active across 30 different days.',
      name: 'badgeActive30Desc',
      desc: '',
      args: [],
    );
  }

  /// `Centurion of Habits`
  String get badgeActive100Title {
    return Intl.message(
      'Centurion of Habits',
      name: 'badgeActive100Title',
      desc: '',
      args: [],
    );
  }

  /// `Stay active across 100 different days.`
  String get badgeActive100Desc {
    return Intl.message(
      'Stay active across 100 different days.',
      name: 'badgeActive100Desc',
      desc: '',
      args: [],
    );
  }

  /// `Platinum Vanguard`
  String get badgePlatinumTierTitle {
    return Intl.message(
      'Platinum Vanguard',
      name: 'badgePlatinumTierTitle',
      desc: '',
      args: [],
    );
  }

  /// `Earn 600 XP in a single week to reach Platinum League.`
  String get badgePlatinumTierDesc {
    return Intl.message(
      'Earn 600 XP in a single week to reach Platinum League.',
      name: 'badgePlatinumTierDesc',
      desc: '',
      args: [],
    );
  }

  /// `Diamond Sovereign`
  String get badgeDiamondTierTitle {
    return Intl.message(
      'Diamond Sovereign',
      name: 'badgeDiamondTierTitle',
      desc: '',
      args: [],
    );
  }

  /// `Earn 1,000 XP in a single week to reach Diamond League.`
  String get badgeDiamondTierDesc {
    return Intl.message(
      'Earn 1,000 XP in a single week to reach Diamond League.',
      name: 'badgeDiamondTierDesc',
      desc: '',
      args: [],
    );
  }

  /// `Community Spark`
  String get badgeSocialBeaconTitle {
    return Intl.message(
      'Community Spark',
      name: 'badgeSocialBeaconTitle',
      desc: '',
      args: [],
    );
  }

  /// `Receive 5 cheers from friends and rivals.`
  String get badgeSocialBeaconDesc {
    return Intl.message(
      'Receive 5 cheers from friends and rivals.',
      name: 'badgeSocialBeaconDesc',
      desc: '',
      args: [],
    );
  }

  /// `XP Titan`
  String get badgeXpTitanTitle {
    return Intl.message(
      'XP Titan',
      name: 'badgeXpTitanTitle',
      desc: '',
      args: [],
    );
  }

  /// `Accumulate 5,000 Total XP across your journey.`
  String get badgeXpTitanDesc {
    return Intl.message(
      'Accumulate 5,000 Total XP across your journey.',
      name: 'badgeXpTitanDesc',
      desc: '',
      args: [],
    );
  }

  /// `Immortal Discipline`
  String get badgeXpImmortalTitle {
    return Intl.message(
      'Immortal Discipline',
      name: 'badgeXpImmortalTitle',
      desc: '',
      args: [],
    );
  }

  /// `Accumulate 10,000 Total XP across your journey.`
  String get badgeXpImmortalDesc {
    return Intl.message(
      'Accumulate 10,000 Total XP across your journey.',
      name: 'badgeXpImmortalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Flawless Focus`
  String get questWeeklyPerfect4Title {
    return Intl.message(
      'Flawless Focus',
      name: 'questWeeklyPerfect4Title',
      desc: '',
      args: [],
    );
  }

  /// `Achieve 4 perfect 100% days this week`
  String get questWeeklyPerfect4Desc {
    return Intl.message(
      'Achieve 4 perfect 100% days this week',
      name: 'questWeeklyPerfect4Desc',
      desc: '',
      args: [],
    );
  }

  /// `Platinum Surge`
  String get questWeeklyXp600Title {
    return Intl.message(
      'Platinum Surge',
      name: 'questWeeklyXp600Title',
      desc: '',
      args: [],
    );
  }

  /// `Earn 600 XP this week for Platinum League`
  String get questWeeklyXp600Desc {
    return Intl.message(
      'Earn 600 XP this week for Platinum League',
      name: 'questWeeklyXp600Desc',
      desc: '',
      args: [],
    );
  }

  /// `Complete all 6 quests to unlock the Routine Clockwork frame!`
  String get weeklyQuestsAllRewardHint {
    return Intl.message(
      'Complete all 6 quests to unlock the Routine Clockwork frame!',
      name: 'weeklyQuestsAllRewardHint',
      desc: '',
      args: [],
    );
  }

  /// `+{xp} XP`
  String questRewardXpLabel(int xp) {
    return Intl.message(
      '+$xp XP',
      name: 'questRewardXpLabel',
      desc: '',
      args: [xp],
    );
  }

  /// `Completion Reward`
  String get badgeRewardTitle {
    return Intl.message(
      'Completion Reward',
      name: 'badgeRewardTitle',
      desc: '',
      args: [],
    );
  }

  /// `Unlocks Frame: {frame}`
  String badgeRewardFrameLabel(String frame) {
    return Intl.message(
      'Unlocks Frame: $frame',
      name: 'badgeRewardFrameLabel',
      desc: '',
      args: [frame],
    );
  }

  /// `Achievements Bonus`
  String get xpBreakdownAchievements {
    return Intl.message(
      'Achievements Bonus',
      name: 'xpBreakdownAchievements',
      desc: '',
      args: [],
    );
  }

  /// `New Frame Unlocked!`
  String get profileFrameUnlockedTitle {
    return Intl.message(
      'New Frame Unlocked!',
      name: 'profileFrameUnlockedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Unlocked {frame} frame — tap to customize!`
  String profileFrameUnlockedBanner(String frame) {
    return Intl.message(
      'Unlocked $frame frame — tap to customize!',
      name: 'profileFrameUnlockedBanner',
      desc: '',
      args: [frame],
    );
  }

  /// `Arena Trophies`
  String get arenaMyTrophiesTitle {
    return Intl.message(
      'Arena Trophies',
      name: 'arenaMyTrophiesTitle',
      desc: '',
      args: [],
    );
  }

  /// `{unlocked}/{total} Frames`
  String arenaFramesCount(int unlocked, int total) {
    return Intl.message(
      '$unlocked/$total Frames',
      name: 'arenaFramesCount',
      desc: '',
      args: [unlocked, total],
    );
  }

  /// `Weekly Rank`
  String get arenaWeeklyRankLabel {
    return Intl.message(
      'Weekly Rank',
      name: 'arenaWeeklyRankLabel',
      desc: '',
      args: [],
    );
  }

  /// `Next Competitive Goal`
  String get arenaNextGoalTitle {
    return Intl.message(
      'Next Competitive Goal',
      name: 'arenaNextGoalTitle',
      desc: '',
      args: [],
    );
  }

  /// `Next Trophy: {badge}`
  String arenaNextBadgeLabel(String badge) {
    return Intl.message(
      'Next Trophy: $badge',
      name: 'arenaNextBadgeLabel',
      desc: '',
      args: [badge],
    );
  }

  /// `All trophies unlocked — true legend!`
  String get arenaAllBadgesUnlocked {
    return Intl.message(
      'All trophies unlocked — true legend!',
      name: 'arenaAllBadgesUnlocked',
      desc: '',
      args: [],
    );
  }

  /// `{mult}x Streak Boost Active`
  String arenaStreakBoostActive(String mult) {
    return Intl.message(
      '${mult}x Streak Boost Active',
      name: 'arenaStreakBoostActive',
      desc: '',
      args: [mult],
    );
  }

  /// `Challenge a Rival 1v1`
  String get arenaDuelPromptTitle {
    return Intl.message(
      'Challenge a Rival 1v1',
      name: 'arenaDuelPromptTitle',
      desc: '',
      args: [],
    );
  }

  /// `Start a weekly XP duel to spark competition and climb faster.`
  String get arenaDuelPromptDesc {
    return Intl.message(
      'Start a weekly XP duel to spark competition and climb faster.',
      name: 'arenaDuelPromptDesc',
      desc: '',
      args: [],
    );
  }

  /// `Challenge {name}`
  String arenaChallengePlayer(String name) {
    return Intl.message(
      'Challenge $name',
      name: 'arenaChallengePlayer',
      desc: '',
      args: [name],
    );
  }

  /// `+{steps} vs last week`
  String arenaRankDeltaUp(int steps) {
    return Intl.message(
      '+$steps vs last week',
      name: 'arenaRankDeltaUp',
      desc: '',
      args: [steps],
    );
  }

  /// `New Friend Request`
  String get friendRequestNotifTitle {
    return Intl.message(
      'New Friend Request',
      name: 'friendRequestNotifTitle',
      desc: '',
      args: [],
    );
  }

  /// `{name} sent you a friend request`
  String friendRequestNotifBody(String name) {
    return Intl.message(
      '$name sent you a friend request',
      name: 'friendRequestNotifBody',
      desc: '',
      args: [name],
    );
  }

  /// `View`
  String get friendRequestNotifViewAction {
    return Intl.message(
      'View',
      name: 'friendRequestNotifViewAction',
      desc: '',
      args: [],
    );
  }

  /// `New 1v1 Duel!`
  String get duelInviteNotifTitle {
    return Intl.message(
      'New 1v1 Duel!',
      name: 'duelInviteNotifTitle',
      desc: '',
      args: [],
    );
  }

  /// `{name} challenged you to a weekly duel`
  String duelInviteNotifBody(String name) {
    return Intl.message(
      '$name challenged you to a weekly duel',
      name: 'duelInviteNotifBody',
      desc: '',
      args: [name],
    );
  }

  /// `Duel Accepted!`
  String get duelAcceptedNotifTitle {
    return Intl.message(
      'Duel Accepted!',
      name: 'duelAcceptedNotifTitle',
      desc: '',
      args: [],
    );
  }

  /// `{name} accepted your weekly duel!`
  String duelAcceptedNotifBody(String name) {
    return Intl.message(
      '$name accepted your weekly duel!',
      name: 'duelAcceptedNotifBody',
      desc: '',
      args: [name],
    );
  }

  /// `Duel Declined`
  String get duelDeclinedNotifTitle {
    return Intl.message(
      'Duel Declined',
      name: 'duelDeclinedNotifTitle',
      desc: '',
      args: [],
    );
  }

  /// `{name} declined your weekly duel`
  String duelDeclinedNotifBody(String name) {
    return Intl.message(
      '$name declined your weekly duel',
      name: 'duelDeclinedNotifBody',
      desc: '',
      args: [name],
    );
  }

  /// `{name} Took the Lead!`
  String duelOvertakenNotifTitle(String name) {
    return Intl.message(
      '$name Took the Lead!',
      name: 'duelOvertakenNotifTitle',
      desc: '',
      args: [name],
    );
  }

  /// `Ahead by {xp} XP — reclaim your lead!`
  String duelOvertakenNotifBody(int xp) {
    return Intl.message(
      'Ahead by $xp XP — reclaim your lead!',
      name: 'duelOvertakenNotifBody',
      desc: '',
      args: [xp],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
