import 'package:material_ui/material_ui.dart';

import '../models/project.dart';
import '../widgets/api_list.dart';
import 'project_detail_screen.dart';
import 'project_form.dart';

class ProjectListScreen extends StatelessWidget {
  const ProjectListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiList<Project>(
      title: 'Daftar Proyek',
      load: (api) => api.getProjects(),
      itemTitle: (project) => project.title,
      itemSubtitle: (project) =>
          '${project.technology}\n${project.description}',
      detail: (project) => ProjectDetailScreen(project: project),
      form: () => const ProjectFormPage(),
    );
  }
}
