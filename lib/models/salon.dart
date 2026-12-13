import 'package:cloud_firestore/cloud_firestore.dart';

class Salon {
  const Salon({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.status,
    required this.plan,
    this.phone,
    this.trialEndsAt,
  });

  final String id;
  final String name;
  final String ownerId;
  final String status; // trial | active | expired | inactive
  final String plan; // trial | monthly | yearly
  final String? phone;
  final DateTime? trialEndsAt;

  int get trialDaysLeft {
    if (trialEndsAt == null) return 0;
    final hours = trialEndsAt!.difference(DateTime.now()).inHours;
    return hours <= 0 ? 0 : (hours / 24).ceil();
  }

  factory Salon.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Salon(
      id: doc.id,
      name: d['name'] as String? ?? '',
      ownerId: d['ownerId'] as String? ?? '',
      status: d['status'] as String? ?? 'inactive',
      plan: d['plan'] as String? ?? 'trial',
      phone: d['phone'] as String?,
      trialEndsAt: (d['trialEndsAt'] as Timestamp?)?.toDate(),
    );
  }
}
