import 'package:flutter/material.dart';

import '../app.dart';
import '../l10n/app_strings.dart';
import '../models/event.dart';
import 'event_artwork.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.appState,
    required this.onTap,
    super.key,
    this.compact = false,
  });

  final Event event;
  final TuniVibeState appState;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        elevation: 1.5,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: compact ? 252 : null,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE8E1D8)),
            ),
            child: compact ? _compactContent(context) : _listContent(context),
          ),
        ),
      ),
    );
  }

  Widget _compactContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            EventArtwork(event: event, height: 142, borderRadius: 16),
            if (!event.isConfirmed)
              const Positioned(left: 8, top: 8, child: _PendingBadge()),
            Positioned(
              top: 8,
              right: 8,
              child: _FavoriteButton(event: event, appState: appState),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          event.titleFor(Localizations.localeOf(context).languageCode),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF1F2937),
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 13,
              color: Color(0xFF1F2937),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                event.dateFor(Localizations.localeOf(context).languageCode),
                style: const TextStyle(color: Color(0xFF1F2937), fontSize: 12),
              ),
            ),
            Text(
              event.priceLabelFor(Localizations.localeOf(context).languageCode),
              style: const TextStyle(
                color: Color(0xFFD97706),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.place_rounded,
              size: 13,
              color: Color(0xFF1F2937),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                '${event.locationFor(Localizations.localeOf(context).languageCode)} · '
                '${context.governorateLabel(event.governorate)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF1F2937),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _listContent(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            EventArtwork(event: event, height: 174, borderRadius: 17),
            if (!event.isConfirmed)
              const Positioned(left: 8, top: 8, child: _PendingBadge()),
            Positioned(
              top: 8,
              right: 8,
              child: _FavoriteButton(event: event, appState: appState),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          context.categoryLabel(event.category).toUpperCase(),
          style: const TextStyle(
            color: Color(0xFFB83A2D),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          event.titleFor(languageCode),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF1F2937),
            fontSize: 17,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 15,
              color: Color(0xFFD97706),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                '${event.dateFor(languageCode)} · ${event.timeFor(languageCode)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF1F2937),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.place_rounded,
              size: 15,
              color: Color(0xFFD97706),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                '${event.locationFor(languageCode)} · '
                '${context.governorateLabel(event.governorate)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF1F2937),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                event.priceLabelFor(languageCode),
                style: const TextStyle(
                  color: Color(0xFFD97706),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F3EC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Color(0xFFB83A2D),
                size: 18,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PendingBadge extends StatelessWidget {
  const _PendingBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F3EC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        context.tr('confirmInfo'),
        style: TextStyle(
          color: Color(0xFFD97706),
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.event, required this.appState});

  final Event event;
  final TuniVibeState appState;

  @override
  Widget build(BuildContext context) {
    final isFavorite = appState.isFavorite(event);
    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => appState.toggleFavorite(event),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: isFavorite
                ? const Color(0xFFD97706)
                : const Color(0xFF1F2937),
            size: 18,
          ),
        ),
      ),
    );
  }
}
