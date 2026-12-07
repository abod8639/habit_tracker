import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';
import 'package:habit_tracker/features/profile/domain/entities/badge_entity.dart';
import 'package:habit_tracker/features/profile/domain/entities/league_tier.dart';
import 'package:habit_tracker/features/profile/domain/entities/user_profile_entity.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/customization/customization_frames_section.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/customization/frames_treasure_gallery_sheet.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/profile_customization_sheet.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

UserProfileEntity _buildTestProfile({int level = 6}) {
  return UserProfileEntity(
    uid: 'u1',
    displayName: 'Dexter',
    totalXp: 1200,
    weeklyXp: 300,
    level: level,
    xpIntoCurrentLevel: 50,
    xpNeededForNextLevel: 200,
    currentStreak: 7,
    bestStreak: 10,
    totalHabitsCount: 5,
    completedTodayCount: 3,
    totalActiveDays: 14,
    perfectDaysCount: 4,
    league: LeagueTier.gold,
    badges: const [
      BadgeEntity(
        id: 'streak_3',
        category: BadgeCategory.streak,
        rarity: BadgeRarity.common,
        targetValue: 3,
        currentValue: 3,
        isUnlocked: true,
      ),
      BadgeEntity(
        id: 'streak_100',
        category: BadgeCategory.streak,
        rarity: BadgeRarity.legendary,
        targetValue: 100,
        currentValue: 10,
        isUnlocked: false,
      ),
    ],
    isGuest: false,
  );
}

Widget _wrapWithApp({
  required Widget child,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
}) {
  return MaterialApp(
    locale: locale,
    theme: ThemeUtils.buildThemeData(
      forceDark: false,
      colors: const {},
      isDarkTheme: false,
    ),
    darkTheme: ThemeUtils.buildThemeData(
      forceDark: false,
      colors: const {},
      isDarkTheme: true,
    ),
    themeMode: themeMode,
    localizationsDelegates: [
      S.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets(
    'FramesTreasureGallerySheet renders rarity vaults, supports filtering, and opens inspect dialog for locked frames',
    (tester) async {
      final profile = _buildTestProfile(level: 6);
      String? selectedFrame;
      String? lockedRequirement;

      await tester.pumpWidget(
        _wrapWithApp(
          locale: const Locale('ar'),
          themeMode: ThemeMode.dark,
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => FramesTreasureGallerySheet.show(
                context,
                profile: profile,
                initialSelectedId: null,
                onSelectFrame: (id) => selectedFrame = id,
                onLockedTap: (req) => lockedRequirement = req,
              ),
              child: const Text('OpenVault'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OpenVault'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Verify Legendary rarity tier renders in Arabic.
      expect(find.text('أسطوري'), findsWidgets);

      // Verify Auto (Highest) banner is visible at top.
      expect(find.text('تلقائي (الأعلى)'), findsOneWidget);

      // Scroll down until Epic tier ('الجمشت الكوني') is visible.
      final listFinder = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
        find.text('الجمشت الكوني'),
        220,
        scrollable: listFinder,
      );
      expect(find.text('ملحمي'), findsWidgets);

      // Scroll back up to Legendary frame ('mythic_prism' -> المنشور الأسطوري) and tap it.
      await tester.scrollUntilVisible(
        find.text('المنشور الأسطوري'),
        -220,
        scrollable: listFinder,
      );
      await tester.tap(find.text('المنشور الأسطوري'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(lockedRequirement, isNotNull);
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('مغلق'), findsOneWidget);

      // Close inspect dialog.
      await tester.tap(find.text('إغلاق'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Switch filter to "By Level" (بالمستوى) and select an unlocked frame.
      await tester.tap(find.text('بالمستوى'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // Auto banner hides when filter != All.
      expect(find.text('تلقائي (الأعلى)'), findsNothing);

      // Scroll down to Common unlocked frame and select it.
      await tester.scrollUntilVisible(
        find.text('كلاسيكي'),
        250,
        scrollable: listFinder,
      );
      await tester.ensureVisible(find.text('كلاسيكي'));
      await tester.pump();
      await tester.tap(find.text('كلاسيكي'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(selectedFrame, 'classic');
    },
  );

  testWidgets(
    'CustomizationFramesSection opens FramesTreasureGallerySheet when View All is tapped',
    (tester) async {
      final profile = _buildTestProfile(level: 5);

      await tester.pumpWidget(
        _wrapWithApp(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: CustomizationFramesSection(
              profile: profile,
              selectedFrameId: null,
              filterIndex: 0,
              onFilterChanged: (_) {},
              onSelectFrame: (_) {},
              onLockedTap: (_) {},
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.tap(find.text('View all'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(FramesTreasureGallerySheet), findsOneWidget);
      expect(find.text('Legendary'), findsWidgets);
    },
  );

  testWidgets(
    'ProfileCustomizationSheet renders live Identity Studio preview and elevated sections',
    (tester) async {
      final profile = _buildTestProfile(level: 5);
      String? savedName;
      String? savedBio;
      String? savedFrame;

      await tester.pumpWidget(
        _wrapWithApp(
          locale: const Locale('ar'),
          themeMode: ThemeMode.dark,
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ProfileCustomizationSheet.show(
                context,
                profile: profile,
                onSave: ({
                  String? displayName,
                  String? bio,
                  String? equippedTitleId,
                  String? equippedFrameId,
                  bool resetFrameToAuto = false,
                  List<String>? pinnedBadgeIds,
                  bool? isPrivate,
                }) async {
                  savedName = displayName;
                  savedBio = bio;
                  savedFrame = equippedFrameId;
                  return true;
                },
              ),
              child: const Text('OpenStudio'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OpenStudio'));
      await tester.pumpAndSettle();

      // Live preview shows initial name and Auto label + vault counts
      expect(find.text('Dexter'), findsWidgets);
      expect(find.text('تلقائي (الأعلى)'), findsOneWidget);

      // Typing bio updates the live Identity Studio preview immediately
      await tester.enterText(find.byType(TextField).last, 'الاستمرار سر القوة');
      await tester.pump();
      expect(find.text('الاستمرار سر القوة'), findsWidgets);

      // Update nickname and save
      await tester.enterText(find.byType(TextField).first, 'بطل العادات');
      await tester.pump();
      expect(find.text('بطل العادات'), findsWidgets);

      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      expect(savedName, 'بطل العادات');
      expect(savedBio, 'الاستمرار سر القوة');
      expect(savedFrame, isNull);
    },
  );
}
