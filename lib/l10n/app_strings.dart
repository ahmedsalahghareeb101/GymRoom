import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/locale_provider.dart';

/// Convenience helper: tr(context, 'English text', 'النص بالعربي')
/// Guarantees zero language mixing — every screen renders purely
/// in the language the user selected.
String tr(BuildContext context, String en, String ar) {
  final isAr = context.watch<LocaleProvider>().isArabic;
  return isAr ? ar : en;
}

/// Non-listening version for callbacks / SnackBars / dialogs.
String trRead(BuildContext context, String en, String ar) {
  final isAr = context.read<LocaleProvider>().isArabic;
  return isAr ? ar : en;
}
