import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/api_client.dart';
import 'auth_guard.dart';
import 'left_drawer.dart';

/// Reusable loading, empty, error, refresh, and navigation handling.
class ApiList<T> extends StatefulWidget {
  const ApiList({
    required this.title,
    required this.load,
    required this.itemTitle,
    required this.itemSubtitle,
    required this.detail,
    required this.form,
    super.key,
  });

  final String title;
  final Future<List<T>> Function(ApiClient) load;
  final String Function(T) itemTitle;
  final String Function(T) itemSubtitle;
  final Widget Function(T) detail;
  final Widget Function() form;

  @override
  State<ApiList<T>> createState() => _ApiListState<T>();
}

class _ApiListState<T> extends State<ApiList<T>> {
  late Future<List<T>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load(context.read<ApiClient>());
  }

  Future<void> _reload() async {
    final future = widget.load(context.read<ApiClient>());
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the error; refresh should complete normally.
    }
  }

  Future<void> _add() async {
    final saved = await openProtected(context, widget.form());
    if (saved == true && mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        tooltip: 'Tambah',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<T>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      error is ApiException
                          ? error.message
                          : 'Data tidak dapat dibaca.',
                      textAlign: TextAlign.center,
                    ),
                    FilledButton(
                      onPressed: _reload,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          final items = snapshot.data ?? <T>[];
          return RefreshIndicator(
            onRefresh: _reload,
            child: items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 80),
                      Center(child: Text('Belum ada data.')),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Card(
                        child: ListTile(
                          title: Text(widget.itemTitle(item)),
                          subtitle: Text(
                            widget.itemSubtitle(item),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => widget.detail(item),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}
