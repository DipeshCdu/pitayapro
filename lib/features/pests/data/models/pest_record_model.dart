class PestRecord {
  final String id;
  final String pestType;      // e.g., 'Stink Bug', 'Cochineal'
  final String status;        // 'Present', 'Concern', 'Infestation'
  final String block;         // Location
  final DateTime dateObserved;
  final String? treatment;    // What was done
  final String? notes;

  PestRecord({
    required this.id,
    required this.pestType,
    required this.status,
    required this.block,
    required this.dateObserved,
    this.treatment,
    this.notes,
  });
}