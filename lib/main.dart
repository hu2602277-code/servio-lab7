import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/cloud.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    const options = FirebaseOptions(
      apiKey: String.fromEnvironment('apiKey'),
      appId: String.fromEnvironment('appId'),
      messagingSenderId: String.fromEnvironment('messagingSenderId'),
      projectId: String.fromEnvironment('projectId'),
    );
    if (options.projectId.isEmpty) {
      throw StateError('Missing configuration');
    }
    await Firebase.initializeApp(options: options);
    runApp(Servio(Cloud()));
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Check Firebase settings and restart Servio. See README.md.',
            ),
          ),
        ),
      ),
    );
  }
}
