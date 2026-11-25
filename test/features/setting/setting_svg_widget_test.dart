import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/components/app_confirmation_dialog.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_input.dart';
import 'package:habit_tracker/features/setting/presentation/providers/lang_providers.dart';
import 'package:habit_tracker/features/setting/presentation/providers/setting_providers.dart';
import 'package:habit_tracker/features/setting/presentation/widget/about_section.dart';
import 'package:habit_tracker/features/setting/presentation/widget/ai_api_key_dialog.dart';
import 'package:habit_tracker/features/setting/presentation/widget/ai_model_selection_dialog.dart';
import 'package:habit_tracker/features/setting/presentation/widget/ai_section.dart';
import 'package:habit_tracker/features/setting/presentation/widget/appearance_section.dart';
import 'package:habit_tracker/features/setting/presentation/widget/data_section.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

class _FakeLangNotifier extends LangNotifier {
  @override
  LangState build() => const LangState(
        languageCode: 'en',
        effectiveLocale: Locale('en'),
      );
}

class _FakeAiSettingsNotifier extends AiSettingsNotifier {
  @override
  AiSettingsState build() => const AiSettingsState(
        customApiKey: 'AIzaSyTest123456',
        isCustom: true,
        apiKeyStatus: ApiKeyStatus.valid,
        selectedModel: 'gemini-3.8-flash',
      );
}

Widget _wrapWithApp(Widget child) {
  return ProviderScope(
    overrides: [
      langNotifierProvider.overrideWith(_FakeLangNotifier.new),
      aiSettingsNotifierProvider.overrideWith(_FakeAiSettingsNotifier.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        S.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  setUpAll(() async {
    await S.load(const Locale('en'));
  });

  testWidgets(
      'Settings sections (Appearance, AI, About, Data) render SVGs without Material Icons',
      (tester) async {
    final controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 100),
    )..value = 1.0;

    await tester.pumpWidget(
      _wrapWithApp(
        Column(
          children: [
            AppearanceSection(animationController: controller),
            AiSection(animationController: controller),
            AboutSection(animationController: controller),
            DataSection(animationController: controller),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsWidgets);
    expect(find.byType(Icon), findsNothing);
    controller.dispose();
  });

  testWidgets('AiApiKeyDialog renders all icons as SVGs without Material Icons',
      (tester) async {
    await tester.pumpWidget(_wrapWithApp(const AiApiKeyDialog()));
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsWidgets);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets(
      'AiModelSelectionDialog renders all icons as SVGs without Material Icons',
      (tester) async {
    await tester.pumpWidget(_wrapWithApp(const AiModelSelectionDialog()));
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsWidgets);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets(
      'AppConfirmationDialog, NeumorphicButton, and NeumorphicInput support SVG paths',
      (tester) async {
    await tester.pumpWidget(
      _wrapWithApp(
        Column(
          children: [
            NeumorphicButton(
              text: 'Save',
              svgPath: 'assets/svg/habitstats/stat_check.svg',
              onPressed: () {},
            ),
            const NeumorphicInput(
              prefixSvgPath: 'assets/svg/setting/setting_code.svg',
              hintText: 'Model',
            ),
            const AppConfirmationDialog(
              title: 'Delete',
              message: 'Confirm?',
              svgPath: 'assets/svg/setting/setting_delete_forever.svg',
              isDestructive: true,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Button (1) + Input prefix (1) + Dialog badge (1) + 2 Dialog buttons (2) = 5 SVGs
    expect(find.byType(SvgPicture), findsNWidgets(5));
    expect(find.byType(Icon), findsNothing);
  });
}
