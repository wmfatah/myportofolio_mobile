import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/experience.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../widgets/auth_guard.dart';
import '../widgets/form_fields.dart';
import '../widgets/left_drawer.dart';

const experienceCategories = {
  'internship': 'Internship',
  'research': 'Research',
  'volunteer': 'Volunteer',
  'part-time': 'Part-Time',
  'full-time': 'Full-Time',
  'freelance': 'Freelance',
};

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _thumbnail = TextEditingController();
  String _category = 'full-time';
  DateTime? _endedAt;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _thumbnail.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      setState(() => _endedAt = date);
    }
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      final created = await context.read<ApiClient>().createExperience(
        Experience(
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: _category,
          thumbnail: _thumbnail.text.trim().isEmpty
              ? null
              : _thumbnail.text.trim(),
          endedAt: _endedAt?.toUtc(),
        ),
        token: context.read<AuthState>().token!,
      );
      if (!mounted) return;
      await showSummary(context, 'Pengalaman berhasil ditambahkan!', {
        'Judul': created.title,
        'Deskripsi': created.description,
        'Kategori': created.categoryDisplay.isEmpty
            ? created.category
            : created.categoryDisplay,
        'URL Thumbnail': created.thumbnail ?? '-',
        'Tanggal Selesai': created.endedAt == null
            ? 'Sedang berlangsung'
            : MaterialLocalizations.of(context)
                  .formatMediumDate(created.endedAt!.toLocal()),
      });
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (mounted) await showWriteError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Pengalaman')),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PortfolioField(
                label: 'Judul Pengalaman',
                controller: _title,
                validator: (v) => requiredText(v, maxLength: 255),
              ),
              PortfolioField(
                label: 'Deskripsi Pengalaman',
                controller: _description,
                validator: requiredText,
                maxLines: 5,
              ),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Kategori Pengalaman',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final entry in experienceCategories.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 16),
              PortfolioField(
                label: 'URL Thumbnail (opsional)',
                controller: _thumbnail,
                validator: optionalUrl,
                keyboardType: TextInputType.url,
              ),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _endedAt == null
                      ? 'Pilih tanggal selesai (opsional)'
                      : MaterialLocalizations.of(context)
                            .formatMediumDate(_endedAt!),
                ),
              ),
              if (_endedAt != null)
                TextButton(
                  onPressed: () => setState(() => _endedAt = null),
                  child: const Text('Hapus tanggal (sedang berlangsung)'),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Menyimpan...' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
