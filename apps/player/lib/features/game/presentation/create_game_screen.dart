import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CreateGameScreen extends ConsumerStatefulWidget {
  const CreateGameScreen({super.key});

  @override
  ConsumerState<CreateGameScreen> createState() => _CreateGameScreenState();
}

class _CreateGameScreenState extends ConsumerState<CreateGameScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedTurfId;
  DateTime _date = DateTime.now();
  final _startTimeCtrl = TextEditingController(text: '18:00');
  final _endTimeCtrl = TextEditingController(text: '19:00');
  final _playersCtrl = TextEditingController(text: '10');
  
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final turfsAsync = ref.watch(turfControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Host a Game')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              turfsAsync.when(
                data: (turfs) => DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Select Turf'),
                  items: turfs.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
                  onChanged: (v) => setState(() => _selectedTurfId = v),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, s) => Text('Error loading turfs: $e'),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text('Date: ${_date.toString().split(' ')[0]}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startTimeCtrl,
                      decoration: const InputDecoration(labelText: 'Start Time (HH:MM)'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _endTimeCtrl,
                      decoration: const InputDecoration(labelText: 'End Time (HH:MM)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _playersCtrl,
                decoration: const InputDecoration(labelText: 'Total Players Needed'),
                keyboardType: TextInputType.number,
                 validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading ? const CircularProgressIndicator() : const Text('Create Game'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() async {
    if (_formKey.currentState!.validate() && _selectedTurfId != null) {
      setState(() => _isLoading = true);
      try {
        final data = {
            'turfId': _selectedTurfId,
            'date': _date.toIso8601String(),
            'startTime': _startTimeCtrl.text,
            'endTime': _endTimeCtrl.text,
            'neededPlayers': _playersCtrl.text,
        };
        await ref.read(gameControllerProvider.notifier).createGame(data);
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Game Created!')));
           context.pop();
        }
      } catch (e) {
          if (mounted) {
             ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
          }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }
}
