import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/pest_record_model.dart';
import '../providers/pest_provider.dart';

class AddPestScreen extends ConsumerStatefulWidget {
  const AddPestScreen({super.key});

  @override
  ConsumerState<AddPestScreen> createState() => _AddPestScreenState();
}

class _AddPestScreenState extends ConsumerState<AddPestScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedPest = 'Stink Bug';
  String _selectedStatus = 'Present';
  String _selectedBlock = 'Bouch - R1';
  final _treatmentCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  final List<String> _pests = ['Stink Bug', 'Mango Flower Beetle', 'Sugar Cane Grub', 'Birds/Bats', 'Cochineal', 'Mealybug', 'Thrips'];
  final List<String> _statuses = ['Present', 'Concern', 'Infestation'];
  final List<String> _blocks = ['Bouch - R1', 'Bouch - R2', 'Lady Elliot - Front Fence', 'Lady Elliot - Dam'];

  @override
  void dispose() {
    _treatmentCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    
    ref.read(pestListProvider.notifier).addRecord(PestRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      pestType: _selectedPest,
      status: _selectedStatus,
      block: _selectedBlock,
      dateObserved: DateTime.now(),
      treatment: _treatmentCtrl.text.trim().isEmpty ? null : _treatmentCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    ));
    
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        title: const Text('Log Pest Sighting', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<String>(
              value: _selectedPest,
              decoration: const InputDecoration(labelText: 'Pest / Disease Type *', prefixIcon: Icon(Icons.bug_report, color: AppColors.primary), border: OutlineInputBorder()),
              items: _pests.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (v) => setState(() => _selectedPest = v!),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Severity Status *', prefixIcon: Icon(Icons.warning_amber, color: AppColors.primary), border: OutlineInputBorder()),
              items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _selectedStatus = v!),
            ),
            const SizedBox(height: 16),
            
            DropdownButtonFormField<String>(
              value: _selectedBlock,
              decoration: const InputDecoration(labelText: 'Location / Block *', prefixIcon: Icon(Icons.map, color: AppColors.primary), border: OutlineInputBorder()),
              items: _blocks.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
              onChanged: (v) => setState(() => _selectedBlock = v!),
            ),
            const SizedBox(height: 16),
            
            TextFormField(controller: _treatmentCtrl, decoration: const InputDecoration(labelText: 'Treatment Applied', prefixIcon: Icon(Icons.medical_services, color: AppColors.primary), border: OutlineInputBorder(), hintText: 'e.g., Neem oil spray')),
            const SizedBox(height: 16),
            
            TextFormField(controller: _notesCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Additional Notes', prefixIcon: Icon(Icons.note_alt, color: AppColors.primary), border: OutlineInputBorder(), hintText: 'Describe damage, weather conditions, etc.')),
            const SizedBox(height: 32),
            
            SizedBox(width: double.infinity, height: 56, child: ElevatedButton(onPressed: _save, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Save Pest Report', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))),
          ],
        ),
      ),
    );
  }
}