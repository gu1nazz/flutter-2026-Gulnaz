import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';
import 'shelf_validators.dart';

/// Create and edit, one screen. Returns the saved entry through pop;
/// a dirty form asks before leaving, a clean one does not, Save never asks.
class ShelfFormScreen extends StatefulWidget {
  const ShelfFormScreen({required this.entry, super.key});

  /// A draft (id == '') to create, or an existing entry to edit.
  final ShelfEntry entry;

  @override
  State<ShelfFormScreen> createState() => _ShelfFormScreenState();
}

class _ShelfFormScreenState extends State<ShelfFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Created once, in State — and disposed.
  late final _title = TextEditingController(text: widget.entry.title);
  late final _author = TextEditingController(text: widget.entry.author);
  late final _pagesRead =
      TextEditingController(text: '${widget.entry.pagesRead}');
  late final _totalPages =
      TextEditingController(text: widget.entry.totalPages?.toString() ?? '');
  late final _review = TextEditingController(text: widget.entry.review ?? '');
  late final _date = TextEditingController(text: _format(widget.entry.startedAt));

  late ReadingStatus _status = widget.entry.status;
  late int? _rating = widget.entry.rating;
  late DateTime? _startedAt = widget.entry.startedAt;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_title, _author, _pagesRead, _totalPages, _review]) {
      c.addListener(_markDirty);
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _author, _pagesRead, _totalPages, _review, _date]) {
      c.dispose();
    }
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  static String _format(DateTime? d) => d == null
      ? ''
      : '${d.year}-${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startedAt ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return; // Cancel → nothing changes
    setState(() {
      _startedAt = picked;
      _date.text = _format(picked);
      _dirty = true;
    });
  }

  ShelfEntry _build() => ShelfEntry(
        id: widget.entry.id,
        bookKey: widget.entry.bookKey,
        coverId: widget.entry.coverId,
        title: _title.text.trim(),
        author: _author.text.trim(),
        status: _status,
        pagesRead: int.parse(_pagesRead.text),
        totalPages: int.tryParse(_totalPages.text),
        rating: _rating,
        review: _review.text.trim().isEmpty ? null : _review.text.trim(),
        startedAt: _startedAt,
      );

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final model = context.read<ShelfModel>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await model.save(_build());
      if (saved == null || !mounted) return;
      _dirty = false; // Save never asks
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Not saved: $e')));
    }
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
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
    if ((leave ?? false) && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select<ShelfModel, bool>((m) => m.saving);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry.isNew ? 'Add to shelf' : 'Edit'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ..._textFields(),
              ..._choiceFields(),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: saving ? null : _save,
                child: saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _textFields() => [
        TextFormField(
          controller: _title,
          decoration: const InputDecoration(labelText: 'Title'),
          textInputAction: TextInputAction.next,
          validator: ShelfValidators.notEmpty,
        ),
        TextFormField(
          controller: _author,
          decoration: const InputDecoration(labelText: 'Author'),
          textInputAction: TextInputAction.next,
          validator: ShelfValidators.notEmpty,
        ),
        TextFormField(
          controller: _pagesRead,
          decoration: const InputDecoration(labelText: 'Pages read'),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textInputAction: TextInputAction.next,
          validator: (v) => ShelfValidators.pagesRead(v, _totalPages.text),
        ),
        TextFormField(
          controller: _totalPages,
          decoration: const InputDecoration(labelText: 'Total pages'),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textInputAction: TextInputAction.next,
          validator: ShelfValidators.totalPages,
        ),
        TextFormField(
          controller: _review,
          decoration: const InputDecoration(labelText: 'Review (optional)'),
          maxLines: 3,
          textInputAction: TextInputAction.done,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
        ),
      ];

  List<Widget> _choiceFields() => [
        DropdownButtonFormField<ReadingStatus>(
          initialValue: _status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: [
            for (final s in ReadingStatus.values)
              DropdownMenuItem(value: s, child: Text(s.label)),
          ],
          onChanged: (s) => setState(() {
            _status = s ?? _status;
            _dirty = true;
          }),
        ),
        DropdownButtonFormField<int?>(
          initialValue: _rating,
          decoration: const InputDecoration(labelText: 'Rating'),
          items: [
            const DropdownMenuItem<int?>(child: Text('No rating')),
            for (var r = 1; r <= 5; r++)
              DropdownMenuItem<int?>(value: r, child: Text('★' * r)),
          ],
          onChanged: (r) => setState(() {
            _rating = r;
            _dirty = true;
          }),
        ),
        TextFormField(
          controller: _date,
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'Started on',
            suffixIcon: Icon(Icons.calendar_today),
          ),
          onTap: _pickDate,
        ),
      ];
}
