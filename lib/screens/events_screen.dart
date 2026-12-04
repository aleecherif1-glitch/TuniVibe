import 'package:flutter/material.dart';

import '../app.dart';
import '../data/catalog.dart';
import '../l10n/app_strings.dart';
import '../models/event.dart';
import '../widgets/event_card.dart';
import 'create_event_screen.dart';
import 'event_detail_screen.dart';

enum EventSortOption { dateSoonest, category, proximity }

class EventsScreen extends StatefulWidget {
  const EventsScreen({required this.appState, super.key});

  final TuniVibeState appState;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _searchController = TextEditingController();
  String _category = 'Tout';
  String _governorate = 'Toutes les régions';
  String _query = '';
  DateTimeRange? _dateRange;
  String _festivalId = 'all';
  EventSortOption _sortOption = EventSortOption.dateSoonest;

  List<Event> get _events {
    final languageCode = Localizations.localeOf(context).languageCode;
    final events = widget.appState.events.where((event) {
      final categoryMatch = _category == 'Tout' || event.category == _category;
      final proximitySort = _sortOption == EventSortOption.proximity;
      final governorateMatch =
          _governorate == 'Toutes les régions' ||
          proximitySort ||
          event.governorate == _governorate;
      final queryMatch =
          _query.isEmpty ||
          event.titleFor(languageCode).toLowerCase().contains(_query) ||
          event.titleTranslations.values.any(
            (title) => title.toLowerCase().contains(_query),
          ) ||
          widget.appState
              .artistsForEvent(event)
              .any(
                (artist) =>
                    artist.nameFor(languageCode).toLowerCase().contains(_query),
              ) ||
          event.locationFor(languageCode).toLowerCase().contains(_query) ||
          event.governorate.toLowerCase().contains(_query);
      final dateMatch =
          _dateRange == null ||
          (event.startAt != null &&
              !event.startAt!.isBefore(_dateRange!.start) &&
              !event.startAt!.isAfter(
                DateTime(
                  _dateRange!.end.year,
                  _dateRange!.end.month,
                  _dateRange!.end.day,
                  23,
                  59,
                  59,
                ),
              ));
      final festivalMatch =
          _festivalId == 'all' || event.festivalId == _festivalId;
      return categoryMatch &&
          governorateMatch &&
          queryMatch &&
          dateMatch &&
          festivalMatch;
    }).toList();
    events.sort(_compareEvents);
    return events;
  }

  int _compareEvents(Event left, Event right) {
    switch (_sortOption) {
      case EventSortOption.dateSoonest:
        final leftDate = left.startAt;
        final rightDate = right.startAt;
        if (leftDate == null && rightDate != null) return 1;
        if (leftDate != null && rightDate == null) return -1;
        if (leftDate == null || rightDate == null) return 0;
        return leftDate.compareTo(rightDate);
      case EventSortOption.category:
        return left.category.compareTo(right.category);
      case EventSortOption.proximity:
        if (_governorate == 'Toutes les régions') return 0;
        final leftRegion = left.governorate == _governorate ? 0 : 1;
        final rightRegion = right.governorate == _governorate ? 0 : 1;
        final regionOrder = leftRegion.compareTo(rightRegion);
        return regionOrder == 0
            ? left.governorate.compareTo(right.governorate)
            : regionOrder;
    }
  }

  void _openEvent(Event event) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            EventDetailScreen(event: event, appState: widget.appState),
      ),
    );
  }

  Future<void> _openCreateEvent() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreateEventScreen(appState: widget.appState),
      ),
    );
  }

  Future<void> _selectDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: _dateRange,
    );
    if (range != null) setState(() => _dateRange = range);
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _category = 'Tout';
      _governorate = 'Toutes les régions';
      _query = '';
      _dateRange = null;
      _festivalId = 'all';
      _sortOption = EventSortOption.dateSoonest;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = _events;
    final languageCode = Localizations.localeOf(context).languageCode;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('events'),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: _openCreateEvent,
                  tooltip: context.tr('createEvent'),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              context.tr('eventsSubtitle'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
            child: DropdownButtonFormField<String>(
              initialValue: _governorate,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.tr('governorate'),
                prefixIcon: const Icon(Icons.place_outlined),
              ),
              items: [
                DropdownMenuItem(
                  value: 'Toutes les régions',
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
                if (value != null) setState(() => _governorate = value);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: context.tr('searchEvents'),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
              scrollDirection: Axis.horizontal,
              itemCount: eventCategories.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final category = index == 0
                    ? 'Tout'
                    : eventCategories[index - 1];
                final selected = _category == category;
                return ChoiceChip(
                  label: Text(
                    category == 'Tout'
                        ? context.tr('all')
                        : context.categoryLabel(category),
                  ),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _category = selected ? 'Tout' : category),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectDateRange,
                    icon: const Icon(Icons.date_range_rounded, size: 18),
                    label: Text(
                      _dateRange == null
                          ? context.tr('dateFilter')
                          : '${_dateLabel(_dateRange!.start)} – ${_dateLabel(_dateRange!.end)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _resetFilters,
                  child: Text(context.tr('clearFilters')),
                ),
              ],
            ),
          ),
          ExpansionTile(
            title: Text(context.tr('filtersAndSort')),
            childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _festivalId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.tr('sortFestival'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(context.tr('allFestivals')),
                  ),
                  ...widget.appState.festivals.map(
                    (festival) => DropdownMenuItem(
                      value: festival.id,
                      child: Text(festival.nameFor(languageCode)),
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _festivalId = value);
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<EventSortOption>(
                initialValue: _sortOption,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.tr('sortBy'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: EventSortOption.dateSoonest,
                    child: Text(context.tr('sortDate')),
                  ),
                  DropdownMenuItem(
                    value: EventSortOption.category,
                    child: Text(context.tr('sortCategory')),
                  ),
                  DropdownMenuItem(
                    value: EventSortOption.proximity,
                    child: Text(context.tr('sortProximity')),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _sortOption = value);
                },
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              '${events.length} ${context.tr('events').toLowerCase()}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        color: Color(0xFFD97706),
                        size: 34,
                      ),
                      const SizedBox(height: 10),
                      Text(context.tr('noEvents'), textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _resetFilters,
                        child: Text(context.tr('clearFilters')),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...events.map(
              (event) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 5, 20, 5),
                child: EventCard(
                  event: event,
                  appState: widget.appState,
                  onTap: () => _openEvent(event),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
