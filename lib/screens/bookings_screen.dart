import 'package:flutter/material.dart';

import '../app.dart';
import '../l10n/app_strings.dart';
import '../models/booking.dart';
import '../widgets/event_artwork.dart';
import 'booking_ticket_screen.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({
    required this.appState,
    required this.onExplore,
    super.key,
  });

  final TuniVibeState appState;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          final bookings = appState.userBookings;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                child: Text(
                  context.tr('myTickets'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  context.tr('ticketsSubtitle'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Expanded(
                child: bookings.isEmpty
                    ? _EmptyTickets(onExplore: onExplore)
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: bookings.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final booking = bookings[index];
                          final event = appState.eventForBooking(booking);
                          if (event == null) return const SizedBox.shrink();
                          final total = booking.total;
                          final priceLabel = total == null
                              ? context.tr('priceToConfirm')
                              : total == 0
                              ? context.tr('free')
                              : '${total.toStringAsFixed(total % 1 == 0 ? 0 : 2)} '
                                    '${appState.languageCode == 'ar' ? 'د.ت' : 'DT'}';
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BookingTicketScreen(
                                    booking: booking,
                                    event: event,
                                    appState: appState,
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(11),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 82,
                                      height: 96,
                                      child: EventArtwork(
                                        event: event,
                                        height: 96,
                                        borderRadius: 15,
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            event.titleFor(
                                              appState.languageCode,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Color(0xFF1F2937),
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            '${event.dateFor(appState.languageCode)} · '
                                            '${event.timeFor(appState.languageCode)}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Color(0xFF1F2937),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            '${booking.ticketCount} '
                                            '${context.tr('ticketCount')} · $priceLabel',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Color(0xFFD97706),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  booking.status ==
                                                      BookingStatus.cancelled
                                                  ? const Color(0x1FB83A2D)
                                                  : const Color(0x1FD97706),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              booking.statusLabelFor(
                                                appState.languageCode,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color:
                                                    booking.status ==
                                                        BookingStatus.cancelled
                                                    ? const Color(0xFFB83A2D)
                                                    : const Color(0xFFD97706),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: Color(0xFF1F2937),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyTickets extends StatelessWidget {
  const _EmptyTickets({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.confirmation_number_outlined,
              size: 44,
              color: Color(0xFFD97706),
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('noBookings'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: onExplore,
              child: Text(context.tr('explore')),
            ),
          ],
        ),
      ),
    );
  }
}
