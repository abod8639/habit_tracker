import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/services/notification_service.dart';
import 'package:habit_tracker/features/home/presentation/pages/phone.dart';
import 'package:habit_tracker/features/home/presentation/pages/tablet.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().consumePendingNavigation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveUtils.isPhone(context) ? const Phone() : const Tablet();
  }
}
