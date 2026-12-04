import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/verified_events.dart';
import 'data/festivals.dart' as festival_data;
import 'data/artists.dart' as artist_data;
import 'models/artist.dart';
import 'models/booking.dart';
import 'models/event.dart';
import 'models/festival.dart';

class TuniVibeState extends ChangeNotifier {
  static const _accountsKey = 'tunivibe.accounts';
  static const _eventsKey = 'tunivibe.customEvents';
  static const _favoritesKey = 'tunivibe.favorites';
  static const _bookingsKey = 'tunivibe.bookings';
  static const _sessionEmailKey = 'tunivibe.sessionEmail';
  static const _sessionNameKey = 'tunivibe.sessionName';
  static const _languageKey = 'tunivibe.language';

  final Set<String> _favoriteIds = {};
  final Set<String> _customEventIds = {};
  final List<Event> _events = List.of(verifiedEvents);
  final List<Festival> _festivals = List.of(festival_data.festivals);
  final List<Artist> _artists = List.of(artist_data.artists);
  final List<Booking> _bookings = [];
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  late SharedPreferences _preferences;
  String? _name;
  String? _email;
  String _languageCode = 'fr';
  bool _initialized = false;

  List<Event> get events => List.unmodifiable(_events);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<Festival> get festivals => List.unmodifiable(_festivals);
  List<Artist> get artists => List.unmodifiable(_artists);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  String? get name => _name;
  String? get email => _email;
  bool get isSignedIn => _email != null;
  String get languageCode => _languageCode;

  List<Event> get favorites =>
      _events.where((event) => _favoriteIds.contains(event.id)).toList();

  List<Booking> get userBookings {
    if (_email == null) return const [];
    return _bookings.where((booking) => booking.userEmail == _email).toList()
      ..sort((left, right) => right.createdAt.compareTo(left.createdAt));
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _preferences = await SharedPreferences.getInstance();

    final savedEvents = _preferences.getString(_eventsKey);
    if (savedEvents != null) {
      for (final item in jsonDecode(savedEvents) as List<dynamic>) {
        final event = Event.fromJson(item as Map<String, dynamic>);
        if (_customEventIds.add(event.id)) _events.add(event);
      }
    }

    _favoriteIds.addAll(
      _preferences.getStringList(_favoritesKey) ?? const <String>[],
    );
    final savedBookings = _preferences.getString(_bookingsKey);
    if (savedBookings != null) {
      _bookings.addAll(
        (jsonDecode(savedBookings) as List<dynamic>).map(
          (item) => Booking.fromJson(item as Map<String, dynamic>),
        ),
      );
    }
    _email = _preferences.getString(_sessionEmailKey);
    _name = _preferences.getString(_sessionNameKey);
    _languageCode = _preferences.getString(_languageKey) ?? 'fr';
    _initialized = true;
    notifyListeners();
  }

  Future<void> setLanguageCode(String languageCode) async {
    _ensureInitialized();
    if (!const {'fr', 'en', 'ar'}.contains(languageCode) ||
        languageCode == _languageCode) {
      return;
    }
    _languageCode = languageCode;
    await _preferences.setString(_languageKey, languageCode);
    notifyListeners();
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _ensureInitialized();
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _accounts();
    if (accounts.containsKey(normalizedEmail)) return false;

    await _secureStorage.write(
      key: _passwordKey(normalizedEmail),
      value: password,
    );
    accounts[normalizedEmail] = name.trim();
    await _preferences.setString(_accountsKey, jsonEncode(accounts));
    _name = name.trim();
    _email = normalizedEmail;
    await _saveSession();
    notifyListeners();
    return true;
  }

  Future<bool> signIn({required String email, required String password}) async {
    _ensureInitialized();
    final normalizedEmail = email.trim().toLowerCase();
    final accountName = _accounts()[normalizedEmail];
    if (accountName == null) return false;
    final storedPassword = await _secureStorage.read(
      key: _passwordKey(normalizedEmail),
    );
    if (storedPassword != password) return false;

    _name = accountName;
    _email = normalizedEmail;
    await _saveSession();
    notifyListeners();
    return true;
  }

  Future<void> signOut() async {
    _ensureInitialized();
    _name = null;
    _email = null;
    await _preferences.remove(_sessionEmailKey);
    await _preferences.remove(_sessionNameKey);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    _ensureInitialized();
    final oldEmail = _email;
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _accounts();
    if (oldEmail != null &&
        oldEmail != normalizedEmail &&
        accounts.containsKey(normalizedEmail)) {
      throw StateError('Cette adresse e-mail est déjà utilisée.');
    }
    if (oldEmail != null && oldEmail != normalizedEmail) {
      accounts.remove(oldEmail);
      final password = await _secureStorage.read(key: _passwordKey(oldEmail));
      await _secureStorage.delete(key: _passwordKey(oldEmail));
      if (password != null) {
        await _secureStorage.write(
          key: _passwordKey(normalizedEmail),
          value: password,
        );
      }
      for (var index = 0; index < _bookings.length; index++) {
        final booking = _bookings[index];
        if (booking.userEmail == oldEmail) {
          _bookings[index] = Booking(
            id: booking.id,
            eventId: booking.eventId,
            userEmail: normalizedEmail,
            ticketCount: booking.ticketCount,
            unitPrice: booking.unitPrice,
            createdAt: booking.createdAt,
            status: booking.status,
          );
        }
      }
      await _saveBookings();
    }
    accounts[normalizedEmail] = name.trim();
    await _preferences.setString(_accountsKey, jsonEncode(accounts));
    _name = name.trim();
    _email = normalizedEmail;
    await _saveSession();
    notifyListeners();
  }

  Future<void> addEvent(Event event) async {
    _ensureInitialized();
    _events.insert(0, event);
    _customEventIds.add(event.id);
    await _saveCustomEvents();
    notifyListeners();
  }

  Future<void> toggleFavorite(Event event) async {
    _ensureInitialized();
    if (!_favoriteIds.add(event.id)) _favoriteIds.remove(event.id);
    await _preferences.setStringList(_favoritesKey, _favoriteIds.toList());
    notifyListeners();
  }

  bool isFavorite(Event event) => _favoriteIds.contains(event.id);

  bool isReserved(Event event) => _bookings.any(
    (booking) =>
        booking.eventId == event.id &&
        booking.userEmail == _email &&
        booking.status != BookingStatus.cancelled,
  );

  Booking? bookingForEvent(Event event) {
    for (final booking in _bookings) {
      if (booking.eventId == event.id &&
          booking.userEmail == _email &&
          booking.status != BookingStatus.cancelled) {
        return booking;
      }
    }
    return null;
  }

  Future<Booking?> reserve(
    Event event, {
    required int ticketCount,
    double? unitPrice,
  }) async {
    _ensureInitialized();
    final currentEmail = _email;
    if (currentEmail == null) return null;
    final existing = _bookings.where(
      (booking) =>
          booking.eventId == event.id &&
          booking.userEmail == currentEmail &&
          booking.status != BookingStatus.cancelled,
    );
    if (existing.isNotEmpty) return existing.first;

    final booking = Booking(
      id: 'TV-${DateTime.now().microsecondsSinceEpoch}',
      eventId: event.id,
      userEmail: currentEmail,
      ticketCount: ticketCount,
      unitPrice: unitPrice ?? event.price,
      createdAt: DateTime.now(),
      status: BookingStatus.confirmedDemo,
    );
    _bookings.add(booking);
    await _saveBookings();
    notifyListeners();
    return booking;
  }

  Future<void> cancelBooking(Booking booking) async {
    _ensureInitialized();
    final index = _bookings.indexWhere((item) => item.id == booking.id);
    if (index == -1 || _bookings[index].status == BookingStatus.cancelled) {
      return;
    }
    final current = _bookings[index];
    _bookings[index] = Booking(
      id: current.id,
      eventId: current.eventId,
      userEmail: current.userEmail,
      ticketCount: current.ticketCount,
      unitPrice: current.unitPrice,
      createdAt: current.createdAt,
      status: BookingStatus.cancelled,
    );
    await _saveBookings();
    notifyListeners();
  }

  Event? eventForBooking(Booking booking) {
    for (final event in _events) {
      if (event.id == booking.eventId) return event;
    }
    return null;
  }

  Festival? festivalById(String? id) {
    if (id == null) return null;
    for (final festival in _festivals) {
      if (festival.id == id) return festival;
    }
    return null;
  }

  Festival? festivalForEvent(Event event) => festivalById(event.festivalId);

  List<Event> eventsForFestival(String festivalId) =>
      _events.where((event) => event.festivalId == festivalId).toList();

  List<Artist> artistsForEvent(Event event) =>
      _artists.where((artist) => event.artistIds.contains(artist.id)).toList();

  Future<void> _saveCustomEvents() async {
    final customEvents = _events
        .where((event) => _customEventIds.contains(event.id))
        .map((event) => event.toJson())
        .toList();
    await _preferences.setString(_eventsKey, jsonEncode(customEvents));
  }

  Future<void> _saveBookings() async {
    await _preferences.setString(
      _bookingsKey,
      jsonEncode(_bookings.map((booking) => booking.toJson()).toList()),
    );
  }

  Future<void> _saveSession() async {
    if (_email == null) return;
    await _preferences.setString(_sessionEmailKey, _email!);
    await _preferences.setString(_sessionNameKey, _name ?? '');
  }

  Map<String, dynamic> _accounts() {
    final saved = _preferences.getString(_accountsKey);
    if (saved == null) return <String, dynamic>{};
    return jsonDecode(saved) as Map<String, dynamic>;
  }

  String _passwordKey(String email) => 'tunivibe.password.$email';

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('TuniVibeState must be initialized before use.');
    }
  }
}
