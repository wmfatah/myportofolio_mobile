import 'package:material_ui/material_ui.dart';

String? requiredText(String? value, {int? maxLength}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Kolom ini wajib diisi.';
  if (maxLength != null && text.length > maxLength) {
    return 'Maksimal $maxLength karakter.';
  }
  return null;
}

String? optionalUrl(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  if (text.length > 200) return 'Maksimal 200 karakter.';
  final uri = Uri.tryParse(text);
  if (uri == null ||
      !['http', 'https'].contains(uri.scheme) ||
      uri.host.isEmpty ||
      text.contains(RegExp(r'\s'))) {
    return 'Masukkan URL HTTP atau HTTPS yang valid.';
  }
  return null;
}

class PortfolioField extends StatelessWidget {
  const PortfolioField({
    required this.label,
    required this.controller,
    this.validator,
    this.maxLines = 1,
    this.keyboardType,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        validator: validator,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

Future<void> showSummary(
  BuildContext context,
  String title,
  Map<String, String> fields,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final field in fields.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('${field.key}: ${field.value}'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
