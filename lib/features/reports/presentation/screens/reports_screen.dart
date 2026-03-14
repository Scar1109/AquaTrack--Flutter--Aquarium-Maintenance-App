import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../widgets/ios_rounded_card.dart';
import '../../../../widgets/shimmer_loader.dart';
import '../../../../widgets/empty_state_widget.dart';
import '../../../ponds/data/pond_repository.dart';
import '../../../water_testing/data/water_test_repository.dart';
import '../../../maintenance/data/maintenance_repository.dart';
import '../../../water_testing/presentation/widgets/water_parameter_chart.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String? _selectedPondId;

  @override
  Widget build(BuildContext context) {
    final pondsAsync = ref.watch(pondsProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Trends'),
        actions: [
          // Export button removed
        ],
      ),
      body: pondsAsync.when(
        data: (ponds) {
          if (ponds.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.water_drop_outlined,
              title: 'No Ponds Found',
              message: 'You need to create a pond before you can view reports.',
            );
          }

          // Auto-select first pond if none selected
          if (_selectedPondId == null && ponds.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() => _selectedPondId = ponds.first.id);
            });
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedPondId,
                      items: ponds.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
                      onChanged: (val) {
                        setState(() => _selectedPondId = val);
                      },
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _selectedPondId == null 
                  ? const Center(child: CircularProgressIndicator()) 
                  : _ReportContent(pondId: _selectedPondId!),
              ),
            ],
          );
        },
        loading: () => const ListShimmerLoader(),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _ReportContent extends ConsumerWidget {
  final String pondId;
  const _ReportContent({required this.pondId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testsAsync = ref.watch(pondWaterTestsProvider(pondId));

    return testsAsync.when(
      data: (logs) {
        if (logs.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.science_outlined,
            title: 'No Data to Analyze',
            message: 'Start logging water tests to see parameter trends and statistics.',
          );
        }

        final withAmmonia = logs.where((l) => l.ammonia != null).toList();
        final withNitrate = logs.where((l) => l.nitrate != null).toList();
        final withPh = logs.where((l) => l.ph != null).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Water Quality Trends', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (withAmmonia.isNotEmpty) ...[
              WaterParameterChart(
                logs: withAmmonia,
                parameter: 'Ammonia',
                getValue: (l) => l.ammonia!,
                lineColor: Colors.orange,
              ),
              const SizedBox(height: 16),
            ],
            if (withNitrate.isNotEmpty) ...[
              WaterParameterChart(
                logs: withNitrate,
                parameter: 'Nitrate',
                getValue: (l) => l.nitrate!,
                lineColor: Colors.redAccent,
              ),
              const SizedBox(height: 16),
            ],
            if (withPh.isNotEmpty) ...[
              WaterParameterChart(
                logs: withPh,
                parameter: 'pH',
                getValue: (l) => l.ph!,
                lineColor: Colors.green,
              ),
            ],
            const SizedBox(height: 24),
            IosRoundedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text('Summary Statistics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 16),
                   _StatRow(label: 'Total Tests Logged', value: logs.length.toString()),
                   const Divider(),
                   _StatRow(label: 'First Test', value: logs.last.timestamp.toString().split(' ')[0]),
                   const Divider(),
                   _StatRow(label: 'Latest Test', value: logs.first.timestamp.toString().split(' ')[0]),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
      loading: () => const ListShimmerLoader(height: 150),
      error: (e, st) => Center(child: Text('Error loading reports: $e')),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
