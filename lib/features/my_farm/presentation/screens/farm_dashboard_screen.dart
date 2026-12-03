import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../flowering/presentation/providers/flowering_provider.dart';
import '../../providers/farm_provider.dart';
import '../providers/farm_hierarchy_provider.dart';
import '../widgets/weather_card.dart';

// ✅ YANA'S 4 ESTABLISHED BLOCKS (Preserved with polygon + row line)
final List<BlockDraft> yanaBlocks = [
  BlockDraft(name: 'Bouch - Row 1', color: Colors.green.shade700, boundary: const [LatLng(-12.4495, 130.8295), LatLng(-12.4495, 130.8310), LatLng(-12.4515, 130.8310), LatLng(-12.4515, 130.8295)], rows: [RowDraft(name: 'Row 1', start: const LatLng(-12.4500, 130.8300), end: const LatLng(-12.4510, 130.8305))]),
  BlockDraft(name: 'Bouch - Row 2', color: Colors.green.shade600, boundary: const [LatLng(-12.4515, 130.8315), LatLng(-12.4515, 130.8330), LatLng(-12.4535, 130.8330), LatLng(-12.4535, 130.8315)], rows: [RowDraft(name: 'Row 2', start: const LatLng(-12.4520, 130.8320), end: const LatLng(-12.4530, 130.8325))]),
  BlockDraft(name: 'Lady Elliot - Front Fence', color: Colors.blue.shade700, boundary: const [LatLng(-12.4595, 130.8395), LatLng(-12.4595, 130.8425), LatLng(-12.4610, 130.8425), LatLng(-12.4610, 130.8395)], rows: [RowDraft(name: 'Front Fence', start: const LatLng(-12.4600, 130.8400), end: const LatLng(-12.4600, 130.8420))]),
  BlockDraft(name: 'Lady Elliot - Dam', color: Colors.blue.shade600, boundary: const [LatLng(-12.4625, 130.8445), LatLng(-12.4625, 130.8460), LatLng(-12.4645, 130.8460), LatLng(-12.4645, 130.8445)], rows: [RowDraft(name: 'Dam', start: const LatLng(-12.4630, 130.8450), end: const LatLng(-12.4638, 130.8458))]),
];

class FarmDashboardScreen extends ConsumerWidget {
  const FarmDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farmsAsync = ref.watch(farmsProvider);
    final createdFarms = ref.watch(farmHierarchyProvider);
    final floweringEvents = ref.watch(floweringListProvider);

    final totalFruitSet = floweringEvents.fold<int>(0, (sum, e) => sum + e.fruitSet);
    final avgBrix = floweringEvents.isEmpty ? 0.0 : floweringEvents.fold<double>(0.0, (sum, e) => sum + e.brixScore) / floweringEvents.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        title: const Text('My Farm', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.add, color: Colors.white), onPressed: () => context.push('/my-farm/create')),
          IconButton(icon: const Icon(Icons.refresh, color: Colors.white), onPressed: () => ref.invalidate(farmsProvider)),
        ],
      ),
      body: farmsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (farms) => ListView(padding: const EdgeInsets.all(16), children: [
          const WeatherCard(),
          const SizedBox(height: 20),
          Row(children: [
            _buildStatCard('${floweringEvents.length}', 'Active Events', Icons.eco, AppColors.primary),
            const SizedBox(width: 12),
            _buildStatCard('$totalFruitSet', 'Total Fruit', Icons.apple, Colors.orange),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _buildStatCard('${avgBrix.toStringAsFixed(1)}°', 'Avg Brix', Icons.water_drop, Colors.blue),
            const SizedBox(width: 12),
            _buildStatCard('${farms.length + createdFarms.length}', 'Farms', Icons.map, Colors.green),
          ]),
          const SizedBox(height: 24),
          const Text('Quick Actions', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            _quickActionBtn(context, 'Add Flowering', Icons.local_florist, Colors.pink, '/flowering/add'),
            _quickActionBtn(context, 'Log Pruning', Icons.content_cut, Colors.teal, '/pruning'),
            _quickActionBtn(context, 'Fertilising', Icons.science, Colors.orange, '/inputs'),
            _quickActionBtn(context, 'Soil Tests', Icons.biotech, Colors.blue, '/soil-tests'),
            _quickActionBtn(context, 'Pest Tracker', Icons.bug_report, Colors.red.shade700, '/pests'),
          ]),
          const SizedBox(height: 24),

          // ✅ YANA'S 4 BLOCKS
          const Text('Yana\'s Established Blocks', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...yanaBlocks.map((block) => Card(
            margin: const EdgeInsets.only(bottom: 8), elevation: 2,
            child: ListTile(
              leading: CircleAvatar(backgroundColor: block.color.withOpacity(0.15), child: Icon(Icons.linear_scale, color: block.color)),
              title: Text(block.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${block.rows.length} row • ${block.boundary.length}-point polygon'),
              trailing: IconButton(icon: const Icon(Icons.map_outlined, size: 22), onPressed: () => _showHierarchyMap(context, title: block.name, farmBoundary: block.boundary, blocks: [block])),
              onTap: () => _showHierarchyMap(context, title: block.name, farmBoundary: block.boundary, blocks: [block]),
            ),
          )),
          const SizedBox(height: 24),

          // ✅ CREATED FARMS
          if (createdFarms.isNotEmpty) ...[
            const Text('Your Created Farms', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...createdFarms.map((farm) => Card(
              margin: const EdgeInsets.only(bottom: 12), elevation: 3, color: AppColors.primary.withOpacity(0.05),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ListTile(
                  leading: CircleAvatar(backgroundColor: AppColors.primary.withOpacity(0.15), child: const Icon(Icons.agriculture, color: AppColors.primary)),
                  title: Text(farm.farmName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text('Site: ${farm.site} • ${farm.blocks.length} blocks'),
                  trailing: IconButton(icon: const Icon(Icons.map_outlined, size: 22), onPressed: () => _showHierarchyMap(context, title: farm.farmName, farmBoundary: farm.farmBoundary, blocks: farm.blocks)),
                ),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(children: farm.blocks.map((block) => ExpansionTile(
                    dense: true, tilePadding: EdgeInsets.zero, childrenPadding: const EdgeInsets.only(left: 20),
                    leading: Icon(Icons.folder, color: block.color, size: 20),
                    title: Text(block.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    children: block.rows.map((row) => ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.linear_scale, color: block.color, size: 18), title: Text(row.name, style: const TextStyle(fontSize: 13)))).toList(),
                  )).toList())),
              ]),
            )),
          ],

          if (farms.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('${farms.length} API farm${farms.length == 1 ? '' : 's'}', style: TextStyle(color: Colors.grey.shade600, fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...farms.map((farm) => _FarmCard(farm: farm)),
          ],
        ]),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  void _showHierarchyMap(BuildContext context, {required String title, required List<LatLng> farmBoundary, required List<BlockDraft> blocks}) {
    final allPoints = [...farmBoundary, ...blocks.expand((b) => b.boundary)];
    final center = LatLng(allPoints.map((p) => p.latitude).reduce((a, b) => a + b) / allPoints.length, allPoints.map((p) => p.longitude).reduce((a, b) => a + b) / allPoints.length);

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.85,
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(children: [
          Padding(padding: const EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx))])),
          Expanded(child: FlutterMap(
            options: MapOptions(initialCenter: center, initialZoom: 15.5),
            children: [
              TileLayer(urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', userAgentPackageName: 'com.pitayapro.app'),
              PolygonLayer(polygons: [Polygon(points: farmBoundary, color: Colors.grey.withOpacity(0.1), borderColor: Colors.grey, borderStrokeWidth: 2, isDotted: true)]),
              ...blocks.map((b) => PolygonLayer(polygons: [Polygon(points: b.boundary, color: b.color.withOpacity(0.3), borderColor: b.color, borderStrokeWidth: 3)])),
              PolylineLayer(polylines: blocks.expand((b) => b.rows.map((r) => Polyline(points: [r.start, r.end], color: b.color, strokeWidth: 5.0, borderColor: Colors.white, borderStrokeWidth: 1.5))).toList()),
              MarkerLayer(markers: blocks.expand((b) => b.rows.expand((r) => [Marker(point: r.start, width: 24, height: 24, child: _chip('A', b.color)), Marker(point: r.end, width: 24, height: 24, child: _chip('B', b.color))])).toList()),
            ],
          )),
        ]),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: Center(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))));
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Expanded(child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 28), const SizedBox(height: 12), Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))])));
  }

  Widget _quickActionBtn(BuildContext context, String label, IconData icon, Color color, String route) {
    return InkWell(onTap: () => context.push(route), borderRadius: BorderRadius.circular(24), child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(24), border: Border.all(color: color.withOpacity(0.3))), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: color, size: 18), const SizedBox(width: 6), Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color))])));
  }
}

class _FarmCard extends ConsumerWidget {
  final dynamic farm;
  const _FarmCard({required this.farm});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(margin: const EdgeInsets.only(bottom: 12), child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(backgroundColor: AppColors.primary.withOpacity(0.15), child: const Icon(Icons.agriculture, color: AppColors.primary)),
      title: Text(farm.farmName ?? farm.name ?? 'Unnamed Farm', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text([if ((farm.region ?? '').isNotEmpty) farm.region, if ((farm.address ?? '').isNotEmpty) farm.address].where((e) => e != null && e.isNotEmpty).join(' · ')),
      trailing: PopupMenuButton<String>(onSelected: (value) async {
        if (value == 'edit') context.push('/my-farm/edit/${farm.farmId ?? farm.id}');
        if (value == 'delete') {
          final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Delete farm?'), content: Text('Delete "${farm.farmName ?? farm.name}"?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete'))]));
          if (ok == true) { try { await ref.read(farmActionsProvider).delete(farm.farmId ?? farm.id); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red)); } }
        }
      }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))]),
      onTap: () => context.push('/my-farm/edit/${farm.farmId ?? farm.id}')));
  }
}