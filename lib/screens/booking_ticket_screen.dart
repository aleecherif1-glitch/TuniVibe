import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app.dart';
import '../l10n/app_strings.dart';
import '../models/booking.dart';
import '../models/event.dart';

class BookingTicketScreen extends StatelessWidget {
  const BookingTicketScreen({
    required this.booking,
    required this.event,
    required this.appState,
    super.key,
  });

  final Booking booking;
  final Event event;
  final TuniVibeState appState;

  Future<void> _cancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('cancelBookingTitle')),
        content: Text(context.tr('cancelBookingBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('keep')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('cancelLocalBooking')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await appState.cancelBooking(booking);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('localBookingCancelled'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = booking.total;
    final languageCode = Localizations.localeOf(context).languageCode;
    final unitPrice = booking.unitPrice == null
        ? context.tr('priceToConfirm')
        : booking.unitPrice == 0
        ? context.tr('free')
        : _formatPrice(booking.unitPrice!, languageCode);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('ticketDemoTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: QrImageView(
              data: booking.id,
              version: QrVersions.auto,
              size: 220,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            event.titleFor(languageCode),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF1F2937),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${event.dateFor(languageCode)} · ${event.timeFor(languageCode)} · '
            '${context.governorateLabel(event.governorate)}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF1F2937)),
          ),
          const SizedBox(height: 20),
          _TicketLine(label: context.tr('reference'), value: booking.id),
          _TicketLine(
            label: context.tr('ticketQuantity'),
            value: '${booking.ticketCount}',
          ),
          _TicketLine(label: context.tr('unitPrice'), value: unitPrice),
          _TicketLine(
            label: context.tr('totalAmount'),
            value: total == null
                ? context.tr('priceToConfirm')
                : total == 0
                ? context.tr('free')
                : _formatPrice(total, languageCode),
          ),
          _TicketLine(
            label: context.tr('status'),
            value: booking.statusLabelFor(languageCode),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F3EC),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              context.tr('ticketWarning'),
              style: TextStyle(
                color: Color(0xFFD97706),
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
          if (booking.status != BookingStatus.cancelled) ...[
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: () => _cancel(context),
              child: Text(context.tr('cancelLocalBooking')),
            ),
          ],
        ],
      ),
    );
  }
}

String _formatPrice(double amount, String languageCode) {
  final formatted = amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2);
  return languageCode == 'ar' ? '$formatted د.ت' : '$formatted DT';
}

class _TicketLine extends StatelessWidget {
  const _TicketLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF1F2937)),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
