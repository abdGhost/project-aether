import 'package:flutter/material.dart';

import '../../../services/raid_service.dart';

class RaidPanel extends StatelessWidget {
  const RaidPanel({
    required this.raidService,
    required this.capacity,
    required this.joined,
    required this.feedback,
    required this.onJoinPressed,
    super.key,
  });

  final RaidService raidService;
  final int capacity;
  final bool joined;
  final String? feedback;
  final VoidCallback? onJoinPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF10222D),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF203948)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.groups_2, color: Color(0xFF70F0D0)),
                const SizedBox(width: 10),
                Text('Geo-Raid', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 8),
            FutureBuilder<int>(
              future: raidService.joinedCount,
              builder: (BuildContext context, AsyncSnapshot<int> snapshot) {
                final int joinedCount = snapshot.data ?? 0;
                final double progress = joinedCount / capacity;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runSpacing: 6,
                      children: <Widget>[
                        Text('$joinedCount / $capacity slots claimed'),
                        Text(
                          joinedCount == capacity ? 'Full' : 'Open',
                          style: TextStyle(
                            color: joinedCount == capacity
                                ? const Color(0xFFFF8A80)
                                : const Color(0xFF70F0D0),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: progress,
                        backgroundColor: const Color(0xFF091923),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF70F0D0),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF091923),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: <Widget>[
                  Icon(Icons.shield, size: 18, color: Color(0xFFFFD166)),
                  SizedBox(width: 8),
                  Expanded(child: Text('Atomic slot claim enabled')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onJoinPressed,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              icon: Icon(joined ? Icons.check : Icons.groups),
              label: Text(joined ? 'Joined' : 'Join Raid'),
            ),
            if (feedback != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                feedback!,
                style: TextStyle(
                  color: joined
                      ? const Color(0xFF70F0D0)
                      : const Color(0xFFFF8A80),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
