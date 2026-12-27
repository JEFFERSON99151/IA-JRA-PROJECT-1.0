import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/cloud/jra_supabase_sync.dart';
import 'core/native/jra_native_bridge.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  JRANativeBridge.initialize();

  // Optional cloud layer: the local app always starts when it is not configured.
  await JRASupabaseSync.instance.initializeIfConfigured();

  runApp(const JRAApp());
}
