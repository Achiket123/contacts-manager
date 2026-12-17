import 'package:contacts_manager/core/router/app_router.dart';
import 'package:contacts_manager/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root application widget wiring `MaterialApp.router`, `AppTheme`, and `GoRouter`.
class ContactsManagerApp extends ConsumerWidget {
  const ContactsManagerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Contacts Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
