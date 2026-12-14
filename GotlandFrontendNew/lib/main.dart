import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:gotland_frontend/router.dart';
import 'package:gotland_frontend/service_locator.dart';
import 'package:gotland_frontend/ui/gotland_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initServiceLocator();
  await serviceLocator.allReady();
  // TODO: Verify that this works on IIS with existing/updated Web.Config
  usePathUrlStrategy();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Absolut Gotland',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: GotlandTheme.lightThemeData(context),
    );
  }
}
