import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'slot_selection_widget.dart';

class TurfDetailsScreen extends ConsumerStatefulWidget {
  final String turfId;
  const TurfDetailsScreen({super.key, required this.turfId});

  @override
  ConsumerState<TurfDetailsScreen> createState() => _TurfDetailsScreenState();
}

class _TurfDetailsScreenState extends ConsumerState<TurfDetailsScreen> {
  Turf? _turf;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  void _fetchDetails() async {
    final turf = await ref.read(turfControllerProvider.notifier).getTurfById(widget.turfId);
    if (mounted) {
      setState(() {
        _turf = turf;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_turf == null) return const Scaffold(body: Center(child: Text('Turf not found')));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 250,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(_turf!.name, style: const TextStyle(shadows: [Shadow(color: Colors.black, blurRadius: 4)])),
              background: Container(color: Colors.grey), // TODO: Image
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _turf!.location,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                      ),
                      Text(
                        '\u20B9${_turf!.pricePerHour}/hr',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('About', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(_turf!.description ?? 'No description available', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 32),
                  
                  SlotSelectionWidget(
                    turf: _turf!,
                    onSlotSelected: (start, date) {
                      setState(() {
                         // We can store selection here if needed, or just let widget handle it
                         // For now, simpler to just trigger booking from a button that checks widget state?
                         // Or better: Pass selection up.
                      });
                      // Easier: Let SlotSelectionWidget notify us, store in local state.
                      _selectedDate = date;
                      _selectedStartTime = start;
                    },
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (_selectedStartTime == null || _isBooking) ? null : _bookSlot,
                      child: _isBooking 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator()) 
                        : const Text('Book Now'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  DateTime _selectedDate = DateTime.now();
  String? _selectedStartTime;
  bool _isBooking = false;

  void _bookSlot() async {
    if (_selectedStartTime == null) return;
    setState(() => _isBooking = true);

    try {
       final startTimeInt = int.parse(_selectedStartTime!.split(':')[0]);
       final endTimeInt = startTimeInt + 1;
       final endTime = '${endTimeInt.toString().padLeft(2, '0')}:00';
       
       // Create Booking
       final data = {
         'turfId': widget.turfId,
         'bookingDate': _selectedDate.toIso8601String(),
         'startTime': _selectedStartTime,
         'endTime': endTime,
         'totalAmount': _turf!.pricePerHour.toString(),
       };

       await ref.read(bookingControllerProvider.notifier).createBooking(data);

       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking Requested!')));
         context.pop(); // Go back
       }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }
  }
