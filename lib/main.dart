import 'package:flutter/material.dart';
import 'app.dart';
import 'core/cache/cache_helper.dart';
import 'core/network/connectivity_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper.init();
  await ConnectivityService.instance.init();
  runApp(const FiveSpiritsApp());
}
