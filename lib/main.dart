import 'package:flutter/material.dart';
import 'app.dart';
import 'core/network/connectivity_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ConnectivityService.instance.init();
  runApp(const FiveSpiritsApp());
}
