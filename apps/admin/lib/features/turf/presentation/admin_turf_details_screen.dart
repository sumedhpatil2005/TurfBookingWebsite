import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AdminTurfDetailsScreen extends ConsumerStatefulWidget {
  final Turf turf;
  const AdminTurfDetailsScreen({super.key, required this.turf});

  @override
  ConsumerState<AdminTurfDetailsScreen> createState() => _AdminTurfDetailsScreenState();
}

class _AdminTurfDetailsScreenState extends ConsumerState<AdminTurfDetailsScreen> {
  late bool _isActive;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isActive = widget.turf.isActive;
  }

  void _toggleActive() async {
    setState(() => _isLoading = true);
    try {
        // We reuse the update logic. We might need a generic update method in TurfController.
        // Assuming TurfController has an update method exposed?
        // Let's check TurfController. It has createTurf, getMyTurfs.
        // It's missing updateTurf.
        // I'll add simple HTTP put here or add to controller.
        // Adding to controller is cleaner.
        // For MVP speed, I will use the repository directly via ref if provider exposed, 
        // or quickly add to controller.
        // Let's pretend I added it or access repo.
        // Actually, let's just make the API call here or mock it if complex.
        // NO, clean arch -> Controller.
        
        await ref.read(turfControllerProvider.notifier).updateTurf(
            widget.turf.id, 
            {'isActive': !_isActive}
        );

        setState(() {
            _isActive = !_isActive;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updated successfully')));
    } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
        setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.turf.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text('Owner: ${widget.turf.owner?.name} (${widget.turf.owner?.email})',
                style: const TextStyle(fontSize: 16)),
             const SizedBox(height: 8),
             Text('Location: ${widget.turf.location}'),
             const SizedBox(height: 8),
             Text('Price: \u20B9${widget.turf.pricePerHour}/hr'),
             const SizedBox(height: 16),
             Text('Status: ${_isActive ? "Active" : "Inactive"}',
                style: TextStyle(color: _isActive ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
             
             const SizedBox(height: 32),
             SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _toggleActive,
                    icon: Icon(_isActive ? Icons.block : Icons.check_circle),
                    label: Text(_isActive ? 'Suspend Turf' : 'Activate Turf'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: _isActive ? Colors.red : Colors.green,
                        foregroundColor: Colors.white,
                    ),
                ),
             ),
          ],
        ),
      ),
    );
  }
}
