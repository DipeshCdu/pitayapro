import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/pest_provider.dart';

class PestListScreen extends ConsumerWidget {
  const PestListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(pestListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
         leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(), // Takes you back to Farm Dashboard
        ),
        title: const Text('Pest & Disease Log', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: records.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bug_report_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('No pest reports yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('Tap + to log a new sighting', style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                Color statusColor = record.status == 'Infestation' ? Colors.red : record.status == 'Concern' ? Colors.orange : Colors.yellow.shade700;
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: statusColor.withOpacity(0.15), child: Icon(Icons.bug_report, color: statusColor)),
                    title: Text(record.pestType, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${record.block} • ${record.dateObserved.toString().split(' ')[0]}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: statusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                      child: Text(record.status, style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 12)),
                    ),
                    onTap: () {}, // Add detail screen later if needed
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/pests/add'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}