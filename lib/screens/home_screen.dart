import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../data/catalog.dart';
import '../l10n/app_strings.dart';
import '../models/event.dart';
import '../models/festival.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.appState,
    required this.onBrowseEvents,
    required this.onOpenProfile,
    required this.onOpenTickets,
    super.key,
  });

  final TuniVibeState appState;
  final VoidCallback onBrowseEvents;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenTickets;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  String _query = '';
  String _category = 'Tout';
  String? _governorate;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Event> _filteredEvents(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final query = _query.trim().toLowerCase();

    final events = widget.appState.events.where((event) {
      final matchesCategory =
          _category == 'Tout' || event.category == _category;

      final matchesGovernorate =
          _governorate == null || event.governorate == _governorate;

      final matchesQuery =
          query.isEmpty ||
          event.titleFor(languageCode).toLowerCase().contains(query) ||
          event.locationFor(languageCode).toLowerCase().contains(query) ||
          event.governorate.toLowerCase().contains(query) ||
          widget.appState
              .artistsForEvent(event)
              .any(
                (artist) =>
                    artist.nameFor(languageCode).toLowerCase().contains(query),
              );

      return matchesCategory && matchesGovernorate && matchesQuery;
    }).toList();

    events.sort((left, right) {
      final leftDate = left.startAt;
      final rightDate = right.startAt;

      if (leftDate == null && rightDate != null) {
        return 1;
      }

      if (leftDate != null && rightDate == null) {
        return -1;
      }

      if (leftDate == null || rightDate == null) {
        return 0;
      }

      return leftDate.compareTo(rightDate);
    });

    return events;
  }

  void _openEvent(Event event) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            EventDetailScreen(event: event, appState: widget.appState),
      ),
    );
  }

  Future<void> _openFestival(Festival festival) async {
    final events = widget.appState.eventsForFestival(festival.id);

    if (events.isNotEmpty) {
      _openEvent(events.first);
      return;
    }

    final source = festival.sourceUrl;

    if (source == null) {
      return;
    }

    final launched = await launchUrl(
      Uri.parse(source),
      mode: LaunchMode.externalApplication,
    );

    if (!launched && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('externalLinkError'))));
    }
  }

  Future<void> _showNotifications() async {
    final bookings = widget.appState.userBookings;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('notifications')),
        content: bookings.isEmpty
            ? Text(context.tr('notificationsEmpty'))
            : SizedBox(
                width: 360,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: ListView(
                    shrinkWrap: true,
                    children: bookings.map((booking) {
                      final event = widget.appState.eventForBooking(booking);

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.confirmation_number_outlined,
                          color: Color(0xFF722F45),
                        ),
                        title: Text(
                          event?.titleFor(widget.appState.languageCode) ??
                              context.tr('eventUnavailable'),
                        ),
                        subtitle: Text(
                          booking.statusLabelFor(widget.appState.languageCode),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
        actions: [
          if (bookings.isNotEmpty)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                widget.onOpenTickets();
              },
              child: Text(context.tr('myTickets')),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.tr('close')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final events = _filteredEvents(context);

    final upcoming = events
        .where(
          (event) =>
              event.startAt != null && event.startAt!.isAfter(DateTime.now()),
        )
        .toList();

    final festivals = widget.appState.festivals;

    final artists = widget.appState.artists
        .where(
          (artist) => events.any(
            (event) =>
                event.artistIds.contains(artist.id) ||
                event.artist?.toLowerCase() ==
                    artist.nameFor('fr').toLowerCase(),
          ),
        )
        .toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ------------------------------------------------------------
          // HEADER
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 14, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F0E8),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.event_available_rounded,
                      color: Color(0xFF722F45),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TUNIVIBE',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: const Color(0xFF49352D),
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        Text(
                          context.tr('tagline'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),

                  // LANGUAGE
                  PopupMenuButton<String>(
                    tooltip: context.tr('language'),
                    onSelected: widget.appState.setLanguageCode,
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'fr',
                        child: Text('FR · ${context.tr('french')}'),
                      ),
                      PopupMenuItem(
                        value: 'en',
                        child: Text('EN · ${context.tr('english')}'),
                      ),
                      PopupMenuItem(
                        value: 'ar',
                        child: Text('AR · ${context.tr('arabic')}'),
                      ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        widget.appState.languageCode.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFF722F45),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),

                  // NOTIFICATIONS
                  AnimatedBuilder(
                    animation: widget.appState,
                    builder: (context, _) => Badge(
                      isLabelVisible: widget.appState.userBookings.isNotEmpty,
                      label: Text('${widget.appState.userBookings.length}'),
                      child: IconButton(
                        onPressed: _showNotifications,
                        tooltip: context.tr('notifications'),
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                    ),
                  ),

                  // PROFILE
                  IconButton(
                    onPressed: widget.onOpenProfile,
                    tooltip: context.tr('myProfile'),
                    icon: const Icon(Icons.person_outline_rounded),
                  ),
                ],
              ),
            ),
          ),

          // ------------------------------------------------------------
          // WELCOME
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 17, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.appState.name == null
                        ? context.tr('welcome')
                        : '${context.tr('hello')}, '
                              '${widget.appState.name}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF49352D),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('tagline'),
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: const Color(0xFF49352D)),
                  ),
                ],
              ),
            ),
          ),

          // ------------------------------------------------------------
          // BANNER
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F49352D),
                      blurRadius: 22,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // IMAGE
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/events/tunivibe_banner.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const ColoredBox(color: Color(0xFF722F45)),
                      ),
                    ),

                    // WINE GRADIENT
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xE6722F45),
                              Color(0xB3722F45),
                              Color(0x2249352D),
                            ],
                            begin: AlignmentDirectional.centerStart,
                            end: AlignmentDirectional.centerEnd,
                          ),
                        ),
                      ),
                    ),

                    // KILIM PATTERN
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(painter: _KilimPatternPainter()),
                      ),
                    ),

                    // CONTENT
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.tr('bannerEyebrow'),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.tr('bannerTitle'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              height: 1.16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: widget.onBrowseEvents,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF722F45),
                              minimumSize: const Size(0, 42),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                            ),
                            child: Text(context.tr('explore')),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ------------------------------------------------------------
          // SEARCH
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 17, 20, 0),
            sliver: SliverToBoxAdapter(
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _query = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: context.tr('searchEvents'),
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();

                            setState(() {
                              _query = '';
                            });
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            ),
          ),

          // ------------------------------------------------------------
          // CATEGORIES
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            sliver: SliverToBoxAdapter(
              child: _SectionHeading(
                title: context.tr('categories'),
                action: context.tr('seeAll'),
                onTap: widget.onBrowseEvents,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: eventCategories.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = index == 0
                      ? 'Tout'
                      : eventCategories[index - 1];

                  final selected = category == _category;

                  return ChoiceChip(
                    avatar: Icon(
                      category == 'Tout'
                          ? Icons.explore_rounded
                          : iconForCategory(category),
                      size: 17,
                    ),
                    label: Text(
                      category == 'Tout'
                          ? context.tr('all')
                          : context.categoryLabel(category),
                    ),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _category = selected ? 'Tout' : category;
                      });
                    },
                  );
                },
              ),
            ),
          ),

          // ------------------------------------------------------------
          // DISCOVER
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: _SectionHeading(
                title: context.tr('discover'),
                action: context.tr('seeAll'),
                onTap: widget.onBrowseEvents,
              ),
            ),
          ),

          if (events.isEmpty)
            SliverToBoxAdapter(
              child: _InlineEmptyState(
                title: context.tr('noEvents'),
                action: context.tr('clearFilters'),
                onAction: () {
                  setState(() {
                    _query = '';
                    _category = 'Tout';
                    _searchController.clear();
                  });
                },
              ),
            )
          else
            SliverToBoxAdapter(child: _eventCarousel(events.take(4).toList())),

          // ------------------------------------------------------------
          // FESTIVALS
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: _SectionHeading(
                title: context.tr('festivalsTunisia'),
                action: context.tr('seeAll'),
                onTap: widget.onBrowseEvents,
              ),
            ),
          ),

          if (festivals.isEmpty)
            SliverToBoxAdapter(
              child: _InlineEmptyState(
                title: context.tr('noVerifiedFestivals'),
              ),
            )
          else
            SliverToBoxAdapter(
              child: SizedBox(
                height: 184,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: festivals.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final festival = festivals[index];

                    return _FestivalCard(
                      festival: festival,
                      languageCode: widget.appState.languageCode,
                      onTap: () => _openFestival(festival),
                    );
                  },
                ),
              ),
            ),

          // ------------------------------------------------------------
          // UPCOMING
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: _SectionHeading(
                title: context.tr('upcoming'),
                action: context.tr('seeAll'),
                onTap: widget.onBrowseEvents,
              ),
            ),
          ),

          if (upcoming.isEmpty)
            SliverToBoxAdapter(
              child: _InlineEmptyState(title: context.tr('noUpcoming')),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              sliver: SliverList.separated(
                itemCount: upcoming.length > 3 ? 3 : upcoming.length,
                itemBuilder: (context, index) {
                  return EventCard(
                    event: upcoming[index],
                    appState: widget.appState,
                    onTap: () => _openEvent(upcoming[index]),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(height: 10),
              ),
            ),

          // ------------------------------------------------------------
          // NEARBY
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: _SectionHeading(
                title: context.tr('nearby'),
                action: context.tr('chooseRegion'),
                onTap: widget.onBrowseEvents,
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: DropdownButtonFormField<String>(
                initialValue: _governorate ?? 'all',
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.tr('governorate'),
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(context.tr('allRegions')),
                  ),
                  ...governorates.map(
                    (governorate) => DropdownMenuItem(
                      value: governorate,
                      child: Text(context.governorateLabel(governorate)),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _governorate = value == 'all' ? null : value;
                  });
                },
              ),
            ),
          ),

          if (_governorate == null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: Text(
                  context.tr('nearbyHint'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),

          if (_governorate != null) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              sliver:
                  events
                      .where((event) => event.governorate == _governorate)
                      .isEmpty
                  ? SliverToBoxAdapter(
                      child: _InlineEmptyState(
                        title: context.tr('noRegionalEvents'),
                        action: context.tr('explore'),
                        onAction: widget.onBrowseEvents,
                      ),
                    )
                  : SliverList.separated(
                      itemCount: events
                          .where((event) => event.governorate == _governorate)
                          .length,
                      itemBuilder: (context, index) {
                        final regionalEvents = events
                            .where((event) => event.governorate == _governorate)
                            .toList();

                        return EventCard(
                          event: regionalEvents[index],
                          appState: widget.appState,
                          onTap: () => _openEvent(regionalEvents[index]),
                        );
                      },
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                    ),
            ),
          ],

          // ------------------------------------------------------------
          // ARTISTS
          // ------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: _SectionHeading(
                title: context.tr('artistsToDiscover'),
                action: context.tr('seeAll'),
                onTap: widget.onBrowseEvents,
              ),
            ),
          ),

          if (artists.isEmpty)
            SliverToBoxAdapter(
              child: _InlineEmptyState(title: context.tr('noVerifiedArtists')),
            )
          else
            SliverToBoxAdapter(
              child: SizedBox(
                height: 154,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: artists.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final artist = artists[index];

                    final event = events.firstWhere(
                      (item) =>
                          item.artistIds.contains(artist.id) ||
                          item.artist?.toLowerCase() ==
                              artist.nameFor('fr').toLowerCase(),
                    );

                    return _ArtistCard(
                      name: artist.nameFor(widget.appState.languageCode),
                      role: artist.roleFor(widget.appState.languageCode),
                      photoAsset: artist.photoAsset,
                      onTap: () => _openEvent(event),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _eventCarousel(List<Event> events) {
    return SizedBox(
      height: 270,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: events.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          return EventCard(
            event: events[index],
            appState: widget.appState,
            compact: true,
            onTap: () => _openEvent(events[index]),
          );
        },
      ),
    );
  }
}

// ============================================================================
// KILIM PATTERN
// ============================================================================

class _KilimPatternPainter extends CustomPainter {
  const _KilimPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x30F7F0E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const spacing = 38.0;

    for (var x = 18.0; x < size.width; x += spacing) {
      for (var y = 18.0; y < size.height; y += spacing) {
        final diamond = Path()
          ..moveTo(x, y - 9)
          ..lineTo(x + 9, y)
          ..lineTo(x, y + 9)
          ..lineTo(x - 9, y)
          ..close();

        canvas.drawPath(diamond, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _KilimPatternPainter oldDelegate) {
    return false;
  }
}

// ============================================================================
// SECTION HEADING
// ============================================================================

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF49352D),
            ),
          ),
        ),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }
}

// ============================================================================
// FESTIVAL CARD
// ============================================================================

class _FestivalCard extends StatelessWidget {
  const _FestivalCard({
    required this.festival,
    required this.languageCode,
    required this.onTap,
  });

  final Festival festival;
  final String languageCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 252,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                festival.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: Color(0xFF722F45)),
              ),

              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00722F45), Color(0xE649352D)],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      festival.nameFor(languageCode),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${context.governorateLabel(festival.governorate)} · '
                      '${festival.dateLabelFor(languageCode)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ARTIST CARD
// ============================================================================

class _ArtistCard extends StatelessWidget {
  const _ArtistCard({
    required this.name,
    required this.role,
    required this.photoAsset,
    required this.onTap,
  });

  final String name;
  final String role;
  final String? photoAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 136,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 31,
                  backgroundColor: const Color(0xFFF7F0E8),
                  foregroundImage: photoAsset == null
                      ? null
                      : AssetImage(photoAsset!),
                  child: photoAsset == null
                      ? const Icon(
                          Icons.person_rounded,
                          color: Color(0xFFD6A044),
                          size: 30,
                        )
                      : null,
                ),
                const Spacer(),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// EMPTY STATE
// ============================================================================

class _InlineEmptyState extends StatelessWidget {
  const _InlineEmptyState({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: Color(0xFFD6A044)),
              const SizedBox(width: 10),
              Expanded(child: Text(title)),
              if (action != null && onAction != null)
                TextButton(onPressed: onAction, child: Text(action!)),
            ],
          ),
        ),
      ),
    );
  }
}
