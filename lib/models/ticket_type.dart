class TicketType {
  const TicketType({
    required this.id,
    required this.name,
    required this.price,
    this.localizedNames = const {},
  });

  final String id;
  final String name;
  final double price;
  final Map<String, String> localizedNames;

  String nameFor(String languageCode) =>
      localizedNames[languageCode] ?? localizedNames['fr'] ?? name;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'localizedNames': localizedNames,
  };

  factory TicketType.fromJson(Map<String, dynamic> json) => TicketType(
    id: json['id'] as String,
    name: json['name'] as String,
    price: (json['price'] as num).toDouble(),
    localizedNames:
        (json['localizedNames'] as Map<String, dynamic>? ?? const {}).cast(),
  );
}
