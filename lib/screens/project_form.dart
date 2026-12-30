import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../widgets/auth_guard.dart';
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
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _technology.dispose();
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    FocusScope.of(context).unfocus();
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      final token = context.read<AuthState>().token!;
      final project = await context.read<ApiClient>().createProject(
        Project(
          title: _title.text.trim(),
          description: _description.text.trim(),
          technology: _technology.text.trim(),
          projectUrl: _url.text.trim(),
        ),
        token: token,
      );
      if (!mounted) return;
      await showSummary(context, 'Proyek berhasil ditambahkan!', {
        'Nama Proyek': project.title,
        'Deskripsi': project.description,
        'Teknologi': project.technology,
        'Tautan': project.projectUrl,
      });
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (mounted) await showWriteError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Menyimpan...' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
