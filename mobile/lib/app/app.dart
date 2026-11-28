import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme/app_theme.dart';

class SemanApp extends StatelessWidget {
  const SemanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SEMAN',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
