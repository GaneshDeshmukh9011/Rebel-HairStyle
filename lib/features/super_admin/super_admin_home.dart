import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/widgets/stat_card.dart';
import '../authentication/auth_providers.dart';

final _salonsProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return ref
      .watch(firestoreProvider)
      .collection('salons')
      .snapshots()
      .map((s) => s.docs.map((d) => d.data()).toList());
});

class SuperAdminHome extends ConsumerWidget {
  const SuperAdminHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salons = ref.watch(_salonsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('TrimPro Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: salons.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          int count(String status) => list.where((s) => s['status'] == status).length;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  StatCard(label: 'Total salons', icon: Icons.store, value: '${list.length}'),
                  StatCard(label: 'Trial salons', icon: Icons.hourglass_top, value: '${count('trial')}'),
                  StatCard(label: 'Active salons', icon: Icons.check_circle, value: '${count('active')}'),
                  StatCard(label: 'Inactive / expired', icon: Icons.block,
                      value: '${count('inactive') + count('expired')}'),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Salon management, subscriptions and revenue reports arrive in Phase 4.',
                style: TextStyle(color: AppColors.grey, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }
}
