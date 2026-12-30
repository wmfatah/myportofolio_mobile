import 'package:material_ui/material_ui.dart';

import '../models/experience.dart';
import '../widgets/api_list.dart';
import 'experience_detail_screen.dart';
import 'experience_form.dart';

class ExperienceListScreen extends StatelessWidget {
  const ExperienceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiList<Experience>(
      title: 'Daftar Pengalaman',
      load: (api) => api.getExperiences(),
      itemTitle: (experience) => experience.title,
      itemSubtitle: (experience) =>
          '${experience.categoryDisplay.isEmpty ? experience.category : experience.categoryDisplay}\n${experience.description}',
      detail: (experience) => ExperienceDetailScreen(experience: experience),
      form: () => const ExperienceFormPage(),
    );
  }
}
