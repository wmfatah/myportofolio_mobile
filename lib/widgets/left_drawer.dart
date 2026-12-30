import 'package:material_ui/material_ui.dart';
import '../screens/menu.dart';
import '../screens/project_form.dart';
import '../screens/experience_form.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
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
                  Text('MyPortfolio', style: TextStyle(color: Colors.white,
                      fontSize: 27, fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),
                  Text('Projects & experiences',
                      style: TextStyle(color: Colors.white)),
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
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Project'),
            onTap: () {
              navigator.pop();
              navigator.push<void>(
                MaterialPageRoute(builder: (_) => const ProjectFormPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.work_outline),
            title: const Text('Add Experience'),
            onTap: () {
              navigator.pop();
              navigator.push<void>(
                MaterialPageRoute(builder: (_) => const ExperienceFormPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
