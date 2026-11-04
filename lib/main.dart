import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/network/api_test.dart';
import 'core/routing/app_router.dart';

void main() {
testApi();

  runApp(
    const ProviderScope(
      child: FienApp(),
    ),
  );
}

class FienApp extends StatelessWidget {
  const FienApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'F!en',
      routerConfig: appRouter,
    );
  }
}