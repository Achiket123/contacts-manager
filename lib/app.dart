import 'package:contacts_manager/core/router/app_router.dart';
import 'package:contacts_manager/core/theme/app_theme.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/contacts_list_bloc.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/sample_contacts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Root application widget wiring `RepositoryProvider`, `MultiBlocProvider`,
/// `MaterialApp.router`, `AppTheme`, and `AppRouter`.
class ContactsManagerApp extends StatelessWidget {
  const ContactsManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<SampleContactsStore>(
      // TODO(developer): Replace SampleContactsStore with `ContactsRepository`
      // backed by Drift + Dio in Day 2+.
      create: (_) => SampleContactsStore(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ContactsListBloc>(
            create: (context) => ContactsListBloc(
              store: context.read<SampleContactsStore>(),
            )..add(const ContactsListLoadFirstPage()),
          ),
        ],
        child: MaterialApp.router(
          title: 'Contacts Manager',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
