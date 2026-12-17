import 'package:contacts_manager/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  // TODO(developer): Initialize Drift database / dependency overrides here
  // before `runApp` when implementing the data layer in Day 2+.
  runApp(
    const ProviderScope(
      child: ContactsManagerApp(),
    ),
  );
}
