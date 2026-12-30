import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../screens/login_screen.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';

Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) return true;
  return await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      ) ??
      false;
}

Future<bool?> openProtected(BuildContext context, Widget page) async {
  final navigator = Navigator.of(context);
  if (!await ensureLoggedIn(context) || !navigator.mounted) return null;
  return navigator.push<bool>(MaterialPageRoute(builder: (_) => page));
}

Future<void> logoutFrom(BuildContext context) async {
  final auth = context.read<AuthState>();
  String message = 'Logout berhasil.';
  try {
    await auth.logout();
  } on ApiException {
    message =
        'Sesi lokal dihapus; pencabutan token server belum terkonfirmasi.';
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

// Keep the form fields intact on 401; login again, then explicitly retry Save.
Future<void> showWriteError(BuildContext context, ApiException error) async {
  if (error.statusCode == 401) {
    context.read<AuthState>().clearSession();
  }
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(error.message)));
  if (error.statusCode == 401) {
    await ensureLoggedIn(context);
  }
}
