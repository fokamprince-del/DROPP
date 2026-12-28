import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app/app.dart';
import 'core/config/environnement.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Environnement.verifier();
  const application = ProviderScope(child: DroppApp());
  if (Environnement.sentryDsn.isEmpty) {
    runApp(application);
    return;
  }
  await SentryFlutter.init((options) {
    options
      ..dsn = Environnement.sentryDsn
      ..environment = kReleaseMode ? 'production' : 'debug'
      // Rien de personnel : ni utilisateur, ni IP, ni captures d'écran.
      ..sendDefaultPii = false
      ..attachScreenshot = false
      ..attachViewHierarchy = false
      ..tracesSampleRate = 0;
  }, appRunner: () => runApp(application));
}
