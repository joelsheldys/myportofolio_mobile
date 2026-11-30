import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/academic.dart';

class AcademicDetailScreen extends StatelessWidget {
  const AcademicDetailScreen({super.key, required this.academic});

  final Academic academic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(academic.institution)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            academic.institution,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          SelectableText('ID: ${academic.id ?? 'Unavailable'}'),
          const SizedBox(height: 12),
          Text('Institution: ${academic.institution}'),
          const SizedBox(height: 12),
          Text('Level: ${academic.level}'),
          const SizedBox(height: 12),
          Text('Level display: ${academic.levelDisplay}'),
          const SizedBox(height: 12),
          Text('Start year: ${academic.startYear}'),
          const SizedBox(height: 12),
          Text('End year: ${academic.endYear ?? 'Ongoing'}'),
          const SizedBox(height: 12),
          Text('Period: ${academic.period}'),
          const SizedBox(height: 12),
          Text('Star count: ${academic.starCount}'),
          const SizedBox(height: 12),
          Text('Starred: ${academic.isStarred ? 'Yes' : 'No'}'),
        ],
      ),
    );
  }
}
