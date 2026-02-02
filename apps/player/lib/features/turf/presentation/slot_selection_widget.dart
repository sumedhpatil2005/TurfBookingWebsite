import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SlotSelectionWidget extends ConsumerStatefulWidget {
  final Turf turf;
  final Function(String? startTime, DateTime date) onSlotSelected;

  const SlotSelectionWidget({super.key, required this.turf, required this.onSlotSelected});

  @override
  ConsumerState<SlotSelectionWidget> createState() => _SlotSelectionWidgetState();
}

class _SlotSelectionWidgetState extends ConsumerState<SlotSelectionWidget> {
  DateTime _selectedDate = DateTime.now();
  List<Booking> _bookedSlots = [];
  bool _isLoading = false;
  String? _selectedStartTime;

  // Assuming fixed slots 06:00 to 23:00 for MVP
  // Ideally, use widget.turf.slots logic if implemented
  final List<String> _allSlots = List.generate(17, (index) {
    final hour = index + 6;
    return '${hour.toString().padLeft(2, '0')}:00';
  });

  @override
  void initState() {
    super.initState();
    _fetchAvailability();
  }

  void _fetchAvailability() async {
    setState(() => _isLoading = true);
    final bookings = await ref.read(bookingControllerProvider.notifier)
        .getBookingsForTurf(widget.turf.id, _selectedDate);
    setState(() {
      _bookedSlots = bookings;
      _isLoading = false;
      _selectedStartTime = null; // Reset selection on date change
    });
    widget.onSlotSelected(null, _selectedDate);
  }

  bool _isBooked(String time) {
    // Check if time matches any booking startTime
    // Simple exact match logic
    return _bookedSlots.any((b) => b.startTime == time);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Date', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 7, // Next 7 days
            itemBuilder: (context, index) {
              final date = DateTime.now().add(Duration(days: index));
              final isSelected = date.day == _selectedDate.day && date.month == _selectedDate.month;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text('${date.day}/${date.month}'),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedDate = date);
                      _fetchAvailability();
                    }
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        const Text('Select Slot', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allSlots.map((time) {
                  final isBooked = _isBooked(time);
                  final isSelected = _selectedStartTime == time;
                  return ChoiceChip(
                    label: Text(time),
                    selected: isSelected,
                    onSelected: isBooked
                        ? null // Disabled
                        : (selected) {
                            setState(() => _selectedStartTime = selected ? time : null);
                            widget.onSlotSelected(_selectedStartTime, _selectedDate);
                          },
                    disabledColor: Colors.red.withOpacity(0.3),
                    selectedColor: Theme.of(context).colorScheme.primary,
                  );
                }).toList(),
              ),
      ],
    );
  }
}
