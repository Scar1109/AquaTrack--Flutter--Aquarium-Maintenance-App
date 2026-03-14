import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../pond_builder/domain/pond_model.dart';
import '../../../../core/utils/advanced_volume_calculator.dart';
import '../../../../widgets/ios_rounded_card.dart';

class PondDetailsScreen extends StatefulWidget {
  final PondModel pond;
  const PondDetailsScreen({super.key, required this.pond});

  @override
  State<PondDetailsScreen> createState() => _PondDetailsScreenState();
}

class _PondDetailsScreenState extends State<PondDetailsScreen> {
  final _drainController = TextEditingController();
  final _keepController = TextEditingController();
  double? _calculatedDrainHeight;
  double? _calculatedKeepHeight;

  void _calculateDrain() {
    final val = double.tryParse(_drainController.text);
    if (val != null && val > 0) {
      setState(() {
        _calculatedDrainHeight = AdvancedVolumeCalculator.calculateDrainHeight(widget.pond, val);
      });
    }
  }

  void _calculateKeep() {
    final val = double.tryParse(_keepController.text);
    if (val != null && val >= 0) {
      setState(() {
        _calculatedKeepHeight = AdvancedVolumeCalculator.calculateWaterHeightToKeep(widget.pond, val);
      });
    }
  }

  @override
  void dispose() {
    _drainController.dispose();
    _keepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valGross = AdvancedVolumeCalculator.getGrossVolume(widget.pond);
    final valNet = AdvancedVolumeCalculator.getEstimatedNetVolume(widget.pond);
    final turnover = AdvancedVolumeCalculator.getFilterTurnoverRecommendation(widget.pond);

    return Scaffold(
      appBar: AppBar(title: Text(widget.pond.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IosRoundedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Volume Specs', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildStatRow('Gross Volume', '${valGross.toStringAsFixed(1)} Liters'),
                  const Divider(),
                  _buildStatRow('Estimated Net Volume', '${valNet.toStringAsFixed(1)} Liters'),
                  const Divider(),
                  _buildStatRow('Levels', '${widget.pond.levels.length}'),
                  const Divider(),
                  _buildStatRow('Modifiers', '${widget.pond.modifiers.length}'),
                ],
              ),
            ),
            IosRoundedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Recommended Filter', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Flow Rate: $turnover', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text(
                    '*Based on 2x to 5x hourly turnover of gross volume.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            IosRoundedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Volume Tools', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  const Text('Drain X Liters -> Get Height (cm)'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _drainController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Liters to drain',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(onPressed: _calculateDrain, child: const Text('Calc')),
                    ],
                  ),
                  if (_calculatedDrainHeight != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Drain down to height: ${_calculatedDrainHeight!.toStringAsFixed(1)} cm from bottom',
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  const SizedBox(height: 24),
                  const Text('Keep Y Liters -> Get Target Height (cm)'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _keepController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Liters to keep',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(onPressed: _calculateKeep, child: const Text('Calc')),
                    ],
                  ),
                  if (_calculatedKeepHeight != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Fill water up to: ${_calculatedKeepHeight!.toStringAsFixed(1)} cm from bottom',
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),
            IosRoundedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   const Text('Water Testing', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 16),
                   FilledButton.icon(
                     onPressed: () {
                       context.push('/ponds/${widget.pond.id}/water-history');
                     },
                     icon: const Icon(Icons.science),
                     label: const Text('View Water Test History'),
                     style: FilledButton.styleFrom(
                       padding: const EdgeInsets.symmetric(vertical: 12),
                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
