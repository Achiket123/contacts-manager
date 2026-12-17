import 'package:contacts_manager/core/widgets/state_views.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_detail_screen.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_form_screen.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contacts_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Route names for declarative navigation.
abstract final class AppRoutes {
  static const String contactsList = 'contactsList';
  static const String contactCreate = 'contactCreate';
  static const String contactDetail = 'contactDetail';
  static const String contactEdit = 'contactEdit';
}

/// Application router configuration using `go_router`.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        name: AppRoutes.contactsList,
        builder: (context, state) => const ContactsListScreen(),
      ),
      // Placed before `/contact/:id` so `/contact/new` never matches `:id = new`.
      GoRoute(
        path: '/contact/new',
        name: AppRoutes.contactCreate,
        builder: (context, state) => const ContactFormScreen(),
      ),
      GoRoute(
        path: '/contact/:id',
        name: AppRoutes.contactDetail,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ContactDetailScreen(contactId: id);
        },
      ),
      GoRoute(
        path: '/contact/:id/edit',
        name: AppRoutes.contactEdit,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ContactFormScreen(contactId: id);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('ROUTE // ERROR')),
      body: BlockErrorView(
        title: 'Page Not Found',
        message: 'No route matched "${state.uri}".',
        retryLabel: 'BACK TO CONTACTS',
        onRetry: () => context.go('/'),
      ),
    ),
  );
});
