import 'package:intl/intl.dart';

/// Safe `intl` locale resolution that falls back to the default locale when
/// `initializeDateFormatting` has not been called for [localeTag].
class LocaleFormatHelper {
  const LocaleFormatHelper._();

  /// Returns [localeTag] if `intl` has date symbols initialized for it, or
  /// `null` otherwise.
  static String? resolveLocale(String? localeTag) {
    if (localeTag == null || localeTag.isEmpty) return null;
    if (DateFormat.localeExists(localeTag)) return localeTag;
    final underscore = localeTag.replaceAll('-', '_');
    if (DateFormat.localeExists(underscore)) return underscore;
    final langOnly = localeTag.split(RegExp('[-_]')).first;
    if (DateFormat.localeExists(langOnly)) return langOnly;
    return null;
  }
}
