import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/farm_hierarchy_provider.dart';

class CreateFarmScreen extends ConsumerStatefulWidget {
  const CreateFarmScreen({super.key});
  @override
  ConsumerState<CreateFarmScreen> createState() => _CreateFarmScreenState();
}

class _CreateFarmScreenState extends ConsumerState<CreateFarmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _siteController = TextEditingController();

  List<LatLng> _farmBoundary = [
    const LatLng(-12.4480, 130.8280), const LatLng(-12.4480, 130.8480),
    const LatLng(-12.4650, 130.8480), const LatLng(-12.4650, 130.8280),
  ];

  List<BlockDraft> _blocks = [];
  final List<String> _commonSites = ['Bouch', 'Lady Elliot', 'Home', 'Work'];

  @override
  void dispose() {
    _nameController.dispose();
    _siteController.dispose();
    super.dispose();
  }

  LatLng _dragToLatLng(LatLng current, double dx, double dy, double zoom) {
    final lat = current.latitude;
    final mPerPx = 156543.03392 * cos(lat * pi / 180) / pow(2, zoom);
    final dLat = -(dy * mPerPx) / 111320.0;
    final dLng = (dx * mPerPx) / (111320.0 * cos(lat * pi / 180));
    return LatLng(lat + dLat, current.longitude + dLng);
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_farmBoundary.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Define the farm boundary first'), backgroundColor: Colors.red));
      return;
    }
    ref.read(farmHierarchyProvider.notifier).create(FarmHierarchy(
      farmName: _nameController.text.trim(),
      site: _siteController.text.trim(),
      farmBoundary: List.from(_farmBoundary),
      blocks: _blocks,
    ));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Farm saved! View it on your dashboard.'), backgroundColor: AppColors.primary));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        title: const Text('Create New Farm', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('1. Farm Details', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Farm Name *', prefixIcon: Icon(Icons.label_outline, color: AppColors.primary), border: OutlineInputBorder()), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _siteController.text.isEmpty ? null : _siteController.text,
              decoration: const InputDecoration(labelText: 'Site *', prefixIcon: Icon(Icons.place_outlined, color: AppColors.primary), border: OutlineInputBorder()),
              items: _commonSites.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _siteController.text = v ?? ''),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            const Text('2. Farm Boundary (Property Line)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _mapPreview(_farmBoundary, Colors.grey, zoom: 14.0),
            const SizedBox(height: 24),
            const Text('3. Blocks & Rows', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (_blocks.isEmpty)
              Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('No blocks yet. Tap below to add your first block.')))
            else
              ..._blocks.map(_blockCard),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _showAddBlockModal, icon: const Icon(Icons.add_box_outlined), label: const Text('Add New Block'), style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
            const SizedBox(height: 32),
            SizedBox(width: double.infinity, height: 56, child: ElevatedButton(onPressed: _submitForm, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Save Farm Hierarchy', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _blockCard(BlockDraft block) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(backgroundColor: block.color.withOpacity(0.15), child: Icon(Icons.folder, color: block.color)),
        title: Text(block.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${block.rows.length} rows • ${block.boundary.length} corners'),
        children: [
          if (block.rows.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('No rows in this block yet.'))
          else ...block.rows.map((row) => ListTile(dense: true, leading: const Icon(Icons.linear_scale, size: 20), title: Text(row.name), subtitle: Text('A: ${row.start.latitude.toStringAsFixed(5)}, ${row.start.longitude.toStringAsFixed(5)} → B: ${row.end.latitude.toStringAsFixed(5)}, ${row.end.longitude.toStringAsFixed(5)}'))),
          Padding(padding: const EdgeInsets.all(12), child: OutlinedButton.icon(onPressed: () => _showAddRowModal(block), icon: const Icon(Icons.add), label: Text('Add Row to ${block.name}'))),
        ],
      ),
    );
  }

  Widget _mapPreview(List<LatLng> points, Color color, {double zoom = 15.0}) {
    final center = LatLng(points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length, points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length);
    return Container(
      height: 220,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.divider)),
      clipBehavior: Clip.antiAlias,
      child: FlutterMap(
        options: MapOptions(initialCenter: center, initialZoom: zoom, interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),),
        children: [
          TileLayer(urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', userAgentPackageName: 'com.pitayapro.app'),
          PolygonLayer(polygons: [Polygon(points: points, color: color.withOpacity(0.25), borderColor: color, borderStrokeWidth: 2.5)]),
        ],
      ),
    );
  }

  void _showAddBlockModal() {
    List<LatLng> boundary = [const LatLng(-12.4500, 130.8300), const LatLng(-12.4500, 130.8320), const LatLng(-12.4520, 130.8320), const LatLng(-12.4520, 130.8300)];
    final nameCtrl = TextEditingController();
    const zoom = 16.0;

    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) {
      void addCorner() {
        final last = boundary.last;
        boundary.add(LatLng(last.latitude + 0.0005, last.longitude + 0.0005));
        setModal(() {});
      }
      void removeCorner() {
        if (boundary.length > 3) { boundary.removeLast(); setModal(() {}); }
      }

      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          height: MediaQuery.of(ctx).size.height * 0.92,
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(children: [
            Padding(padding: const EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Drag Corners to Define Block', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx))])),
            Container(
              height: 280, margin: const EdgeInsets.symmetric(horizontal: 16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.divider)), clipBehavior: Clip.antiAlias,
              child: FlutterMap(
                options: MapOptions(initialCenter: LatLng(boundary.map((p) => p.latitude).reduce((a, b) => a + b) / boundary.length, boundary.map((p) => p.longitude).reduce((a, b) => a + b) / boundary.length), initialZoom: zoom, interactionOptions: const InteractionOptions(flags: InteractiveFlag.drag)),
                children: [
                  TileLayer(urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', userAgentPackageName: 'com.pitayapro.app'),
                  PolygonLayer(polygons: [Polygon(points: boundary, color: Colors.green.withOpacity(0.25), borderColor: Colors.green, borderStrokeWidth: 2.5)]),
                  MarkerLayer(markers: boundary.asMap().entries.map((e) {
                    final i = e.key; final p = e.value;
                    return Marker(point: p, width: 36, height: 36, child: GestureDetector(
                      onPanUpdate: (d) => setModal(() { boundary[i] = _dragToLatLng(boundary[i], d.delta.dx, d.delta.dy, zoom); }),
                      child: Container(decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.green, width: 2.5), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)]), child: Center(child: Text('${i + 1}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)))),
                    ));
                  }).toList()),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Block Name (e.g., Bouch)', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                const Text('Live Coordinates (drag markers on map):', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                ...boundary.asMap().entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('P${e.key + 1}:  ${e.value.latitude.toStringAsFixed(6)}, ${e.value.longitude.toStringAsFixed(6)}', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)))),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: OutlinedButton.icon(onPressed: addCorner, icon: const Icon(Icons.add_location_alt), label: const Text('Add Corner'))),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton.icon(onPressed: boundary.length > 3 ? removeCorner : null, icon: const Icon(Icons.remove_circle_outline), label: const Text('Remove'))),
                ]),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {
                  if (nameCtrl.text.isNotEmpty && boundary.length >= 3) {
                    setState(() => _blocks.add(BlockDraft(name: nameCtrl.text.trim(), boundary: List.from(boundary), rows: [], color: Colors.green)));
                    Navigator.pop(ctx);
                  }
                }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)), child: const Text('Save Block'))),
              ])),
            ),
          ]),
        ),
      );
    }));
  }

  void _showAddRowModal(BlockDraft block) {
    LatLng start = LatLng(block.boundary.first.latitude + 0.0005, block.boundary.first.longitude + 0.0005);
    LatLng end = LatLng(start.latitude + 0.0005, start.longitude + 0.0005);
    final nameCtrl = TextEditingController();
    const zoom = 17.0;

    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          height: MediaQuery.of(ctx).size.height * 0.82,
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(children: [
            Padding(padding: const EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Drag Row Endpoints in ${block.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx))])),
            Container(
              height: 280, margin: const EdgeInsets.symmetric(horizontal: 16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.divider)), clipBehavior: Clip.antiAlias,
              child: FlutterMap(
                options: MapOptions(initialCenter: LatLng((start.latitude + end.latitude) / 2, (start.longitude + end.longitude) / 2), initialZoom: zoom, interactionOptions: const InteractionOptions(flags: InteractiveFlag.drag)),
                children: [
                  TileLayer(urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', userAgentPackageName: 'com.pitayapro.app'),
                  PolygonLayer(polygons: [Polygon(points: block.boundary, color: Colors.green.withOpacity(0.15), borderColor: Colors.green, borderStrokeWidth: 2)]),
                  PolylineLayer(polylines: [Polyline(points: [start, end], color: Colors.orange, strokeWidth: 6.0, borderColor: Colors.white, borderStrokeWidth: 1.5)]),
                  MarkerLayer(markers: [
                    Marker(point: start, width: 30, height: 30, child: GestureDetector(onPanUpdate: (d) => setModal(() => start = _dragToLatLng(start, d.delta.dx, d.delta.dy, zoom)), child: _chip('A', Colors.orange))),
                    Marker(point: end, width: 30, height: 30, child: GestureDetector(onPanUpdate: (d) => setModal(() => end = _dragToLatLng(end, d.delta.dx, d.delta.dy, zoom)), child: _chip('B', Colors.orange))),
                  ]),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Row Name (e.g., Row 1)', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                Text('A: ${start.latitude.toStringAsFixed(6)}, ${start.longitude.toStringAsFixed(6)}', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                Text('B: ${end.latitude.toStringAsFixed(6)}, ${end.longitude.toStringAsFixed(6)}', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {
                  if (nameCtrl.text.isNotEmpty) {
                    setState(() => block.rows.add(RowDraft(name: nameCtrl.text.trim(), start: start, end: end)));
                    Navigator.pop(ctx);
                  }
                }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)), child: const Text('Save Row'))),
              ])),
            ),
          ]),
        ),
      );
    }));
  }

  Widget _chip(String label, Color color) {
    return Container(decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)]), child: Center(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))));
  }
}