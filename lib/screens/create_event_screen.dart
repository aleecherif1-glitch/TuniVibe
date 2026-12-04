import 'package:flutter/material.dart';

import '../app.dart';
import '../data/catalog.dart';
import '../l10n/app_strings.dart';
import '../models/event.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({required this.appState, super.key});

  final TuniVibeState appState;

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _venueController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _priceController = TextEditingController();
  final _organizerController = TextEditingController();
  String _governorate = governorates.first;
  String _category = eventCategories.first;
  String? _imageAsset = eventArtworkAssets.first;
  DateTime? _eventDate;
  TimeOfDay? _eventTime;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _venueController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _priceController.dispose();
    _organizerController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDate: _eventDate ?? DateTime.now(),
    );
    if (selected == null) return;
    setState(() {
      _eventDate = selected;
      _dateController.text =
          '${selected.day.toString().padLeft(2, '0')}/${selected.month.toString().padLeft(2, '0')}/${selected.year}';
    });
  }

  Future<void> _selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _eventTime ?? TimeOfDay.now(),
    );
    if (selected == null) return;
    setState(() {
      _eventTime = selected;
      _timeController.text =
          '${selected.hour.toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _saveEvent() async {
    if (!_formKey.currentState!.validate()) return;
    final priceText = _priceController.text.trim().replaceAll(',', '.');
    final price = priceText.isEmpty ? null : double.parse(priceText);
    await widget.appState.addEvent(
      Event(
        id: 'local-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleController.text.trim(),
        category: _category,
        date: _dateController.text.trim().isEmpty
            ? 'Dates à confirmer'
            : _dateController.text.trim(),
        time: _timeController.text.trim().isEmpty
            ? 'À confirmer'
            : _timeController.text.trim(),
        location: _venueController.text.trim().isEmpty
            ? 'Lieu à confirmer'
            : _venueController.text.trim(),
        governorate: _governorate,
        price: price,
        description: _descriptionController.text.trim().isEmpty
            ? context.tr('descriptionToConfirm')
            : _descriptionController.text.trim(),
        colors: colorsForCategory(_category),
        icon: iconForCategory(_category),
        attendees: 'Disponibilité à confirmer',
        organizer: _organizerController.text.trim().isEmpty
            ? 'Organisateur à confirmer'
            : _organizerController.text.trim(),
        imageAsset: _imageAsset,
        startAt: _eventDate == null
            ? null
            : DateTime(
                _eventDate!.year,
                _eventDate!.month,
                _eventDate!.day,
                _eventTime?.hour ?? 0,
                _eventTime?.minute ?? 0,
              ),
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.tr('eventAdded'))));
  }

  @override
  Widget build(BuildContext context) {
    final imageAssets = eventArtworkAssets;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('createTitle'))),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Text(
                context.tr('createDescription'),
                style: TextStyle(color: Color(0xFF1F2937), height: 1.4),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: context.tr('eventName')),
                validator: (value) => value == null || value.trim().isEmpty
                    ? context.tr('requiredName')
                    : null,
              ),
              const SizedBox(height: 13),
              DropdownButtonFormField<String>(
                initialValue: _governorate,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.tr('governorate'),
                ),
                items: governorates
                    .map(
                      (governorate) => DropdownMenuItem(
                        value: governorate,
                        child: Text(context.governorateLabel(governorate)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _governorate = value);
                },
              ),
              const SizedBox(height: 13),
              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.tr('category')),
                items: eventCategories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(context.categoryLabel(category)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 13),
              DropdownButtonFormField<String>(
                initialValue: _imageAsset,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.tr('localImage'),
                ),
                items: imageAssets
                    .asMap()
                    .entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.value,
                        child: Text('${context.tr('photo')} ${entry.key + 1}'),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _imageAsset = value),
              ),
              const SizedBox(height: 13),
              TextFormField(
                controller: _descriptionController,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: context.tr('description'),
                ),
              ),
              const SizedBox(height: 13),
              TextFormField(
                controller: _venueController,
                decoration: InputDecoration(
                  labelText: context.tr('venue'),
                  hintText: context.tr('venueToConfirm'),
                ),
              ),
              const SizedBox(height: 13),
              LayoutBuilder(
                builder: (context, constraints) {
                  final dateField = TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    onTap: _selectDate,
                    decoration: InputDecoration(
                      labelText:
                          '${context.tr('date')} (${context.tr('optional')})',
                      hintText: context.tr('dateToConfirm'),
                    ),
                  );
                  final timeField = TextFormField(
                    controller: _timeController,
                    readOnly: true,
                    onTap: _selectTime,
                    decoration: InputDecoration(
                      labelText:
                          '${context.tr('time')} (${context.tr('optional')})',
                      hintText: context.tr('timeToConfirm'),
                    ),
                  );
                  if (constraints.maxWidth < 430) {
                    return Column(
                      children: [
                        dateField,
                        const SizedBox(height: 13),
                        timeField,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: dateField),
                      const SizedBox(width: 10),
                      Expanded(child: timeField),
                    ],
                  );
                },
              ),
              const SizedBox(height: 13),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: context.tr('priceTnd'),
                  hintText: context.tr('priceHint'),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final amount = double.tryParse(
                    value.trim().replaceAll(',', '.'),
                  );
                  return amount == null || amount < 0
                      ? context.tr('priceInvalid')
                      : null;
                },
              ),
              const SizedBox(height: 13),
              TextFormField(
                controller: _organizerController,
                decoration: InputDecoration(
                  labelText: context.tr('organizer'),
                  hintText: context.tr('organizerToConfirm'),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saveEvent,
                icon: const Icon(Icons.add_rounded),
                label: Text(context.tr('addToList')),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
