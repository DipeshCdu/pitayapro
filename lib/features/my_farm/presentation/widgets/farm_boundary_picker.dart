import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/theme/app_colors.dart';

class FarmBoundaryPicker extends StatefulWidget {
  final List<LatLng> initialPoints;
  final Function(List<LatLng>) onPointsChanged;

  const FarmBoundaryPicker({
    super.key,
    required this.initialPoints,
    required this.onPointsChanged,
  });

  @override
  State<FarmBoundaryPicker> createState() => _FarmBoundaryPickerState();
}

class _FarmBoundaryPickerState extends State<FarmBoundaryPicker> {
  late List<LatLng> _points;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _points = widget.initialPoints.isEmpty
        ? [
            const LatLng(-12.4500, 130.8300),
            const LatLng(-12.4500, 130.8320),
            const LatLng(-12.4520, 130.8320),
            const LatLng(-12.4520, 130.8300),
          ]
        : List.from(widget.initialPoints);
  }

  void _updatePoint(int index, LatLng newPoint) {
    setState(() => _points[index] = newPoint);
    widget.onPointsChanged(_points);
  }

  void _addCorner() {
    final last = _points.last;
    setState(() => _points.add(LatLng(last.latitude + 0.0001, last.longitude + 0.0001)));
    widget.onPointsChanged(_points);
  }

  void _removeLastCorner() {
    if (_points.length > 3) {
      setState(() => _points.removeLast());
      widget.onPointsChanged(_points);
    }
  }

  void _showEditPointDialog(int index, LatLng point) {
    final latCtrl = TextEditingController(text: point.latitude.toStringAsFixed(6));
    final lngCtrl = TextEditingController(text: point.longitude.toStringAsFixed(6));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Corner ${index + 1}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: latCtrl,
              decoration: const InputDecoration(labelText: 'Latitude', prefixIcon: Icon(Icons.north)),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: lngCtrl,
              decoration: const InputDecoration(labelText: 'Longitude', prefixIcon: Icon(Icons.east)),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newLat = double.tryParse(latCtrl.text);
              final newLng = double.tryParse(lngCtrl.text);
              if (newLat != null && newLng != null) {
                _updatePoint(index, LatLng(newLat, newLng));
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            child: const Text('Save Coordinates'),
          ),
        ],
      ),
    );
  }

  LatLng get _center {
    if (_points.isEmpty) return const LatLng(-12.4565, 130.8375);
    final avgLat = _points.map((p) => p.latitude).reduce((a, b) => a + b) / _points.length;
    final avgLng = _points.map((p) => p.longitude).reduce((a, b) => a + b) / _points.length;
    return LatLng(avgLat, avgLng);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Interactive Map Container
        Container(
          height: 320,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider, width: 1.5),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
          ),
          clipBehavior: Clip.antiAlias,
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 16.5,
interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),            ),
            children: [
              // ✅ UPDATED: CartoDB Voyager Tiles (Fixes 403 Error & Looks More Professional)
              TileLayer(
                urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.pitayapro.app',
              ),
              PolygonLayer(
                polygons: [
                  Polygon(
                    points: _points,
                    color: AppColors.primary.withOpacity(0.25),
                    borderColor: AppColors.primary,
                    borderStrokeWidth: 2.5,
                  ),
                ],
              ),
              MarkerLayer(
                markers: _points.asMap().entries.map((entry) {
                  final index = entry.key;
                  final point = entry.value;
                  return Marker(
                    point: point,
                    width: 36,
                    height: 36,
                    child: GestureDetector(
                      onTap: () => _showEditPointDialog(index, point),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 2.5),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))],
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Action Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _addCorner,
                icon: const Icon(Icons.add_location_alt_outlined, size: 20),
                label: const Text('Add Corner Point'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _points.length > 3 ? _removeLastCorner : null,
                icon: const Icon(Icons.remove_circle_outline, size: 20),
                label: const Text('Remove Last'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade200),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),
        Text(
          '💡 Tap any numbered marker to enter exact GPS coordinates',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }
}