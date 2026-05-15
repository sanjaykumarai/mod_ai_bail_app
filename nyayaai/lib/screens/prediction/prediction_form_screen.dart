import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../models/case_input.dart';
import '../../providers/prediction_provider.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/section_header.dart';

class PredictionFormScreen extends ConsumerStatefulWidget {
  const PredictionFormScreen({super.key});

  @override
  ConsumerState<PredictionFormScreen> createState() => _PredictionFormScreenState();
}

class _PredictionFormScreenState extends ConsumerState<PredictionFormScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _firCtrl   = TextEditingController();
  final _ageCtrl   = TextEditingController();

  String  _gender             = 'Male';
  String  _crimeType          = 'Theft';
  String  _severity           = 'Medium';
  int     _priorCases         = 0;
  bool    _criminalHistory    = false;
  String  _evidenceStrength   = 'Moderate';
  bool    _flightRisk         = false;
  String  _ses                = 'Middle';
  String  _state              = 'Delhi';
  List<String> _ipcSections   = [];

  @override
  void dispose() {
    _firCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _showIpcPicker() {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _IpcPickerSheet(
        selected: _ipcSections,
        onChanged: (sections) => setState(() => _ipcSections = sections),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final input = CaseInput(
      firNumber:          _firCtrl.text.trim(),
      age:                int.parse(_ageCtrl.text.trim()),
      gender:             _gender,
      ipcSections:        _ipcSections,
      crimeType:          _crimeType,
      severity:           _severity,
      priorCases:         _priorCases,
      criminalHistory:    _criminalHistory,
      evidenceStrength:   _evidenceStrength,
      flightRisk:         _flightRisk,
      socioeconomicStatus: _ses,
      state:              _state,
    );

    await ref.read(predictionProvider.notifier).predict(input);
    if (!mounted) return;

    final state = ref.read(predictionProvider);
    if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ ${state.error!}'),
            backgroundColor: AppTheme.rejectedRed, duration: const Duration(seconds: 5)),
      );
    } else if (state.result != null) {
      context.push('/result', extra: {'result': state.result, 'input': state.input});
    }
  }

  @override
  Widget build(BuildContext context) {
    final prediction = ref.watch(predictionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bail Prediction Form'),
        leading: const BackButton(),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // --- CASE INFORMATION ---
            const SectionHeader(title: '📁 Case Information', icon: Icons.folder_outlined),
            const SizedBox(height: 12),
            TextFormField(
              controller: _firCtrl,
              decoration: const InputDecoration(
                labelText: 'FIR Number *',
                prefixIcon: Icon(Icons.numbers_outlined),
                hintText: 'e.g. FIR/2024/001',
              ),
              validator: (v) => (v?.isNotEmpty ?? false) ? null : 'FIR number required',
            ).animate().fadeIn(),
            const SizedBox(height: 14),
            _dropdown('State / Jurisdiction', _state, AppConstants.states,
                    (v) => setState(() => _state = v!)),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _showIpcPicker,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).inputDecorationTheme.fillColor,
                ),
                child: Row(children: [
                  const Icon(Icons.library_books_outlined, color: Colors.grey, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: _ipcSections.isEmpty
                      ? Text('Select IPC Sections (optional)',
                          style: GoogleFonts.inter(color: Colors.grey, fontSize: 14))
                      : Wrap(spacing: 6, runSpacing: 4,
                          children: _ipcSections.map((s) => Chip(
                            label: Text(s, style: const TextStyle(fontSize: 11)),
                            backgroundColor: AppTheme.primaryIndigo.withOpacity(0.15),
                            side: BorderSide.none,
                            padding: EdgeInsets.zero,
                          )).toList())),
                  const Icon(Icons.expand_more, color: Colors.grey),
                ]),
              ),
            ),

            const SizedBox(height: 24),

            // --- CRIME DETAILS ---
            const SectionHeader(title: '⚖️ Crime Details', icon: Icons.gavel_outlined),
            const SizedBox(height: 12),
            _dropdown('Crime Type *', _crimeType, AppConstants.crimeTypes,
                    (v) => setState(() => _crimeType = v!)),
            const SizedBox(height: 14),
            _dropdown('Severity Level *', _severity, AppConstants.severities,
                    (v) => setState(() => _severity = v!)),
            const SizedBox(height: 14),
            _dropdown('Evidence Strength *', _evidenceStrength, AppConstants.evidenceStrengths,
                    (v) => setState(() => _evidenceStrength = v!)),

            const SizedBox(height: 24),

            // --- ACCUSED PROFILE ---
            const SectionHeader(title: '👤 Accused Profile', icon: Icons.person_outlined),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextFormField(
                controller: _ageCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age *', prefixIcon: Icon(Icons.cake_outlined)),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return (n != null && n >= 1 && n <= 120) ? null : 'Valid age required';
                },
              )),
              const SizedBox(width: 14),
              Expanded(child: _dropdown('Gender *', _gender, AppConstants.genders,
                      (v) => setState(() => _gender = v!))),
            ]),
            const SizedBox(height: 14),
            _dropdown('Socioeconomic Status', _ses, AppConstants.socioeconomicStatuses,
                    (v) => setState(() => _ses = v!)),

            const SizedBox(height: 24),

            // --- RISK FACTORS ---
            const SectionHeader(title: '🚨 Risk Factors', icon: Icons.warning_amber_outlined),
            const SizedBox(height: 12),
            _priorCasesSlider(),
            const SizedBox(height: 14),
            _toggleTile('Criminal History', 'Prior convictions on record',
                Icons.history_edu_outlined, _criminalHistory,
                    (v) => setState(() => _criminalHistory = v)),
            const SizedBox(height: 10),
            _toggleTile('Flight Risk', 'Risk of fleeing jurisdiction',
                Icons.flight_outlined, _flightRisk,
                    (v) => setState(() => _flightRisk = v)),

            const SizedBox(height: 32),

            GradientButton(
              label:     'Analyze Bail Prediction',
              icon:      Icons.auto_awesome,
              isLoading: prediction.isLoading,
              onPressed: _submit,
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> items,
      ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      isExpanded: true,
    );
  }

  Widget _priorCasesSlider() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text('Prior Cases: $_priorCases',
          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
      ),
      Slider(
        value: _priorCases.toDouble(),
        min: 0, max: 10, divisions: 10,
        label: '$_priorCases',
        activeColor: AppTheme.primaryIndigo,
        onChanged: (v) => setState(() => _priorCases = v.round()),
      ),
    ]);
  }

  Widget _toggleTile(String title, String subtitle, IconData icon,
      bool value, ValueChanged<bool> onChanged) {
    final color = value ? AppTheme.rejectedRed : Colors.grey;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
        color: color.withOpacity(0.05),
      ),
      child: SwitchListTile(
        title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
        secondary: Icon(icon, color: color),
        value:    value,
        onChanged: onChanged,
        activeColor: AppTheme.rejectedRed,
      ),
    );
  }
}

// IPC Section multi-select bottom sheet
class _IpcPickerSheet extends StatefulWidget {
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  const _IpcPickerSheet({required this.selected, required this.onChanged});

  @override
  State<_IpcPickerSheet> createState() => _IpcPickerSheetState();
}

class _IpcPickerSheetState extends State<_IpcPickerSheet> {
  late List<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7, maxChildSize: 0.9, minChildSize: 0.4,
      expand: false,
      builder: (_, ctrl) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Row(children: [
            Text('Select IPC Sections', style: GoogleFonts.inter(
              fontSize: 18, fontWeight: FontWeight.w700)),
            const Spacer(),
            TextButton(
              onPressed: () {
                widget.onChanged(_selected);
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ]),
          const SizedBox(height: 12),
          Expanded(child: ListView.builder(
            controller: ctrl,
            itemCount: AppConstants.ipcSections.length,
            itemBuilder: (_, i) {
              final s = AppConstants.ipcSections[i];
              final sel = _selected.contains(s);
              return CheckboxListTile(
                title: Text('Section $s'),
                value: sel,
                activeColor: AppTheme.primaryIndigo,
                onChanged: (v) => setState(() {
                  if (v == true) _selected.add(s);
                  else _selected.remove(s);
                }),
              );
            },
          )),
        ]),
      ),
    );
  }
}
