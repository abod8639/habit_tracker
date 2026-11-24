import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';

/// Root-level widget enabling full application tree re-creation.
class RestartWidget extends StatefulWidget {
  final Widget child;
  const RestartWidget({super.key, required this.child});

  /// Restarts the application subtree by rebuilding [RestartWidget] with a fresh [Key].
  static void restartApp(BuildContext context) {
    final state = context.findAncestorStateOfType<_RestartWidgetState>();
    if (state != null) {
      state.restartApp();
    } else {
      AppLogger.warning(
        'RestartWidget.restartApp: No RestartWidget found in context ancestor tree.',
        tag: 'RestartWidget',
      );
    }
  }

  @override
  State<RestartWidget> createState() => _RestartWidgetState();
}

class _RestartWidgetState extends State<RestartWidget> {
  Key _key = UniqueKey();

  void restartApp() {
    setState(() {
      _key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.child);
  }
}
