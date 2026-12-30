import 'package:material_ui/material_ui.dart';

import '../models/experience.dart';
import '../widgets/detail_fields.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final end = experience.endedAt;
    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: DetailFields(
        fields: {
          'ID': experience.id ?? '-',
          'Judul': experience.title,
          'Deskripsi': experience.description,
          'Kategori': experience.category,
          'Nama Kategori': experience.categoryDisplay,
          'URL Thumbnail': experience.thumbnail ?? '',
          'Tanggal Selesai': end == null
              ? '-'
              : MaterialLocalizations.of(context)
                    .formatMediumDate(end.toLocal()),
          'Sedang Berlangsung': experience.isOngoing ? 'Ya' : 'Tidak',
          'Jumlah Star': experience.starCount.toString(),
          'Starred': experience.isStarred ? 'Ya' : 'Tidak',
        },
      ),
    );
  }
}
