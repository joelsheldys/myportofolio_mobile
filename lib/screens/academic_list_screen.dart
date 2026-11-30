import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/academic.dart';
import 'package:myportofolio_mobile/screens/academic_detail_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class AcademicListScreen extends StatefulWidget {
  const AcademicListScreen({super.key});

  @override
  State<AcademicListScreen> createState() => _AcademicListScreenState();
}

class _AcademicListScreenState extends State<AcademicListScreen> {
  late Future<List<Academic>> _academicsFuture;

  @override
  void initState() {
    super.initState();
    _academicsFuture = context.read<ApiClient>().getAcademics();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getAcademics();
    setState(() {
      _academicsFuture = future;
    });
    await future;
  }

  String _errorMessage(Object error) {
    if (error is ApiException) {
      return 'Failed to load education (HTTP ${error.statusCode}).';
    }
    return 'Failed to load education. Check your connection and try again.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Education')),
      drawer: const LeftDrawer(),
      body: FutureBuilder<List<Academic>>(
        future: _academicsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _errorMessage(snapshot.error!),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final academics = snapshot.data ?? const <Academic>[];
          if (academics.isEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: const Center(child: Text('No education found.')),
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: academics.length,
              itemBuilder: (context, index) {
                final academic = academics[index];
                return Card(
                  child: ListTile(
                    title: Text(academic.institution),
                    subtitle: Text(
                      '${academic.levelDisplay}\n${academic.period}',
                    ),
                    isThreeLine: true,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) =>
                              AcademicDetailScreen(academic: academic),
                        ),
                      );
                    },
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
