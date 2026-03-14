import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../widgets/ios_rounded_card.dart';
import '../../data/water_test_repository.dart';
import '../../domain/water_test_log_model.dart';
import '../widgets/water_parameter_chart.dart';
import 'package:intl/intl.dart';

class WaterTestHistoryScreen extends ConsumerStatefulWidget {
  final String pondId;
  const WaterTestHistoryScreen({super.key, required this.pondId});

  @override
  ConsumerState<WaterTestHistoryScreen> createState() => _WaterTestHistoryScreenState();
}

class _WaterTestHistoryScreenState extends ConsumerState<WaterTestHistoryScreen> {
  String _selectedParameter = 'Nitrate';
  final List<String> _parameters = ['Nitrate', 'pH', 'Ammonia', 'Temperature'];

  Color _getColorForParameter(String param) {
    switch (param) {
      case 'Nitrate': return Colors.redAccent;
      case 'pH': return Colors.green;
      case 'Ammonia': return Colors.orange;
      case 'Temperature': return Colors.blue;
      default: return Colors.grey;
    }
  }

  double _getValueForParameter(WaterTestLogModel log, String param) {
    switch (param) {
      case 'Nitrate': return log.nitrate ?? 0.0;
      case 'pH': return log.ph ?? 0.0;
      case 'Ammonia': return log.ammonia ?? 0.0;
      case 'Temperature': return log.temperature ?? 0.0;
      default: return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final testsAsync = ref.watch(pondWaterTestsProvider(widget.pondId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Water History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Open Add Test BottomSheet or screen
            },
          ),
        ],
      ),
      body: testsAsync.when(
        data: (logs) {
          if (logs.isEmpty) {
            return const Center(child: Text('No water tests recorded yet.'));
          }

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              // Parameter Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: _parameters.map((param) {
                    final isSelected = _selectedParameter == param;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(param),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedParameter = param);
                        },
                        selectedColor: _getColorForParameter(param).withOpacity(0.2),
                        checkmarkColor: _getColorForParameter(param),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              
              // Chart
              WaterParameterChart(
                logs: logs.where((l) => _getValueForParameter(l, _selectedParameter) > 0).toList(),
                parameter: _selectedParameter,
                getValue: (l) => _getValueForParameter(l, _selectedParameter),
                lineColor: _getColorForParameter(_selectedParameter),
              ),
              
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text('Recent Logs', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),

              // Log List
              ...logs.map((log) => IosRoundedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('MMM d, yyyy • h:mm a').format(log.timestamp),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            ref.read(waterTestRepositoryProvider).deleteWaterTest(log.id, log.imageUrl);
                          },
                        )
                      ],
                    ),
                    const Divider(),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        if (log.nitrate != null) _buildBadge('NO3', '${log.nitrate} ppm', Colors.redAccent),
                        if (log.ph != null) _buildBadge('pH', '${log.ph}', Colors.green),
                        if (log.ammonia != null) _buildBadge('NH3', '${log.ammonia} ppm', Colors.orange),
                        if (log.temperature != null) _buildBadge('Temp', '${log.temperature}°C', Colors.blue),
                      ],
                    ),
                    if (log.notes != null && log.notes!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Note: ${log.notes}', style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                    ],
                    if (log.imageUrl != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(log.imageUrl!, height: 100, width: double.infinity, fit: BoxFit.cover),
                      )
                    ]
                  ],
                ),
              )).toList(),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, stack) => Center(child: Text('Error loading data: $error')),
      ),
    );
  }

  Widget _buildBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          Text(value, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
