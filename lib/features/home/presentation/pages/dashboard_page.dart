import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/supabase_client.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Actions',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child:
                        _QuickActionCard(
                              icon: Icons.inventory_2_outlined,
                              title: 'Products',
                              color: Colors.blue,
                              onTap: () => context.push('/products'),
                            )
                            .animate()
                            .fadeIn(duration: 400.ms, delay: 100.ms)
                            .scale(delay: 100.ms),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child:
                        _QuickActionCard(
                              icon: Icons.people_outline,
                              title: 'Customers',
                              color: Colors.green,
                              onTap: () => context.push('/customers'),
                            )
                            .animate()
                            .fadeIn(duration: 400.ms, delay: 200.ms)
                            .scale(delay: 200.ms),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                    'Statistics',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 300.ms)
                  .slideX(begin: -0.1, end: 0),
              const SizedBox(height: 16),
              FutureBuilder(
                future: _getStats(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final stats =
                      snapshot.data ??
                      {'products': 0, 'customers': 0, 'transactions': 0};

                  return Column(
                    children: [
                      _StatCard(
                            icon: Icons.inventory_2,
                            label: 'Total Products',
                            value: stats['products'].toString(),
                            color: Colors.blue,
                          )
                          .animate()
                          .fadeIn(duration: 400.ms, delay: 400.ms)
                          .slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 12),
                      _StatCard(
                            icon: Icons.people,
                            label: 'Total Customers',
                            value: stats['customers'].toString(),
                            color: Colors.green,
                          )
                          .animate()
                          .fadeIn(duration: 400.ms, delay: 500.ms)
                          .slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 12),
                      _StatCard(
                            icon: Icons.receipt_long,
                            label: 'Total Transactions',
                            value: stats['transactions'].toString(),
                            color: Colors.orange,
                          )
                          .animate()
                          .fadeIn(duration: 400.ms, delay: 600.ms)
                          .slideY(begin: 0.1, end: 0),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<Map<String, int>> _getStats() async {
    try {
      final products = await SupabaseService.client
          .from('products')
          .select('id')
          .count();

      final customers = await SupabaseService.client
          .from('customers')
          .select('id')
          .count();

      final transactions = await SupabaseService.client
          .from('transactions')
          .select('id')
          .count();

      return {
        'products': products.count,
        'customers': customers.count,
        'transactions': transactions.count,
      };
    } catch (e) {
      return {'products': 0, 'customers': 0, 'transactions': 0};
    }
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
