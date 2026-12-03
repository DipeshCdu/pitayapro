import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class RowDraft {
  final String name;
  final LatLng start;
  final LatLng end;
  RowDraft({required this.name, required this.start, required this.end});
}

class BlockDraft {
  final String name;
  final List<LatLng> boundary;
  final List<RowDraft> rows;
  final Color color;
  BlockDraft({
    required this.name,
    required this.boundary,
    required this.rows,
    this.color = Colors.green, // Default color to prevent null errors
  });
}

class FarmHierarchy {
  final String farmName;
  final String site;
  final List<LatLng> farmBoundary;
  final List<BlockDraft> blocks;
  FarmHierarchy({
    required this.farmName,
    required this.site,
    required this.farmBoundary,
    required this.blocks,
  });
}

class FarmHierarchyNotifier extends StateNotifier<List<FarmHierarchy>> {
  FarmHierarchyNotifier() : super([]);

  void create(FarmHierarchy farm) {
    state = [...state, farm];
  }
}

final farmHierarchyProvider = StateNotifierProvider<FarmHierarchyNotifier, List<FarmHierarchy>>(
  (ref) => FarmHierarchyNotifier(),
);