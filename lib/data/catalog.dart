import 'package:flutter/material.dart';

const governorates = <String>[
  'Tunis',
  'Ariana',
  'Ben Arous',
  'Manouba',
  'Nabeul',
  'Bizerte',
  'Béja',
  'Jendouba',
  'Le Kef',
  'Siliana',
  'Zaghouan',
  'Sousse',
  'Monastir',
  'Mahdia',
  'Kairouan',
  'Kasserine',
  'Sidi Bouzid',
  'Sfax',
  'Gabès',
  'Gafsa',
  'Tozeur',
  'Kébili',
  'Médenine',
  'Tataouine',
];

const eventCategories = <String>[
  'Concerts et musique',
  'Festivals',
  'Culture et art',
  'Conférences',
  'Sport',
  'Expositions',
  'Ateliers et loisirs',
  'Spectacles',
  'Gastronomie',
  'Événements traditionnels',
];

final eventArtworkAssets = List<String>.unmodifiable(
  List.generate(
    48,
    (index) =>
        'assets/images/events/event_${(index + 1).toString().padLeft(2, '0')}.jpg',
  ),
);

List<Color> colorsForCategory(String category) => switch (category) {
  'Concerts et musique' => const [Color(0xFF7865D8), Color(0xFF3D477F)],
  'Festivals' ||
  'Événements traditionnels' => const [Color(0xFFD58D66), Color(0xFF8C4B5D)],
  'Culture et art' ||
  'Expositions' => const [Color(0xFF6D96B3), Color(0xFF435B83)],
  'Conférences' => const [Color(0xFF587EAA), Color(0xFF344D77)],
  'Sport' => const [Color(0xFF5C9B84), Color(0xFF356D64)],
  'Ateliers et loisirs' => const [Color(0xFFCE8A9B), Color(0xFF824C73)],
  'Spectacles' => const [Color(0xFF8278BF), Color(0xFF4B4F88)],
  'Gastronomie' => const [Color(0xFFD49A5B), Color(0xFF9A6545)],
  _ => const [Color(0xFF6875C9), Color(0xFF3E4B86)],
};

IconData iconForCategory(String category) => switch (category) {
  'Concerts et musique' => Icons.music_note_rounded,
  'Festivals' || 'Événements traditionnels' => Icons.celebration_rounded,
  'Culture et art' || 'Expositions' => Icons.palette_rounded,
  'Conférences' => Icons.forum_rounded,
  'Sport' => Icons.directions_run_rounded,
  'Ateliers et loisirs' => Icons.brush_rounded,
  'Spectacles' => Icons.theater_comedy_rounded,
  'Gastronomie' => Icons.restaurant_rounded,
  _ => Icons.event_rounded,
};
