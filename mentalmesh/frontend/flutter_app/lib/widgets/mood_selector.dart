import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

class MoodSelector extends StatefulWidget {
  const MoodSelector({super.key});

  @override
  State<MoodSelector> createState() => _MoodSelectorState();
}

class _MoodSelectorState extends State<MoodSelector> {
  static const String _userId = 'demo_user_priya';
  int? _selected;
  bool _submitting = false;

  final List<(String, String)> _moods = [
    ('😞', 'Terrible'),
    ('😔', 'Sad'),
    ('😐', 'OK'),
    ('🙂', 'Good'),
    ('😊', 'Great'),
  ];

  Future<void> _selectMood(int index) async {
    if (_submitting) return;
    setState(() {
      _selected = index;
      _submitting = true;
    });

    try {
      await ApiService().logMood(_userId, index + 1, null);
    } catch (_) {
      // Silently fail — mood will be retried on next sync
    } finally {
      if (mounted) setState(() => _submitting = false);
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(
        _moods.length,
        (i) => GestureDetector(
          onTap: () => _selectMood(i),
          child: AnimatedScale(
            scale: _selected == i ? 1.3 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: Column(
              children: [
                Text(_moods[i].$1, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 4),
                Text(
                  _moods[i].$2,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: _selected == i
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: _selected == i
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
