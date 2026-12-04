import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:event_connect/data/artists.dart';
import 'package:event_connect/data/catalog.dart';
import 'package:event_connect/data/festivals.dart';
import 'package:event_connect/data/verified_events.dart';
import 'package:event_connect/models/booking.dart';
import 'package:event_connect/models/event.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('catalog covers all governorates and supported categories', () {
    expect(governorates, hasLength(24));
    expect(eventCategories, hasLength(10));
    expect(eventCategories, isNot(contains('Formation')));
    expect(verifiedEvents, isNotEmpty);
    expect(
      verifiedEvents.any((event) => event.title.startsWith('Exemple')),
      isFalse,
    );
    expect(verifiedEvents.every((event) => event.sourceUrl != null), isTrue);
  });

  test('prices are displayed in Tunisian dinars or as unconfirmed', () {
    final event = verifiedEvents.first;
    Event withPrice(double? price) => Event(
      id: 'price-test',
      title: 'Test',
      category: event.category,
      date: event.date,
      time: event.time,
      location: event.location,
      governorate: event.governorate,
      price: price,
      description: event.description,
      colors: event.colors,
      icon: event.icon,
      attendees: event.attendees,
      organizer: event.organizer,
      imageAsset: event.imageAsset,
    );

    expect(withPrice(25).priceLabel, '25 DT');
    expect(withPrice(0).priceLabel, 'Gratuit');
    expect(withPrice(null).priceLabel, 'Prix à confirmer');
  });

  test('all event and banner photos are bundled locally', () async {
    for (final event in verifiedEvents) {
      await rootBundle.load(event.imageAsset!);
    }
    for (final image in eventArtworkAssets) {
      await rootBundle.load(image);
    }
    for (final festival in festivals) {
      await rootBundle.load(festival.imageAsset);
    }
    await rootBundle.load('assets/images/events/tunivibe_banner.jpg');
  });

  test('events serialize and booking totals use the ticket count', () {
    final event = verifiedEvents.first;
    final restored = Event.fromJson(event.toJson());
    expect(restored.id, event.id);
    expect(restored.startAt, event.startAt);
    expect(restored.priceLabel, '15 DT');

    final booking = Booking(
      id: 'TV-test',
      eventId: event.id,
      userEmail: 'visitor@example.test',
      ticketCount: 2,
      unitPrice: 15,
      createdAt: DateTime(2026, 11, 21),
      status: BookingStatus.confirmedDemo,
    );
    expect(booking.total, 30);
    expect(booking.statusLabel, contains('démo'));
  });

  test('event to festival and artist relations are only explicit', () {
    for (final event in verifiedEvents) {
      if (event.festivalId != null) {
        final festival = festivals.firstWhere(
          (item) => item.id == event.festivalId,
        );
        expect(festival.eventIds, contains(event.id));
      }
      for (final artistId in event.artistIds) {
        expect(artists.map((artist) => artist.id), contains(artistId));
      }
    }
    expect(
      verifiedEvents
          .where((event) => event.artistIds.isNotEmpty)
          .map((event) => event.artistIds),
      isNotEmpty,
    );
  });
}
