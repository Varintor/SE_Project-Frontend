import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/features/petto/domain/petto_models.dart';
import 'package:se_project_frontend/src/features/petto/presentation/petto_formatters.dart';
import 'package:se_project_frontend/src/features/petto/presentation/widgets/petto_widgets.dart';
import 'package:se_project_frontend/src/features/petto/theme/petto_tokens.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.pets,
    required this.events,
    required this.onAddEvent,
    required this.onDeleteEvent,
  });

  final List<PetProfile> pets;
  final List<PetEvent> events;
  final ValueChanged<PetEvent> onAddEvent;
  final ValueChanged<int> onDeleteEvent;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final today = dateOnly(DateTime.now());
    _displayedMonth = DateTime(today.year, today.month);
    _selectedDate = today;
  }

  List<PetEvent> _eventsOn(DateTime day) {
    return widget.events.where((event) => isSameDay(event.date, day)).toList();
  }

  List<PetEvent> get _upcoming {
    final today = dateOnly(DateTime.now());
    final events =
        widget.events
            .where((event) => !dateOnly(event.date).isBefore(today))
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return events.take(5).toList();
  }

  void _openAddEventSheet() {
    final titleController = TextEditingController();
    final noteController = TextEditingController();
    final timeController = TextEditingController(text: '10:00');
    var selectedType = PetEventType.vet;
    var selectedPet = widget.pets.first.name;
    DateTime selectedDate = _selectedDate;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: PettoColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'New Appointment',
                              style: PettoTextStyles.heading(
                                PettoColors.ink0,
                                size: 22,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: PetEventType.values.map((type) {
                          final selected = selectedType == type;
                          final color = eventTypeColor(type);
                          return InkWell(
                            onTap: () =>
                                setModalState(() => selectedType = type),
                            borderRadius: BorderRadius.circular(12),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? eventTypeSurface(type)
                                    : PettoColors.cream1,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected ? color : PettoColors.cream2,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    eventTypeIcon(type),
                                    size: 16,
                                    color: selected ? color : PettoColors.ink3,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    eventTypeLabel(type).split(' ').first,
                                    style: PettoTextStyles.body(
                                      selected ? color : PettoColors.ink2,
                                      size: 12,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: titleController,
                        decoration: const InputDecoration(labelText: 'Title'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedPet,
                        decoration: const InputDecoration(labelText: 'For'),
                        items: widget.pets
                            .map(
                              (pet) => DropdownMenuItem(
                                value: pet.name,
                                child: Text(pet.name),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setModalState(() => selectedPet = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: selectedDate,
                                  firstDate: DateTime.now().subtract(
                                    const Duration(days: 365),
                                  ),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365 * 2),
                                  ),
                                );
                                if (picked != null) {
                                  setModalState(() => selectedDate = picked);
                                }
                              },
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Date',
                                ),
                                child: Text(
                                  formatShortDate(selectedDate),
                                  style: PettoTextStyles.body(
                                    PettoColors.ink0,
                                    size: 14,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: timeController,
                              decoration: const InputDecoration(
                                labelText: 'Time',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: noteController,
                        decoration: const InputDecoration(labelText: 'Notes'),
                      ),
                      const SizedBox(height: 18),
                      PettoButton(
                        label: 'Add Appointment',
                        onPressed: () {
                          if (titleController.text.trim().isEmpty) {
                            return;
                          }
                          widget.onAddEvent(
                            PetEvent(
                              id: DateTime.now().millisecondsSinceEpoch,
                              date: selectedDate,
                              title: titleController.text.trim(),
                              petName: selectedPet,
                              type: selectedType,
                              note: noteController.text.trim(),
                              time: timeController.text.trim().isEmpty
                                  ? '10:00'
                                  : timeController.text.trim(),
                            ),
                          );
                          Navigator.of(context).pop();
                        },
                        fullWidth: true,
                        color: eventTypeColor(selectedType),
                        icon: Icons.event_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openDetail(PetEvent event) {
    final color = eventTypeColor(event.type);
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: PettoColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: eventTypeSurface(event.type),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(eventTypeIcon(event.type), color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: PettoTextStyles.heading(
                        PettoColors.ink0,
                        size: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        PettoPill(
                          label: eventTypeLabel(event.type),
                          background: eventTypeSurface(event.type),
                          foreground: color,
                        ),
                        PettoPill(
                          label: event.petName,
                          background: color.withOpacity(.10),
                          foreground: color,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InfoRow(
                label: 'Date',
                value: formatFullDate(event.date),
                icon: Icons.event_rounded,
              ),
              InfoRow(
                label: 'Time',
                value: event.time,
                icon: Icons.schedule_rounded,
              ),
              InfoRow(
                label: 'Note',
                value: event.note.isEmpty ? '—' : event.note,
                icon: Icons.description_outlined,
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Row(
              children: [
                Expanded(
                  child: PettoButton(
                    label: 'Delete',
                    onPressed: () {
                      widget.onDeleteEvent(event.id);
                      Navigator.of(context).pop();
                    },
                    outline: true,
                    color: PettoColors.terra,
                    compact: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PettoButton(
                    label: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    compact: true,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = context.pettoCompact;
    final horizontalPadding = compact ? 16.0 : 20.0;
    final firstDay = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(
      _displayedMonth.year,
      _displayedMonth.month,
    );
    final leadingEmpty = firstDay.weekday % 7;
    final selectedEvents = _eventsOn(_selectedDate);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        compact ? 24 : 32,
        horizontalPadding,
        120,
      ),
      children: [
        PettoReveal(
          delay: const Duration(milliseconds: 70),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EyebrowText('Plan & Track'),
                    SizedBox(height: 6),
                    Text('Calendar', style: TextStyle()),
                  ],
                ),
              ),
              PettoButton(
                label: 'Add',
                onPressed: _openAddEventSheet,
                compact: true,
                icon: Icons.add_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PettoReveal(
          delay: const Duration(milliseconds: 140),
          child: Text(
            'Calendar',
            style: PettoTextStyles.display(
              PettoColors.ink0,
              size: compact ? 26 : 30,
            ),
          ),
        ),
        PettoReveal(
          delay: const Duration(milliseconds: 210),
          child: Row(
            children: [
              IconButton.filledTonal(
                onPressed: () {
                  setState(() {
                    _displayedMonth = DateTime(
                      _displayedMonth.year,
                      _displayedMonth.month - 1,
                    );
                  });
                },
                style: IconButton.styleFrom(
                  backgroundColor: PettoColors.white,
                  foregroundColor: PettoColors.ink1,
                  side: const BorderSide(color: PettoColors.cream2, width: 1.4),
                ),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .18),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      formatMonthYear(_displayedMonth),
                      key: ValueKey(
                        '${_displayedMonth.year}-${_displayedMonth.month}',
                      ),
                      style: PettoTextStyles.heading(
                        PettoColors.ink0,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton.filledTonal(
                onPressed: () {
                  setState(() {
                    _displayedMonth = DateTime(
                      _displayedMonth.year,
                      _displayedMonth.month + 1,
                    );
                  });
                },
                style: IconButton.styleFrom(
                  backgroundColor: PettoColors.white,
                  foregroundColor: PettoColors.ink1,
                  side: const BorderSide(color: PettoColors.cream2, width: 1.4),
                ),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PettoReveal(
          delay: const Duration(milliseconds: 290),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PettoColors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: PettoColors.cream2, width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: PettoColors.shadow,
                  blurRadius: 12,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                      .map(
                        (day) => Expanded(
                          child: Center(
                            child: Text(
                              day,
                              style: PettoTextStyles.body(
                                PettoColors.ink3,
                                size: 10,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: leadingEmpty + daysInMonth,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemBuilder: (context, index) {
                    if (index < leadingEmpty) {
                      return const SizedBox.shrink();
                    }

                    final dayNumber = index - leadingEmpty + 1;
                    final currentDay = DateTime(
                      _displayedMonth.year,
                      _displayedMonth.month,
                      dayNumber,
                    );
                    final isSelected = isSameDay(currentDay, _selectedDate);
                    final isToday = isSameDay(currentDay, DateTime.now());
                    final events = _eventsOn(currentDay);

                    return InkWell(
                      onTap: () => setState(() => _selectedDate = currentDay),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? PettoColors.amber
                              : (isToday
                                    ? PettoColors.amberPale
                                    : Colors.transparent),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNumber',
                              style: PettoTextStyles.body(
                                isSelected
                                    ? PettoColors.white
                                    : (isToday
                                          ? PettoColors.amber
                                          : PettoColors.ink1),
                                size: 13,
                                weight: isSelected || isToday
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (events.isNotEmpty)
                              Wrap(
                                spacing: 2,
                                children: events.take(3).map((event) {
                                  return Container(
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? PettoColors.white
                                          : eventTypeColor(event.type),
                                      shape: BoxShape.circle,
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        PettoReveal(
          delay: const Duration(milliseconds: 360),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${monthNames[_selectedDate.month - 1]} ${_selectedDate.day}',
                  style: PettoTextStyles.heading(PettoColors.ink0, size: 18),
                ),
              ),
              PettoButton(
                label: 'Add',
                onPressed: _openAddEventSheet,
                compact: true,
                outline: true,
                icon: Icons.add_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (selectedEvents.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PettoColors.cream1,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                'No events today. Tap Add to schedule one.',
                style: PettoTextStyles.body(PettoColors.ink3, size: 13),
              ),
            ),
          )
        else
          ...selectedEvents.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: EventTile(event: event, onTap: () => _openDetail(event)),
            ),
          ),
        const SizedBox(height: 22),
        PettoReveal(
          delay: const Duration(milliseconds: 430),
          child: Row(
            children: [
              const Icon(
                Icons.event_rounded,
                size: 16,
                color: PettoColors.ink2,
              ),
              const SizedBox(width: 6),
              Text(
                'Upcoming',
                style: PettoTextStyles.heading(PettoColors.ink0, size: 17),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_upcoming.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: PettoColors.duskPale,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PettoColors.duskBorder),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  color: PettoColors.dusk,
                  size: 36,
                ),
                const SizedBox(height: 10),
                Text(
                  'All clear!',
                  style: PettoTextStyles.heading(PettoColors.dusk, size: 16),
                ),
              ],
            ),
          )
        else
          ..._upcoming.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: EventTile(
                event: event,
                onTap: () => _openDetail(event),
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatRelativeDay(event.date),
                      style: PettoTextStyles.body(
                        event.date
                                    .difference(dateOnly(DateTime.now()))
                                    .inDays <=
                                1
                            ? PettoColors.terra
                            : PettoColors.ink3,
                        size: 11,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      formatShortDate(event.date),
                      style: PettoTextStyles.body(
                        PettoColors.ink3,
                        size: 10,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
