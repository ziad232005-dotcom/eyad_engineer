import 'package:flutter/material.dart';

import 'page_header.dart';

/// Asks the user to confirm a deletion. Returns false if dismissed.
Future<bool> confirmDelete(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('تأكيد الحذف'),
      content: const Text('متأكد إنك عايز تحذف؟'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('حذف', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );

  return confirmed ?? false;
}

class FormFieldSpec {
  const FormFieldSpec(this.label, {this.initial = '', this.obscure = false})
    : isDate = false,
      clearable = false,
      choices = null;

  /// A date picker. The value is `yyyy-mm-dd`.
  const FormFieldSpec.date(
    this.label, {
    required this.initial,
    this.clearable = false,
  }) : isDate = true,
       obscure = false,
       choices = null;

  /// A drop-down. The value is the chosen key of [choices].
  const FormFieldSpec.choice(
    this.label, {
    required Map<String, String> this.choices,
    this.initial = '',
  }) : isDate = false,
       clearable = false,
       obscure = false;

  final String label;
  final String initial;
  final bool obscure;
  final bool isDate;

  /// Whether a date may be left empty again.
  final bool clearable;
  final Map<String, String>? choices;
}

/// A full page of fields. Returns the entered values, or null if cancelled.
Future<List<String>?> showFormPage(
  BuildContext context, {
  required String title,
  required List<FormFieldSpec> fields,
}) {
  return Navigator.push(
    context,
    MaterialPageRoute<List<String>>(
      builder: (_) => _FormPage(title: title, fields: fields),
    ),
  );
}

class _FormPage extends StatefulWidget {
  const _FormPage({required this.title, required this.fields});

  final String title;
  final List<FormFieldSpec> fields;

  @override
  State<_FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<_FormPage> {
  late final _controllers = [
    for (final field in widget.fields)
      TextEditingController(text: field.initial),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() => Navigator.pop(context, [
    for (final controller in _controllers) controller.text,
  ]);

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(controller.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = picked.toString().split(' ').first;
    }
  }

  Widget _input(int index) {
    final field = widget.fields[index];
    final controller = _controllers[index];
    final decoration = InputDecoration(labelText: field.label);

    final choices = field.choices;
    if (choices != null) {
      return DropdownButtonFormField<String>(
        initialValue: choices.containsKey(field.initial) ? field.initial : null,
        isExpanded: true,
        decoration: decoration,
        items: [
          for (final choice in choices.entries)
            DropdownMenuItem(value: choice.key, child: Text(choice.value)),
        ],
        onChanged: (value) => controller.text = value ?? '',
      );
    }

    return TextField(
      controller: controller,
      obscureText: field.obscure,
      autofocus: index == 0 && !field.isDate,
      readOnly: field.isDate,
      onTap: field.isDate ? () => _pickDate(controller) : null,
      onSubmitted: (_) => _submit(),
      decoration: field.clearable
          ? decoration.copyWith(
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'مسح التاريخ',
                onPressed: controller.clear,
              ),
            )
          : decoration,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          PageHeader(title: widget.title),
          const SizedBox(height: 24),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: _form(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _form() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        for (var i = 0; i < widget.fields.length; i++) _input(i),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 12,
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(onPressed: _submit, child: const Text('حفظ')),
          ],
        ),
      ],
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Runs [action] and shows any failure to the user instead of hiding it.
Future<void> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
  } catch (error) {
    if (context.mounted) showMessage(context, '$error');
  }
}
