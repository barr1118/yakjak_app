import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/translations.dart';

class FilterBottomSheet extends StatefulWidget {
  final String lang;
  final String? initialDifficulty;
  final double? initialRating;
  final void Function(String? difficulty, double? minRating) onApply;

  const FilterBottomSheet({
    Key? key,
    required this.lang,
    this.initialDifficulty,
    this.initialRating,
    required this.onApply,
  }) : super(key: key);

  @override
  _FilterBottomSheetState createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  String? _tempDiff;
  double? _tempRating;

  @override
  void initState() {
    super.initState();
    _tempDiff = widget.initialDifficulty;
    _tempRating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            translate(widget.lang, 'filter'),
            style: GoogleFonts.lexend(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFf1e1c3),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            translate(widget.lang, 'difficulty'),
            style: GoogleFonts.lexend(
              fontSize: 14,
              color: const Color(0xFF8f9287),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['Easy', 'Moderate', 'Hard'].map((diff) {
              final isSelected = _tempDiff == diff;
              return ChoiceChip(
                label: Text(translate(widget.lang, diff)),
                selected: isSelected,
                selectedColor: const Color(0xFFbbcca3),
                backgroundColor: const Color(0xFF322915),
                labelStyle: TextStyle(
                  color: isSelected
                      ? const Color(0xFF273417)
                      : const Color(0xFFf1e1c3),
                ),
                onSelected: (selected) {
                  setState(() {
                    _tempDiff = selected ? diff : null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text(
            translate(widget.lang, 'rating_min'),
            style: GoogleFonts.lexend(
              fontSize: 14,
              color: const Color(0xFF8f9287),
            ),
          ),
          const SizedBox(height: 8),
          Slider(
            value: _tempRating ?? 1.0,
            min: 1.0,
            max: 5.0,
            divisions: 8,
            activeColor: const Color(0xFFea580c),
            inactiveColor: const Color(0xFF45483f),
            label: (_tempRating ?? 1.0).toStringAsFixed(1),
            onChanged: (val) {
              setState(() {
                _tempRating = val;
              });
            },
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    widget.onApply(null, null);
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF45483f)),
                    foregroundColor: const Color(0xFFf1e1c3),
                  ),
                  child: Text(translate(widget.lang, 'clear')),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onApply(_tempDiff, _tempRating);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFbbcca3),
                    foregroundColor: const Color(0xFF273417),
                  ),
                  child: Text(translate(widget.lang, 'apply')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

void showFilterBottomSheet({
  required BuildContext context,
  required String lang,
  required String? initialDifficulty,
  required double? initialRating,
  required void Function(String? difficulty, double? minRating) onApply,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF271e0c),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return FilterBottomSheet(
        lang: lang,
        initialDifficulty: initialDifficulty,
        initialRating: initialRating,
        onApply: onApply,
      );
    },
  );
}
