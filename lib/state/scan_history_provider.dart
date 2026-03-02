import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScanHistoryItem {
  final String id;
  final String foodName;
  final int calories;
  final List<String> skinTriggers;
  final String bloatRisk;
  final String imagePath;
  final DateTime createdAt;

  const ScanHistoryItem({
    required this.id,
    required this.foodName,
    required this.calories,
    required this.skinTriggers,
    required this.bloatRisk,
    required this.imagePath,
    required this.createdAt,
  });
}

class ScanHistoryNotifier extends Notifier<List<ScanHistoryItem>> {
  @override
  List<ScanHistoryItem> build() => <ScanHistoryItem>[];

  void add(ScanHistoryItem item) {
    state = [...state, item];
  }
}

final scanHistoryProvider =
    NotifierProvider<ScanHistoryNotifier, List<ScanHistoryItem>>(
  ScanHistoryNotifier.new,
);

