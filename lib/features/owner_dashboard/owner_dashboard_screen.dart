import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/stat_card.dart';
import '../../models/app_user.dart';
import '../../models/salon.dart';
import '../authentication/auth_providers.dart';
import 'dashboard_providers.dart';

class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salonId = user.salonId;
    if (salonId == null) {
      return const Scaffold(body: Center(child: Text('No salon linked to this account.')));
    }
    final salon = ref.watch(salonProvider(salonId));
    return salon.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Could not load salon: $e'))),
      data: (s) => s == null
          ? const Scaffold(body: Center(child: Text('Salon not found.')))
          : _DashboardBody(salon: s, user: user),
    );
  }
}

String _val<T>(AsyncValue<T> v, String Function(T) f) =>
    v.when(data: f, loading: () => '…', error: (_, __) => '!');

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.salon, required this.user});
  final Salon salon;
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = salon.id;
    final today = ref.watch(todayAppointmentsProvider(id));
    final pending = ref.watch(pendingAppointmentsProvider(id));
    final todayBills = ref.watch(todayBillsProvider(id));
    final monthBills = ref.watch(monthBillsProvider(id));
    final customers = ref.watch(customerCountProvider(id));
    final upcoming = ref.watch(upcomingAppointmentsProvider(id));

    return Scaffold(
      appBar: AppBar(title: Text(salon.name)),
      drawer: _OwnerDrawer(salon: salon, user: user),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (salon.status == 'trial') _TrialBanner(daysLeft: salon.trialDaysLeft),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              StatCard(
                label: "Today's revenue",
                icon: Icons.currency_rupee,
                value: _val(todayBills, (r) => rupee.format(sumTotal(r))),
              ),
              StatCard(
                label: "Today's appointments",
                icon: Icons.event,
                value: _val(today, (r) => '${r.length}'),
              ),
              StatCard(
                label: 'Total customers',
                icon: Icons.people,
                value: _val(customers, (c) => '$c'),
              ),
              StatCard(
                label: 'Pending appointments',
                icon: Icons.hourglass_bottom,
                value: _val(pending, (r) => '${r.length}'),
              ),
              StatCard(
                label: 'Completed today',
                icon: Icons.check_circle_outline,
                value: _val(today,
                    (r) => '${r.where((a) => a['status'] == 'completed').length}'),
              ),
              StatCard(
                label: 'Monthly revenue',
                icon: Icons.trending_up,
                value: _val(monthBills, (r) => rupee.format(sumTotal(r))),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Upcoming appointments',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          upcoming.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Could not load appointments: $e'),
            data: (rows) {
              final list = rows
                  .where((a) =>
                      a['status'] == 'pending' || a['status'] == 'confirmed')
                  .take(5)
                  .toList();
              if (list.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text('No upcoming appointments yet.',
                        style: TextStyle(color: AppColors.grey)),
                  ),
                );
              }
              return Column(
                children: [
                  for (final a in list)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.content_cut, color: AppColors.gold),
                        title: Text(a['customerName'] as String? ?? 'Customer'),
                        subtitle: Text(
                          '${((a['serviceNames'] as List?) ?? []).join(', ')}\n'
                          '${dateTimeFmt.format((a['startAt'] as dynamic).toDate())}',
                        ),
                        isThreeLine: true,
                        trailing: Text(a['status'] as String? ?? ''),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Weekly revenue chart and recent transactions appear once billing '
            'is added (Phases 3–4).',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _TrialBanner extends StatelessWidget {
  const _TrialBanner({required this.daysLeft});
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.gold.withAlpha(35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold),
      ),
      child: Row(
        children: [
          const Icon(Icons.workspace_premium, color: AppColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(daysLeft > 0
                ? 'Free trial: $daysLeft day${daysLeft == 1 ? '' : 's'} left'
                : 'Your free trial has ended.'),
          ),
        ],
      ),
    );
  }
}

class _OwnerDrawer extends ConsumerWidget {
  const _OwnerDrawer({required this.salon, required this.user});
  final Salon salon;
  final AppUser user;

  static const _items = <(IconData, String)>[
    (Icons.dashboard, 'Dashboard'),
    (Icons.event, 'Appointments'),
    (Icons.people, 'Customers'),
    (Icons.design_services, 'Services'),
    (Icons.badge, 'Staff'),
    (Icons.receipt_long, 'Billing'),
    (Icons.local_offer, 'Offers'),
    (Icons.inventory_2, 'Inventory'),
    (Icons.money_off, 'Expenses'),
    (Icons.bar_chart, 'Reports'),
    (Icons.settings, 'Settings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.black),
              accountName: Text(salon.name,
                  style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
              accountEmail: Text(user.email),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: AppColors.gold,
                child: Icon(Icons.content_cut, color: Colors.black),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final (icon, label) in _items)
                    ListTile(
                      leading: Icon(icon),
                      title: Text(label),
                      trailing: label == 'Dashboard'
                          ? null
                          : const Text('Soon',
                              style: TextStyle(color: AppColors.grey, fontSize: 12)),
                      onTap: () {
                        Navigator.of(context).pop();
                        if (label != 'Dashboard') {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$label is coming in a later phase.')),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign out'),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Sign out?'),
                    content: const Text('You will need to log in again.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel')),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Sign out')),
                    ],
                  ),
                );
                if (ok == true) {
                  await ref.read(authRepositoryProvider).signOut();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
