class Artist {
  const Artist({
    required this.id,
    required this.names,
    required this.roles,
    required this.biographies,
    this.photoAsset,
    this.sourceUrl,
  });

  final String id;
  final Map<String, String> names;
  final Map<String, String> roles;
  final Map<String, String> biographies;
  final String? photoAsset;
  final String? sourceUrl;

  String nameFor(String languageCode) =>
      names[languageCode] ?? names['fr'] ?? id;

  String roleFor(String languageCode) =>
      roles[languageCode] ?? roles['fr'] ?? '';

  String? biographyFor(String languageCode) =>
      biographies[languageCode] ?? biographies['fr'];
}
