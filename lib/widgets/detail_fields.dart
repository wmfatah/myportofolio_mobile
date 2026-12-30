import 'package:material_ui/material_ui.dart';

class DetailFields extends StatelessWidget {
  const DetailFields({required this.fields, super.key});

  final Map<String, String> fields;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final field in fields.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(field.key, style: Theme.of(context).textTheme.labelLarge),
                SelectableText(field.value.isEmpty ? '-' : field.value),
              ],
            ),
          ),
      ],
    );
  }
}
