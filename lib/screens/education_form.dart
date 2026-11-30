import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/academic.dart';
import 'package:myportofolio_mobile/screens/academic_list_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  static const _levels = <String, String>{
    'sd': 'Sekolah Dasar',
    'smp': 'Sekolah Menengah Pertama',
    'sma': 'Sekolah Menengah Atas',
    'kuliah': 'Perguruan Tinggi',
  };

  final _formKey = GlobalKey<FormState>();
  final _institutionController = TextEditingController();
  final _startYearController = TextEditingController();
  final _endYearController = TextEditingController();
  String _level = 'sd';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _institutionController.dispose();
    _startYearController.dispose();
    _endYearController.dispose();
    super.dispose();
  }

  int? _parseYear(String? value) {
    final trimmedValue = value?.trim() ?? '';
    if (trimmedValue.isEmpty) return null;
    return int.tryParse(trimmedValue);
  }

  String? _validateInstitution(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Institusi wajib diisi.';
    }
    if (value.trim().length > 255) {
      return 'Institusi maksimal 255 karakter.';
    }
    return null;
  }

  String? _validateStartYear(String? value) {
    final year = _parseYear(value);
    if (year == null) return 'Tahun mulai wajib diisi dengan angka.';
    if (year < 1900 || year > 2100) {
      return 'Tahun harus berada di antara 1900 dan 2100.';
    }
    return null;
  }

  String? _validateEndYear(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final year = _parseYear(value);
    if (year == null) return 'Tahun selesai harus berupa angka.';
    if (year < 1900 || year > 2100) {
      return 'Tahun harus berada di antara 1900 dan 2100.';
    }
    final startYear = _parseYear(_startYearController.text);
    if (startYear != null && year < startYear) {
      return 'Tahun selesai tidak boleh sebelum tahun mulai.';
    }
    return null;
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _institutionController.clear();
    _startYearController.clear();
    _endYearController.clear();
    setState(() {
      _level = 'sd';
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!await ensureLoggedIn(context) || !mounted) return;

    final authState = context.read<AuthState>();
    final token = authState.token;
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login untuk menyimpan pendidikan.'),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final academic = await context.read<ApiClient>().createAcademic(
        Academic(
          institution: _institutionController.text.trim(),
          level: _level,
          startYear: _parseYear(_startYearController.text)!,
          endYear: _parseYear(_endYearController.text),
        ),
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });

      final openList = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pendidikan berhasil ditambahkan!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Institusi: ${academic.institution}'),
              Text('Jenjang: ${academic.levelDisplay}'),
              Text('Periode: ${academic.period}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Tutup'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Lihat Pendidikan'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      _clearForm();
      if (openList == true) {
        Navigator.of(context).pop();
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => const AcademicListScreen(),
          ),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        try {
          await authState.logout();
        } on ApiException catch (logoutError) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Sesi berakhir; permintaan logout gagal '
                '(HTTP ${logoutError.statusCode}). Silakan login kembali.',
              ),
            ),
          );
        } on http.ClientException {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Sesi dihapus secara lokal; server logout tidak dapat dijangkau.',
              ),
            ),
          );
        }
        if (!mounted) return;
        if (!authState.isLoggedIn) await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan pendidikan (HTTP ${error.statusCode}).',
            ),
          ),
        );
      }
    } on http.ClientException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat terhubung ke server.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Education Form'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: LeftDrawer(
        onHome: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        onAddProject: () {
          Navigator.pop(context);
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => const ProjectFormPage(),
            ),
          );
        },
        onAddEducation: () => Navigator.pop(context),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _institutionController,
                maxLength: 255,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Institusi',
                  hintText: 'Contoh: Universitas Indonesia',
                  border: OutlineInputBorder(),
                ),
                validator: _validateInstitution,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _level,
                decoration: const InputDecoration(
                  labelText: 'Jenjang',
                  border: OutlineInputBorder(),
                ),
                items: _levels.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: _isSubmitting
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _level = value;
                          });
                        }
                      },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _startYearController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Tahun mulai',
                  hintText: 'Contoh: 2022',
                  border: OutlineInputBorder(),
                ),
                validator: _validateStartYear,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _endYearController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Tahun selesai (opsional)',
                  hintText: 'Kosongkan jika masih berlangsung',
                  border: OutlineInputBorder(),
                ),
                validator: _validateEndYear,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
