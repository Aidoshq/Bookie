import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'shelf_book.dart';
import 'shelf_model.dart';

class ShelfForm extends StatefulWidget {
  final ShelfBook initial;
  const ShelfForm({super.key, required this.initial});
  @override
  State<ShelfForm> createState() => _ShelfFormState();
}

class _ShelfFormState extends State<ShelfForm> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title, _author, _read, _total, _review;
  late String _status;
  late DateTime _date;
  late int _rating;
  bool _dirty = false, _allowPop = false, _saving = false;
  static const statuses = ['Want to read', 'Reading', 'Finished'];
  @override
  void initState() {
    super.initState();
    final b = widget.initial;
    _title = TextEditingController(text: b.title);
    _author = TextEditingController(text: b.author);
    _read = TextEditingController(text: '${b.pagesRead}');
    _total = TextEditingController(text: '${b.totalPages}');
    _review = TextEditingController(text: b.review);
    _status = statuses.contains(b.status) ? b.status : statuses.first;
    _date = b.dateAdded;
    _rating = b.rating.clamp(0, 5).toInt();
  }

  @override
  void dispose() {
    for (final c in [_title, _author, _read, _total, _review]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _exit() async {
    if (_saving) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (!mounted || discard != true) return;
    _pop();
  }

  void _pop([ShelfBook? saved]) {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, saved);
    });
  }

  Future<void> _save() async {
    if (_saving || _form.currentState?.validate() != true) return;
    final model = context.read<ShelfModel>();
    setState(() => _saving = true);
    try {
      final saved = await model.save(
        widget.initial.copyWith(
          title: _title.text.trim(),
          author: _author.text.trim(),
          status: _status,
          pagesRead: int.parse(_read.text),
          totalPages: int.parse(_total.text),
          review: _review.text.trim(),
          rating: _rating,
          dateAdded: _date,
        ),
      );
      if (!mounted || saved == null) return;
      _pop(saved);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorText(e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _date = picked;
      _dirty = true;
    });
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String?)? validator, {
    bool number = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      enabled: !_saving,
      decoration: InputDecoration(labelText: label),
      validator: validator,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      onChanged: (_) => _changed(),
    ),
  );
  String? _required(String? s) =>
      s == null || s.trim().isEmpty ? 'Required' : null;
  @override
  Widget build(BuildContext context) => PopScope<ShelfBook>(
    canPop: _allowPop || (!_dirty && !_saving),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_exit());
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.initial.id.isEmpty ? 'Add book' : 'Edit book'),
      ),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_title, 'Title', _required),
            _field(_author, 'Author', _required),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: statuses
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: _saving
                  ? null
                  : (s) {
                      if (s != null) {
                        setState(() {
                          _status = s;
                          _dirty = true;
                        });
                      }
                    },
            ),
            const SizedBox(height: 14),
            _field(
              _total,
              'Total pages',
              (s) => (int.tryParse(s ?? '') ?? 0) <= 0
                  ? 'Enter a positive page count'
                  : null,
              number: true,
            ),
            _field(_read, 'Pages read', (s) {
              final value = int.tryParse(s ?? '');
              final total = int.tryParse(_total.text);
              return value == null ||
                      value < 0 ||
                      (total != null && value > total)
                  ? 'Use 0 to total pages'
                  : null;
            }, number: true),
            _field(_review, 'Review', null),
            TextFormField(
              key: ValueKey(_date),
              initialValue: _date.toIso8601String().split('T').first,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Date added',
                suffixIcon: Icon(Icons.calendar_today),
              ),
              onTap: _saving ? null : _pickDate,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              initialValue: _rating,
              decoration: const InputDecoration(labelText: 'Rating'),
              items: List.generate(
                6,
                (i) => DropdownMenuItem(value: i, child: Text('$i / 5')),
              ),
              onChanged: _saving
                  ? null
                  : (i) {
                      if (i != null) {
                        setState(() {
                          _rating = i;
                          _dirty = true;
                        });
                      }
                    },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save to shelf ♡'),
            ),
          ],
        ),
      ),
    ),
  );
}
