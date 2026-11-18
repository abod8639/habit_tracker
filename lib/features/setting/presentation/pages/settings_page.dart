import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/components/my_app_bar.dart';
import 'package:habit_tracker/core/utils/keyboard_shortcuts.dart';
import 'package:habit_tracker/features/setting/presentation/widget/about_section.dart';
import 'package:habit_tracker/features/setting/presentation/widget/account_section.dart';
import 'package:habit_tracker/features/setting/presentation/widget/ai_section.dart';
import 'package:habit_tracker/features/setting/presentation/widget/app_update_tile.dart';
import 'package:habit_tracker/features/setting/presentation/widget/appearance_section.dart';
import 'package:habit_tracker/features/setting/presentation/widget/data_section.dart';
import 'package:habit_tracker/features/setting/presentation/widget/logout_tile.dart';
import 'package:habit_tracker/features/setting/presentation/widget/notifications_section.dart';
import 'package:habit_tracker/features/setting/presentation/widget/sync_section.dart';
import 'package:habit_tracker/generated/l10n.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      autofocus: true,
      focusNode: _focusNode,
      onKeyEvent: (KeyEvent event) => AppKeyboardShortcuts.handlePageKey(event),
      child: Scaffold(
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            MySliverAppBar(
              title: S.current.settingPageTitle,
            ),
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  AccountSection(animationController: _animationController),
                  SyncSection(animationController: _animationController),
                  AppearanceSection(animationController: _animationController),
                  NotificationsSection(
                    animationController: _animationController,
                  ),
                  AiSection(animationController: _animationController),
                  AboutSection(animationController: _animationController),
                  DataSection(animationController: _animationController),
                  LogoutTile(animationController: _animationController),
                  AppUpdateTile(animationController: _animationController),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
