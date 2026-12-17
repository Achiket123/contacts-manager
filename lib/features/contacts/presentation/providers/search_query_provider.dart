import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the debounced search query used by the contacts list provider.
class SearchQueryNotifier extends Notifier<String> {
  static const Duration debounceDuration = Duration(milliseconds: 350);

  Timer? _debounceTimer;

  @override
  String build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
    });
    return '';
  }

  /// Updates the search query after a 350ms debounce window.
  void updateQuery(String rawQuery) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      final normalized = rawQuery.trim();
      if (state != normalized) {
        state = normalized;
      }
    });
  }

  /// Immediately clears the search query and cancels any pending timer.
  void clear() {
    _debounceTimer?.cancel();
    if (state.isNotEmpty) {
      state = '';
    }
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);
