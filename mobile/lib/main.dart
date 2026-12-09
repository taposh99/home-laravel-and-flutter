import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final token = await Api.getToken();
  runApp(MyApp(loggedIn: token != null));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.loggedIn});
  final bool loggedIn;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Auth',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: loggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
