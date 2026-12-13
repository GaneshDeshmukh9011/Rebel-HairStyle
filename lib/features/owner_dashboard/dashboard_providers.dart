import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/salon.dart';
import '../authentication/auth_providers.dart';

typedef DocRow = Map<String, dynamic>;

DateTime _startOfToday() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

double sumTotal(List<DocRow> rows) =>
    rows.fold(0.0, (s, r) => s + ((r['total'] as num?)?.toDouble() ?? 0));

CollectionReference<DocRow> _col(Ref ref, String salonId, String name) =>
    ref.watch(firestoreProvider).collection('salons').doc(salonId).collection(name);

List<DocRow> _rows(QuerySnapshot<DocRow> s) =>
    s.docs.map((d) => {...d.data(), 'id': d.id}).toList();

final salonProvider = StreamProvider.autoDispose.family<Salon?, String>((ref, salonId) {
  return ref
      .watch(firestoreProvider)
      .collection('salons')
      .doc(salonId)
      .snapshots()
      .map((d) => d.exists ? Salon.fromDoc(d) : null);
});

final todayAppointmentsProvider =
    StreamProvider.autoDispose.family<List<DocRow>, String>((ref, salonId) {
  final start = _startOfToday();
  final end = start.add(const Duration(days: 1));
  return _col(ref, salonId, 'appointments')
      .where('startAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
      .where('startAt', isLessThan: Timestamp.fromDate(end))
      .snapshots()
      .map(_rows);
});

final pendingAppointmentsProvider =
    StreamProvider.autoDispose.family<List<DocRow>, String>((ref, salonId) {
  return _col(ref, salonId, 'appointments')
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .map(_rows);
});

final upcomingAppointmentsProvider =
    StreamProvider.autoDispose.family<List<DocRow>, String>((ref, salonId) {
  return _col(ref, salonId, 'appointments')
      .where('startAt', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime.now()))
      .orderBy('startAt')
      .limit(10)
      .snapshots()
      .map(_rows);
});

final todayBillsProvider =
    StreamProvider.autoDispose.family<List<DocRow>, String>((ref, salonId) {
  final start = _startOfToday();
  return _col(ref, salonId, 'bills')
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
      .snapshots()
      .map(_rows);
});

final monthBillsProvider =
    StreamProvider.autoDispose.family<List<DocRow>, String>((ref, salonId) {
  final n = DateTime.now();
  final start = DateTime(n.year, n.month, 1);
  return _col(ref, salonId, 'bills')
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
      .snapshots()
      .map(_rows);
});

final customerCountProvider =
    FutureProvider.autoDispose.family<int, String>((ref, salonId) async {
  final agg = await _col(ref, salonId, 'customers').count().get();
  return agg.count ?? 0;
});
