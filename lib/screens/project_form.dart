import 'package:material_ui/material_ui.dart';
import '../widgets/form_fields.dart';
import '../widgets/left_drawer.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key});

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _technology = TextEditingController();
  final _url = TextEditingController();
  String _category = 'Web Development';
  static const _categories = [
    'Web Development',
    'Mobile Development',
    'Machine Learning',
    'Data Science',
    'Other',
  ];

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _technology.dispose();
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await showSummary(context, 'Ringkasan Proyek', {
      'Nama Proyek': _title.text.trim(),
      'Deskripsi': _description.text.trim(),
      'Kategori': _category,
      'Teknologi': _technology.text.trim(),
      'Tautan': _url.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Proyek')),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PortfolioField(
                label: 'Nama Proyek',
                controller: _title,
                validator: (v) => requiredText(v, maxLength: 255),
              ),
              PortfolioField(
                label: 'Deskripsi Proyek',
                controller: _description,
                validator: requiredText,
                maxLines: 5,
              ),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Kategori Proyek',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final category in _categories)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 16),
              PortfolioField(
                label: 'Teknologi yang Digunakan',
                controller: _technology,
                validator: (v) => requiredText(v, maxLength: 255),
              ),
              PortfolioField(
                label: 'Tautan Proyek',
                controller: _url,
                validator: optionalUrl,
                keyboardType: TextInputType.url,
              ),
              FilledButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
