import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import 'ticket_type.dart';

class Event {
  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.time,
    required this.location,
    required this.governorate,
    required this.price,
    required this.description,
    required this.colors,
    required this.icon,
    required this.attendees,
    required this.organizer,
    required this.imageAsset,
    this.isConfirmed = false,
    this.artist,
    this.sourceUrl,
    this.bookingUrl,
    this.priceNote,
    this.startAt,
    this.endAt,
    this.titleTranslations = const {},
    this.descriptionTranslations = const {},
    this.festivalId,
    this.artistIds = const [],
    this.ticketTypes = const [],
    this.ticketInfo,
    this.availableSeats,
    this.dateTranslations = const {},
    this.locationTranslations = const {},
    this.ticketInfoTranslations = const {},
    this.priceNoteTranslations = const {},
  });

  final String id;
  final String title;
  final String category;
  final String date;
  final String time;
  final String location;
  final String governorate;
  final double? price;
  final String description;
  final List<Color> colors;
  final IconData icon;
  final String attendees;
  final String organizer;
  final String? imageAsset;
  final bool isConfirmed;
  final String? artist;
  final String? sourceUrl;
  final String? bookingUrl;
  final String? priceNote;
  final DateTime? startAt;
  final DateTime? endAt;
  final Map<String, String> titleTranslations;
  final Map<String, String> descriptionTranslations;
  final String? festivalId;
  final List<String> artistIds;
  final List<TicketType> ticketTypes;
  final String? ticketInfo;
  final int? availableSeats;
  final Map<String, String> dateTranslations;
  final Map<String, String> locationTranslations;
  final Map<String, String> ticketInfoTranslations;
  final Map<String, String> priceNoteTranslations;

  String get priceLabel => price == null
      ? 'Prix à confirmer'
      : price == 0
      ? 'Gratuit'
      : '${price! % 1 == 0 ? price!.toStringAsFixed(0) : price!.toStringAsFixed(2)} DT';

  String titleFor(String languageCode) =>
      titleTranslations[languageCode] ?? titleTranslations['fr'] ?? title;

  String descriptionFor(String languageCode) =>
      descriptionTranslations[languageCode] ??
      descriptionTranslations['fr'] ??
      description;

  String dateFor(String languageCode) =>
      dateTranslations[languageCode] ??
      dateTranslations['fr'] ??
      (date == 'Dates à confirmer'
          ? AppStrings.text(languageCode, 'festivalDatesUnknown')
          : date);

  String timeFor(String languageCode) => time == 'À confirmer'
      ? AppStrings.text(languageCode, 'timeToConfirm')
      : time;

  String locationFor(String languageCode) =>
      locationTranslations[languageCode] ??
      locationTranslations['fr'] ??
      (location == 'Lieu à confirmer'
          ? AppStrings.text(languageCode, 'venueToConfirm')
          : location);

  String? ticketInfoFor(String languageCode) =>
      ticketInfoTranslations[languageCode] ??
      ticketInfoTranslations['fr'] ??
      ticketInfo;

  String? priceNoteFor(String languageCode) =>
      priceNoteTranslations[languageCode] ??
      priceNoteTranslations['fr'] ??
      priceNote;

  String priceLabelFor(String languageCode) {
    if (price == null) {
      return switch (languageCode) {
        'en' => 'Price to be confirmed',
        'ar' => 'السعر قيد التأكيد',
        _ => 'Prix à confirmer',
      };
    }
    if (price == 0) {
      return switch (languageCode) {
        'en' => 'Free',
        'ar' => 'مجاني',
        _ => 'Gratuit',
      };
    }
    final amount = price! % 1 == 0
        ? price!.toStringAsFixed(0)
        : price!.toStringAsFixed(2);
    return languageCode == 'ar' ? '$amount د.ت' : '$amount DT';
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'date': date,
    'time': time,
    'location': location,
    'governorate': governorate,
    'price': price,
    'description': description,
    'colors': colors.map((color) => color.toARGB32()).toList(),
    'attendees': attendees,
    'organizer': organizer,
    'imageAsset': imageAsset,
    'isConfirmed': isConfirmed,
    'artist': artist,
    'sourceUrl': sourceUrl,
    'bookingUrl': bookingUrl,
    'priceNote': priceNote,
    'startAt': startAt?.toIso8601String(),
    'endAt': endAt?.toIso8601String(),
    'titleTranslations': titleTranslations,
    'descriptionTranslations': descriptionTranslations,
    'festivalId': festivalId,
    'artistIds': artistIds,
    'ticketTypes': ticketTypes.map((ticket) => ticket.toJson()).toList(),
    'ticketInfo': ticketInfo,
    'availableSeats': availableSeats,
    'dateTranslations': dateTranslations,
    'locationTranslations': locationTranslations,
    'ticketInfoTranslations': ticketInfoTranslations,
    'priceNoteTranslations': priceNoteTranslations,
  };

  factory Event.fromJson(Map<String, dynamic> json) {
    final price = json['price'];
    final startAt = json['startAt'];
    final endAt = json['endAt'];
    final titleTranslations =
        json['titleTranslations'] as Map<String, dynamic>? ?? const {};
    final descriptionTranslations =
        json['descriptionTranslations'] as Map<String, dynamic>? ?? const {};
    final ticketTypes = json['ticketTypes'] as List<dynamic>? ?? const [];
    final artistIds = json['artistIds'] as List<dynamic>? ?? const [];
    final availableSeats = json['availableSeats'];
    final dateTranslations =
        json['dateTranslations'] as Map<String, dynamic>? ?? const {};
    final locationTranslations =
        json['locationTranslations'] as Map<String, dynamic>? ?? const {};
    final ticketInfoTranslations =
        json['ticketInfoTranslations'] as Map<String, dynamic>? ?? const {};
    final priceNoteTranslations =
        json['priceNoteTranslations'] as Map<String, dynamic>? ?? const {};
    return Event(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      date: json['date'] as String,
      time: json['time'] as String,
      location: json['location'] as String,
      governorate: json['governorate'] as String,
      price: price == null ? null : (price as num).toDouble(),
      description: json['description'] as String,
      colors: (json['colors'] as List<dynamic>)
          .map((value) => Color((value as num).toInt()))
          .toList(),
      icon: _iconForCategory(json['category'] as String),
      attendees: json['attendees'] as String,
      organizer: json['organizer'] as String,
      imageAsset: json['imageAsset'] as String?,
      isConfirmed: json['isConfirmed'] as bool? ?? false,
      artist: json['artist'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      bookingUrl: json['bookingUrl'] as String?,
      priceNote: json['priceNote'] as String?,
      startAt: startAt == null ? null : DateTime.parse(startAt as String),
      endAt: endAt == null ? null : DateTime.parse(endAt as String),
      titleTranslations: titleTranslations.cast<String, String>(),
      descriptionTranslations: descriptionTranslations.cast<String, String>(),
      festivalId: json['festivalId'] as String?,
      artistIds: artistIds.cast<String>(),
      ticketTypes: ticketTypes
          .map((item) => TicketType.fromJson(item as Map<String, dynamic>))
          .toList(),
      ticketInfo: json['ticketInfo'] as String?,
      availableSeats: availableSeats == null
          ? null
          : (availableSeats as num).toInt(),
      dateTranslations: dateTranslations.cast<String, String>(),
      locationTranslations: locationTranslations.cast<String, String>(),
      ticketInfoTranslations: ticketInfoTranslations.cast<String, String>(),
      priceNoteTranslations: priceNoteTranslations.cast<String, String>(),
    );
  }
}

IconData _iconForCategory(String category) => switch (category) {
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
