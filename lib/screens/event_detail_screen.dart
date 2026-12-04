import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../l10n/app_strings.dart';
import '../models/artist.dart';
import '../models/booking.dart';
import '../models/event.dart';
import '../models/ticket_type.dart';
import '../widgets/event_artwork.dart';
import 'auth_screen.dart';
import 'booking_ticket_screen.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    required this.event,
    required this.appState,
    super.key,
  });

  final Event event;
  final TuniVibeState appState;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  int _ticketCount = 1;
  TicketType? _selectedTicketType;

  Event get event => widget.event;
  TuniVibeState get appState => widget.appState;
  double? get _unitPrice => _selectedTicketType?.price ?? event.price;

  @override
  void initState() {
    super.initState();
    if (event.ticketTypes.isNotEmpty) {
      _selectedTicketType = event.ticketTypes.first;
    }
  }

  String _priceLabel(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    if (_selectedTicketType == null) return event.priceLabelFor(languageCode);
    final amount = _selectedTicketType!.price.toStringAsFixed(
      _selectedTicketType!.price % 1 == 0 ? 0 : 2,
    );
    return languageCode == 'ar' ? '$amount د.ت' : '$amount DT';
  }

  Future<bool> _requireAccount() async {
    if (appState.isSignedIn) return true;
    final signUp = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('loginRequiredTitle')),
        content: Text(context.tr('loginRequiredBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.tr('later')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('signIn')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('register')),
          ),
        ],
      ),
    );
    if (signUp == null || !mounted) return false;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AuthScreen(appState: appState, signUp: signUp),
      ),
    );
    return mounted && appState.isSignedIn;
  }

  Future<void> _reserve() async {
    if (!await _requireAccount() || !mounted) return;
    final existing = appState.bookingForEvent(event);
    if (existing != null) {
      _openTicket(existing);
      return;
    }
    final languageCode = Localizations.localeOf(context).languageCode;
    final total = _unitPrice == null ? null : _unitPrice! * _ticketCount;
    final totalLabel = total == null
        ? context.tr('priceToConfirm')
        : total == 0
        ? context.tr('free')
        : languageCode == 'ar'
        ? '${total.toStringAsFixed(total % 1 == 0 ? 0 : 2)} د.ت'
        : '${total.toStringAsFixed(total % 1 == 0 ? 0 : 2)} DT';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('confirmBooking')),
        content: Text(
          '$_ticketCount ${context.tr('ticketCount')} · '
          '${context.tr('unitPrice')}: ${_priceLabel(context)}\n'
          '${context.tr('totalAmount')}: $totalLabel\n\n'
          '${context.tr('bookingDemoNotice')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('confirm')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final booking = await appState.reserve(
      event,
      ticketCount: _ticketCount,
      unitPrice: _unitPrice,
    );
    if (!mounted || booking == null) return;
    _openTicket(booking);
  }

  void _openTicket(Booking booking) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingTicketScreen(
          booking: booking,
          event: event,
          appState: appState,
        ),
      ),
    );
  }

  Future<void> _openSource(String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('externalLinkError'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final totalAmount = _unitPrice == null ? null : _unitPrice! * _ticketCount;
    final totalAmountLabel = totalAmount == null
        ? context.tr('priceToConfirm')
        : totalAmount == 0
        ? context.tr('free')
        : '${totalAmount.toStringAsFixed(totalAmount % 1 == 0 ? 0 : 2)} '
              '${languageCode == 'ar' ? 'د.ت' : 'DT'}';
    final festival = appState.festivalForEvent(event);
    final participatingArtists = appState.artistsForEvent(event);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                children: [
                  Row(
                    children: [
                      _RoundAction(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      AnimatedBuilder(
                        animation: appState,
                        builder: (context, _) => _RoundAction(
                          icon: appState.isFavorite(event)
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: appState.isFavorite(event)
                              ? const Color(0xFFD97706)
                              : const Color(0xFF1F2937),
                          onTap: () => appState.toggleFavorite(event),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  EventArtwork(event: event, height: 250, borderRadius: 26),
                  const SizedBox(height: 20),
                  if (!event.isConfirmed)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F3EC),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: Color(0xFFD97706),
                            size: 19,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.tr('demoStatus'),
                              style: const TextStyle(
                                color: Color(0xFF1F2937),
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (!event.isConfirmed) const SizedBox(height: 14),
                  Text(
                    context.categoryLabel(event.category).toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFB83A2D),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    event.titleFor(languageCode),
                    style: const TextStyle(
                      color: Color(0xFF1F2937),
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _SectionTitle(title: context.tr('festival')),
                  const SizedBox(height: 8),
                  if (festival == null)
                    Text(
                      context.tr('festivalNotAssociated'),
                      style: const TextStyle(
                        color: Color(0xFF1F2937),
                        fontSize: 13,
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: const Color(0xFFE8E1D8)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            festival.nameFor(languageCode),
                            style: const TextStyle(
                              color: Color(0xFF1F2937),
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${festival.dateLabelFor(languageCode)} · '
                            '${context.governorateLabel(festival.governorate)}',
                            style: const TextStyle(
                              color: Color(0xFF1F2937),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            festival.locationFor(languageCode),
                            style: const TextStyle(
                              color: Color(0xFF1F2937),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            festival.descriptionFor(languageCode),
                            style: const TextStyle(
                              color: Color(0xFF1F2937),
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                          if (festival.sourceUrl != null)
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                onPressed: () =>
                                    _openSource(festival.sourceUrl!),
                                child: Text(context.tr('source')),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  _InfoRow(
                    icon: Icons.calendar_month_rounded,
                    title:
                        '${event.dateFor(languageCode)} · '
                        '${event.timeFor(languageCode)}',
                    subtitle: context.tr('eventDateTime'),
                  ),
                  const SizedBox(height: 14),
                  _InfoRow(
                    icon: Icons.location_on_rounded,
                    title:
                        '${event.locationFor(languageCode)} · '
                        '${context.governorateLabel(event.governorate)}',
                    subtitle: context.tr('eventVenue'),
                  ),
                  const SizedBox(height: 14),
                  _InfoRow(
                    icon: Icons.badge_outlined,
                    title: event.organizer,
                    subtitle: context.tr('organizer'),
                  ),
                  _InfoRow(
                    icon: Icons.people_alt_rounded,
                    title:
                        event.availableSeats?.toString() ??
                        context.tr('notAvailable'),
                    subtitle: context.tr('availability'),
                  ),
                  const SizedBox(height: 23),
                  _SectionTitle(title: context.tr('about')),
                  const SizedBox(height: 8),
                  Text(
                    event.descriptionFor(languageCode),
                    style: const TextStyle(
                      color: Color(0xFF1F2937),
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _SectionTitle(title: context.tr('participatingArtists')),
                  const SizedBox(height: 10),
                  if (participatingArtists.isEmpty)
                    Text(
                      context.tr('noVerifiedArtists'),
                      style: const TextStyle(
                        color: Color(0xFF1F2937),
                        fontSize: 13,
                      ),
                    )
                  else
                    ...participatingArtists.map(
                      (artist) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ArtistCard(
                          artist: artist,
                          languageCode: languageCode,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  _SectionTitle(title: context.tr('ticketInformation')),
                  const SizedBox(height: 8),
                  if (event.ticketInfoFor(languageCode) == null &&
                      event.priceNoteFor(languageCode) == null &&
                      event.ticketTypes.isEmpty)
                    Text(
                      context.tr('notAvailable'),
                      style: const TextStyle(
                        color: Color(0xFF1F2937),
                        fontSize: 13,
                      ),
                    )
                  else ...[
                    if (event.ticketInfoFor(languageCode) != null)
                      Text(
                        event.ticketInfoFor(languageCode)!,
                        style: const TextStyle(
                          color: Color(0xFF1F2937),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    if (event.priceNoteFor(languageCode) != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        event.priceNoteFor(languageCode)!,
                        style: const TextStyle(
                          color: Color(0xFF1F2937),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                    ...event.ticketTypes.map(
                      (ticket) => Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '${ticket.nameFor(languageCode)} · '
                          '${ticket.price.toStringAsFixed(ticket.price % 1 == 0 ? 0 : 2)} '
                          '${languageCode == 'ar' ? 'د.ت' : 'DT'}',
                          style: const TextStyle(
                            color: Color(0xFF1F2937),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (event.sourceUrl != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _openSource(event.sourceUrl!),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: Text(context.tr('source')),
                    ),
                  ],
                  if (event.bookingUrl != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _openSource(event.bookingUrl!),
                      icon: const Icon(Icons.confirmation_number_outlined),
                      label: Text(context.tr('ticketSite')),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 13, 20, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE8E1D8))),
              ),
              child: AnimatedBuilder(
                animation: appState,
                builder: (context, _) => Column(
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                context.tr('unitPrice'),
                                style: const TextStyle(
                                  color: Color(0xFF1F2937),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _priceLabel(context),
                                style: const TextStyle(
                                  color: Color(0xFFD97706),
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!appState.isReserved(event) &&
                            event.ticketTypes.isNotEmpty)
                          DropdownButton<TicketType>(
                            value: _selectedTicketType,
                            underline: const SizedBox.shrink(),
                            items: event.ticketTypes
                                .map(
                                  (ticket) => DropdownMenuItem(
                                    value: ticket,
                                    child: SizedBox(
                                      width: 126,
                                      child: Text(
                                        '${ticket.nameFor(languageCode)} · '
                                        '${ticket.price.toStringAsFixed(0)} '
                                        '${languageCode == 'ar' ? 'د.ت' : 'DT'}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedTicketType = value);
                              }
                            },
                          ),
                        if (!appState.isReserved(event))
                          SizedBox(
                            width: 104,
                            child: DropdownButton<int>(
                              isExpanded: true,
                              value: _ticketCount,
                              underline: const SizedBox.shrink(),
                              items: List.generate(
                                8,
                                (index) => DropdownMenuItem(
                                  value: index + 1,
                                  child: Text(
                                    '${index + 1} ${context.tr('ticketCount')}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _ticketCount = value);
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                    if (!appState.isReserved(event)) ...[
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.tr('totalAmount'),
                            style: const TextStyle(
                              color: Color(0xFF1F2937),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            totalAmountLabel,
                            style: const TextStyle(
                              color: Color(0xFFD97706),
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 7),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: appState.isReserved(event)
                            ? () {
                                final booking = appState.bookingForEvent(event);
                                if (booking != null) _openTicket(booking);
                              }
                            : _reserve,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFB83A2D),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Text(
                          appState.isReserved(event)
                              ? context.tr('viewTicket')
                              : appState.isSignedIn
                              ? context.tr('reserve')
                              : context.tr('loginToReserve'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.onTap,
    this.color = const Color(0xFF1F2937),
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Icon(icon, color: color, size: 21),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F3EC),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: const Color(0xFFB83A2D), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF1F2937),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF1F2937), fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF1F2937),
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _ArtistCard extends StatelessWidget {
  const _ArtistCard({required this.artist, required this.languageCode});

  final Artist artist;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final photo = artist.photoAsset;
    final biography = artist.biographyFor(languageCode);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8E1D8)),
      ),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox(
              width: 58,
              height: 58,
              child: photo == null
                  ? const ColoredBox(
                      color: Color(0xFFF7F3EC),
                      child: Icon(
                        Icons.person_rounded,
                        color: Color(0xFFD97706),
                        size: 31,
                      ),
                    )
                  : Image.asset(
                      photo,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const ColoredBox(
                            color: Color(0xFFF7F3EC),
                            child: Icon(
                              Icons.person_rounded,
                              color: Color(0xFFD97706),
                              size: 31,
                            ),
                          ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  artist.nameFor(languageCode),
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${context.tr('artistRole')}: ${artist.roleFor(languageCode)}',
                  style: const TextStyle(
                    color: Color(0xFFB83A2D),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  biography?.isNotEmpty == true
                      ? biography!
                      : context.tr('biographyUnavailable'),
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
