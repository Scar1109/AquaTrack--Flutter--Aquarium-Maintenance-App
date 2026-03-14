import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../pond_builder/domain/pond_model.dart';
import '../../../../widgets/ios_rounded_card.dart';

class PondsListScreen extends StatelessWidget {
  const PondsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mocking some ponds based on the new advanced structure
    final dummyPonds = [
      PondModel(
        id: '1',
        userId: 'user1',
        name: 'Main Aquarium',
        shape: PondShapeType.rectangular,
        levels: [
          PondLevel(id: 'l1', length: 120, width: 45, height: 60)
        ],
        createdAt: DateTime.now(),
      ),
      PondModel(
        id: '2',
        userId: 'user1',
        name: 'Custom Multi-level Pond',
        shape: PondShapeType.custom_multi_level,
        levels: [
          PondLevel(id: 'l1', length: 300, width: 200, height: 50), // base
          PondLevel(id: 'l2', length: 200, width: 100, height: 40), // upper tier
        ],
        modifiers: [
          PondModifier(
            id: 'm1',
            type: ModifierType.island,
            length: 50,
            width: 50,
            height: 50,
            startHeight: 0,
          )
        ],
        createdAt: DateTime.now(),
      )
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Ponds'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Navigate to a builder flow
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: dummyPonds.length,
        itemBuilder: (context, index) {
          final pond = dummyPonds[index];
          return IosRoundedCard(
            onTap: () {
              // Assuming go_router passes the pond model via state or ID
              context.push('/ponds/${pond.id}', extra: pond);
            },
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.water,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pond.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Type: ${pond.shape.name.replaceAll('_', ' ')}',
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          );
        },
      ),
    );
  }
}
