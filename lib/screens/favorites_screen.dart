import 'package:flutter/material.dart';

import '../app.dart';
import '../l10n/app_strings.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({required this.appState, super.key});

  final TuniVibeState appState;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          final favorites = appState.favorites;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 3),
                child: Text(
                  context.tr('myFavorites'),
                  style: TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '${favorites.length} ${context.tr('savedEvents')}',
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 13,
                  ),
                ),
              ),
              Expanded(
                child: favorites.isEmpty
                    ? const _EmptyFavorites()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                        itemCount: favorites.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final event = favorites[index];
                          return EventCard(
                            event: event,
                            appState: appState,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => EventDetailScreen(
                                  event: event,
                                  appState: appState,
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

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F3EC),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Icon(
                Icons.favorite_border_rounded,
                color: Color(0xFFB83A2D),
                size: 34,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('favoriteEmptyTitle'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF1F2937),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              context.tr('favoriteEmptyBody'),
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF1F2937), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
