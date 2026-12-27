import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A tap on the quick-add money widget: `tazk://money/new?category=<key>`.
class MoneyWidgetRequest {
  const MoneyWidgetRequest({this.categoryKey});

  /// Null for the plain add button.
  final String? categoryKey;

  /// Null when [uri] comes from another widget.
  static MoneyWidgetRequest? tryParse(Uri uri) {
    if (uri.scheme != 'tazk' || uri.host != 'money' || uri.path != '/new') {
      return null;
    }
    return MoneyWidgetRequest(categoryKey: uri.queryParameters['category']);
  }
}

/// The tap waiting to be opened. `AppShell` takes it and clears it, so a tap
/// that starts the app survives the splash screen and opens only once.
final moneyWidgetRequestProvider =
    StateProvider<MoneyWidgetRequest?>((ref) => null);
