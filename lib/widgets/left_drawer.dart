import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../screens/experience_form.dart';
import '../screens/experience_list_screen.dart';
import '../screens/menu.dart';
import '../screens/project_form.dart';
import '../screens/project_list_screen.dart';
import '../services/auth_state.dart';
import 'auth_guard.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthState>().isLoggedIn;
    final navigator = Navigator.of(context);
    final rootContext = navigator.context;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF142849)),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MyPortfolio',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Projects & experiences',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () {
              navigator.pop();
              navigator.pushAndRemoveUntil<void>(
                MaterialPageRoute(builder: (_) => const MyHomePage()),
                (_) => false,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('Projects'),
            onTap: () {
              navigator.pop();
              navigator.push<void>(
                MaterialPageRoute(builder: (_) => const ProjectListScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Project'),
            onTap: () async {
              navigator.pop();
              final saved = await openProtected(
                rootContext,
                const ProjectFormPage(),
              );
              if (saved == true && navigator.mounted) {
                navigator.push<void>(
                  MaterialPageRoute(builder: (_) => const ProjectListScreen()),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.work_history_outlined),
            title: const Text('Experiences'),
            onTap: () {
              navigator.pop();
              navigator.push<void>(
                MaterialPageRoute(builder: (_) => const ExperienceListScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.work_outline),
            title: const Text('Add Experience'),
            onTap: () async {
              navigator.pop();
              final saved = await openProtected(
                rootContext,
                const ExperienceFormPage(),
              );
              if (saved == true && navigator.mounted) {
                navigator.push<void>(
                  MaterialPageRoute(
                    builder: (_) => const ExperienceListScreen(),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(loggedIn ? Icons.logout : Icons.login),
            title: Text(loggedIn ? 'Logout' : 'Login'),
            onTap: () async {
              navigator.pop();
              if (loggedIn) {
                await logoutFrom(rootContext);
              } else {
                await ensureLoggedIn(rootContext);
              }
            },
          ),
        ],
      ),
    );
  }
}
