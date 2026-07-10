import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Locale-aware chip amount formatting (e.g. 5.000 in tr, 5,000 in en).
String fmt(BuildContext context, int n) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
        .format(n);

String initialOf(String name) =>
    name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
