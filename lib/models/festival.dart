import '../l10n/app_strings.dart';

class Festival {
  const Festival({
    required this.id,
    required this.names,
    required this.descriptions,
    required this.governorate,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.imageAsset,
    required this.category,
    required this.eventIds,
    this.sourceUrl,
    this.locationTranslations = const {},
  });

  final String id;
  final Map<String, String> names;
  final Map<String, String> descriptions;
  final String governorate;
  final String location;
  final DateTime? startDate;
  final DateTime? endDate;
  final String imageAsset;
  final String category;
  final List<String> eventIds;
  final String? sourceUrl;
  final Map<String, String> locationTranslations;

  String nameFor(String languageCode) =>
      names[languageCode] ?? names['fr'] ?? id;

  String descriptionFor(String languageCode) =>
      descriptions[languageCode] ?? descriptions['fr'] ?? '';

  String locationFor(String languageCode) =>
      locationTranslations[languageCode] ??
      locationTranslations['fr'] ??
      location;

  String dateLabelFor(String languageCode) {
    if (startDate == null || endDate == null) {
      return AppStrings.text(languageCode, 'festivalDatesUnknown');
    }
    return '${startDate!.day}/${startDate!.month}/${startDate!.year} – '
        '${endDate!.day}/${endDate!.month}/${endDate!.year}';
  }
}
