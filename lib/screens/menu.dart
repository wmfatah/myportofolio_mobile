import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/auth_state.dart';
import '../widgets/auth_guard.dart';
import 'project_list_screen.dart';
import '../widgets/info_card.dart';
import '../widgets/left_drawer.dart';
import '../widgets/project_card.dart';
import 'project_form.dart';
import 'experience_form.dart';
import 'experience_list_screen.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  static const actions = [
    ItemHomepage('Lihat Proyek', Icons.folder_outlined, Color(0xFF244BAA)),
    ItemHomepage('Tambah Proyek', Icons.add_circle_outline, Color(0xFF006653)),
    ItemHomepage(
      'Lihat Pengalaman',
      Icons.work_history_outlined,
      Color(0xFF785122),
    ),
    ItemHomepage('Tambah Pengalaman', Icons.work_outline, Color(0xFF7952A4)),
  ];

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthState>().isLoggedIn;
    final items = [
      ...actions,
      ItemHomepage(
        loggedIn ? 'Logout' : 'Login',
        loggedIn ? Icons.logout : Icons.login,
        const Color(0xFFAC362C),
      ),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF142849),
        foregroundColor: Colors.white,
        title: const Text('MyPortfolio'),
      ),
      drawer: const LeftDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  'Selamat datang, Fatah!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, box) {
                    final wide = box.maxWidth >= 720;
                    final width = wide ? (box.maxWidth - 24) / 3 : box.maxWidth;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        InfoCard('NPM', '2506623925', width),
                        InfoCard('Name', 'Muhammad Fatahillah Widodo', width),
                        InfoCard('Class', 'PBP C', width),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 28),
                Text(
                  'Menu portofolio',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, box) {
                    final scale =
                        MediaQuery.textScalerOf(context).scale(16) / 16;
                    final wide = box.maxWidth >= 510 * scale;
                    return GridView.count(
                      primary: false,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: wide ? 3 : 1,
                      mainAxisExtent:
                          (wide ? 148.0 : 104.0) *
                          scale.clamp(1.0, 5.0).toDouble(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        for (final item in items)
                          ItemCard(
                            item,
                            onTap: () async {
                              switch (item.name) {
                                case 'Lihat Proyek':
                                  await Navigator.push<void>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ProjectListScreen(),
                                    ),
                                  );
                                case 'Tambah Proyek':
                                  final saved = await openProtected(
                                    context,
                                    const ProjectFormPage(),
                                  );
                                  if (saved == true && context.mounted) {
                                    await Navigator.push<void>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ProjectListScreen(),
                                      ),
                                    );
                                  }
                                case 'Lihat Pengalaman':
                                  await Navigator.push<void>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ExperienceListScreen(),
                                    ),
                                  );
                                case 'Tambah Pengalaman':
                                  final savedExperience = await openProtected(
                                    context,
                                    const ExperienceFormPage(),
                                  );
                                  if (savedExperience == true &&
                                      context.mounted) {
                                    await Navigator.push<void>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ExperienceListScreen(),
                                      ),
                                    );
                                  }
                                case 'Login':
                                  await ensureLoggedIn(context);
                                case 'Logout':
                                  await logoutFrom(context);
                              }
                            },
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
