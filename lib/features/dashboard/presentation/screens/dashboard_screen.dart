import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/format.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/dashboard_providers.dart';
import '../../data/models/dashboard_models.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(driverProvider);
    ref.invalidate(performanceProvider);

    try {
      await Future.wait([
        ref.read(driverProvider.future),
        ref.read(performanceProvider.future),
      ]);
    } finally {
      ref.invalidate(dashboardLastSyncedProvider);
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to logout?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(authControllerProvider.notifier).logout();

      if (!context.mounted) return;

      ref.invalidate(driverProvider);
      ref.invalidate(performanceProvider);
      ref.invalidate(dashboardLastSyncedProvider);

      context.go('/');
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logout failed. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driverAsync = ref.watch(driverProvider);
    final performanceAsync = ref.watch(performanceProvider);

    final connectivity = ref.watch(connectivityProvider);
    final lastSynced = ref.watch(dashboardLastSyncedProvider);

    final isOffline = connectivity.when(
      data: (results) =>
          results.every((result) => result == ConnectivityResult.none),
      loading: () => false,
      error: (_, __) => false,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Klan Driver'),
        actions: [
          IconButton(
            onPressed: () => _refresh(ref),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: () => _confirmLogout(context, ref),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (isOffline)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'You are offline',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            lastSynced.when(
                              data: (date) => Text(
                                date == null
                                    ? 'No saved data available'
                                    : 'Last synced: ${date.toLocal().toString().substring(0, 16)}',
                              ),
                              loading: () =>
                                  const Text('Checking last sync...'),
                              error: (_, __) =>
                                  const Text('Last sync unavailable'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            driverAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, stack) => _ErrorSection(
                message: 'Could not load your details. Check your connection and try again.',
                onRetry: () => ref.invalidate(driverProvider),
              ),
              data: (response) => _DriverHeader(
                driver: response.data,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Performance overview',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            performanceAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stack) => _ErrorSection(
                message: 'Could not load your performance. With no saved data, you need a connection once.',
                onRetry: () => ref.invalidate(performanceProvider),
              ),
              data: (response) {
                final performance = response.data;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (performance.overall != null)
                      _OverallPerformanceCard(
                        measure: performance.overall!,
                      ),
                    _AttentionSummary(areas: performance.areas),
                    if (performance.period != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Period: ${performance.period!.from} - ${performance.period!.to}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    if (DateTime.tryParse(response.meta?.dataAsOf ?? '')
                        case final asOf?)
                      Text('Data as of ${formatKampala(asOf)}'),
                    if (lastSynced.valueOrNull case final synced?)
                      Text('Last synced ${formatKampala(synced)}'),
                    const SizedBox(height: 20),
                    ...performance.areas.map(
                      (area) => _PerformanceAreaCard(
                        area: area,
                        onTap: () => context.push('/records/${area.area}'),
                      ),
                    ),
                    if (performance.areas.isEmpty)
                      const Text('No performance areas available.'),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _DriverHeader extends StatelessWidget {
  final Driver driver;

  const _DriverHeader({required this.driver});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back,',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              driver.displayName,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (driver.vehicle != null)
              _InfoRow(
                icon: Icons.local_shipping_outlined,
                label: 'Vehicle',
                value: driver.vehicle!,
              ),
            if (driver.vehicleClass != null)
              _InfoRow(
                icon: Icons.category_outlined,
                label: 'Vehicle class',
                value: driver.vehicleClass!,
              ),
            if (driver.contract != null)
              _InfoRow(
                icon: Icons.badge_outlined,
                label: 'Contract',
                value: driver.contract!,
              ),
          ],
        ),
      ),
    );
  }
}

class _OverallPerformanceCard extends StatelessWidget {
  final Measure measure;

  const _OverallPerformanceCard({required this.measure});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              measure.label,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Text(
              formatMeasure(measure.value, measure.unit),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (measure.target != null) ...[
              const SizedBox(height: 6),
              Text(
                'Target: ${formatMeasure(measure.target, measure.unit)}',
              ),
            ],
            if (targetStatus(measure.value, measure.target, measure.direction)
                case final status?) ...[
              const SizedBox(height: 6),
              _StatusBadge(status),
            ],
            if (measure.band != null) ...[
              const SizedBox(height: 8),
              Text(
                measure.band!.label ?? measure.band!.level,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (measure.notice != null) ...[
              const SizedBox(height: 8),
              Text(measure.notice!),
            ],
          ],
        ),
      ),
    );
  }
}

class _PerformanceAreaCard extends StatelessWidget {
  final PerformanceArea area;
  final VoidCallback onTap;

  const _PerformanceAreaCard({
    required this.area,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = area.area
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');

    return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Text('Records'),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                const SizedBox(height: 12),
                if (area.measures.isEmpty)
                  const Text('No measures available.')
                else
                  ...area.measures.map(
                    (measure) => _MeasureRow(measure: measure),
                  ),
              ],
            ),
          ),
        ));
  }
}

class _MeasureRow extends StatelessWidget {
  final Measure measure;

  const _MeasureRow({required this.measure});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(measure.label, style: theme.textTheme.bodyMedium),
          Text(
            formatMeasure(measure.value, measure.unit),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (measure.target != null) ...[
            const SizedBox(height: 4),
            Text(
              'Target: ${formatMeasure(measure.target, measure.unit)}',
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (targetStatus(measure.value, measure.target, measure.direction)
              case final status?)
            _StatusBadge(status),
          if (measure.band != null)
            Text(
              measure.band!.label ?? measure.band!.level,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          if (measure.notice != null)
            Text(
              measure.notice!,
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text('$label: '),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _ErrorSection extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorSection({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(
            onPressed: onRetry,
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}


class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    final met = status == 'On target';
    final color = met ? const Color(0xFF14663F) : const Color(0xFFB3261E);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(met ? Icons.check_circle : Icons.warning,
              size: 16, color: color),
          const SizedBox(width: 6),
          Text(status,
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _AttentionSummary extends StatelessWidget {
  final List<PerformanceArea> areas;

  const _AttentionSummary({required this.areas});

  @override
  Widget build(BuildContext context) {
    final statuses = areas
        .expand((a) => a.measures)
        .map((m) => targetStatus(m.value, m.target, m.direction))
        .whereType<String>()
        .toList();

    if (statuses.isEmpty) return const SizedBox.shrink();

    final off = statuses.where((s) => s == 'Off target').length;
    final text = off == 0
        ? 'All measures with targets are on target'
        : '$off of ${statuses.length} measures off target';

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
