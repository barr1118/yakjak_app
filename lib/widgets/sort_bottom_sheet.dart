import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/translations.dart';

class SortBottomSheet extends StatefulWidget {
  final String lang;
  final String initialSortBy;
  final void Function(String sortBy) onApply;

  const SortBottomSheet({
    Key? key,
    required this.lang,
    required this.initialSortBy,
    required this.onApply,
  }) : super(key: key);

  @override
  _SortBottomSheetState createState() => _SortBottomSheetState();
}

class _SortBottomSheetState extends State<SortBottomSheet> {
  late String _tempSortBy;

  @override
  void initState() {
    super.initState();
    _tempSortBy = widget.initialSortBy;
  }

  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: 24.0,
          right: 24.0,
          top: 24.0,
          bottom: 24.0 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                translate(widget.lang, 'sort_by'),
                style: GoogleFonts.lexend(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFf1e1c3),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF8f9287)),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildRadioOption('none', 'Default / None'),
          _buildRadioOption('rating_desc', translate(widget.lang, 'sort_rating_desc')),
          _buildRadioOption('rating_asc', translate(widget.lang, 'sort_rating_asc')),
          _buildRadioOption('diff_asc', translate(widget.lang, 'sort_diff_asc')),
          _buildRadioOption('diff_desc', translate(widget.lang, 'sort_diff_desc')),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    widget.onApply('none');
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF45483f)),
                    foregroundColor: const Color(0xFFf1e1c3),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    translate(widget.lang, 'clear'),
                    style: GoogleFonts.lexend(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onApply(_tempSortBy);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFea580c),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    translate(widget.lang, 'apply'),
                    style: GoogleFonts.lexend(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
      ),
    );
  }

  Widget _buildRadioOption(String value, String label) {
    return Theme(
      data: Theme.of(context).copyWith(
        unselectedWidgetColor: const Color(0xFF8f9287),
      ),
      child: RadioListTile<String>(
        value: value,
        groupValue: _tempSortBy,
        activeColor: const Color(0xFFea580c),
        contentPadding: EdgeInsets.zero,
        title: Text(
          label,
          style: GoogleFonts.lexend(
            color: _tempSortBy == value ? const Color(0xFFea580c) : const Color(0xFFf1e1c3),
            fontWeight: _tempSortBy == value ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onChanged: (String? val) {
          if (val != null) {
            setState(() {
              _tempSortBy = val;
            });
          }
        },
      ),
    );
  }
}

void showSortBottomSheet({
  required BuildContext context,
  required String lang,
  required String initialSortBy,
  required void Function(String sortBy) onApply,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF271e0c),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return SortBottomSheet(
        lang: lang,
        initialSortBy: initialSortBy,
        onApply: onApply,
      );
    },
  );
}
