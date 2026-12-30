import 'package:material_ui/material_ui.dart';

import '../models/project.dart';
import '../widgets/detail_fields.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(project.title)),
      body: DetailFields(
        fields: {
          'ID': project.id?.toString() ?? '-',
          'Nama Proyek': project.title,
          'Deskripsi': project.description,
          'Teknologi': project.technology,
          'Tautan': project.projectUrl,
          'Jumlah Star': project.starCount.toString(),
          'Starred': project.isStarred ? 'Ya' : 'Tidak',
          'Starred by': project.starredByNames,
        },
      ),
    );
  }
}
