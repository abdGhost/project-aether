import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/raid_service.dart';
import '../chat/models/chat_message.dart';
import '../chat/widgets/chat_panel.dart';
import '../raid/widgets/raid_panel.dart';

class WorldEventScreen extends StatefulWidget {
  const WorldEventScreen({super.key});

  @override
  State<WorldEventScreen> createState() => _WorldEventScreenState();
}

class _WorldEventScreenState extends State<WorldEventScreen> {
  static final DateTime _bossSpawnTime = DateTime.now().add(
    const Duration(minutes: 12),
  );

  final RaidService _raidService = RaidService(
    firestore: FakeFirebaseFirestore(),
  );
  final TextEditingController _chatController = TextEditingController();
  final List<ChatMessage> _messages = <ChatMessage>[
    const ChatMessage('Mira', 'Scouts confirm the boss is moving east.'),
    const ChatMessage('Ilya', 'North gate party is ready.'),
  ];

  Timer? _timer;
  Duration _remaining = _bossSpawnTime.difference(DateTime.now());
  bool _joined = false;
  String? _joinFeedback;

  @override
  void initState() {
    super.initState();
    unawaited(_raidService.initialize());
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      setState(() {
        _remaining = _bossSpawnTime.difference(DateTime.now());
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _chatController.dispose();
    super.dispose();
  }

  Future<void> _joinRaid() async {
    final bool joined = await _raidService.joinRaid(userId: 'local-player');
    if (!mounted) {
      return;
    }

    setState(() {
      _joined = joined;
      _joinFeedback = joined ? 'Raid slot secured.' : 'Raid is already full.';
    });
  }

  void _sendMessage() {
    final String text = _chatController.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      _messages.add(ChatMessage('You', text));
      _chatController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final Duration visibleRemaining = _remaining.isNegative
        ? Duration.zero
        : _remaining;
    final String countdown = _formatDuration(visibleRemaining);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFF0B1720), Color(0xFF07111A)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool useWideLayout = constraints.maxWidth >= 760;

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _EventHeader(countdown: countdown),
                    const SizedBox(height: 18),
                    Expanded(
                      child: useWideLayout
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                SizedBox(
                                  width: 320,
                                  child: RaidPanel(
                                    raidService: _raidService,
                                    capacity: RaidService.capacity,
                                    joined: _joined,
                                    feedback: _joinFeedback,
                                    onJoinPressed: _joined ? null : _joinRaid,
                                  ),
                                ),
                                const SizedBox(width: 18),
                                Expanded(
                                  child: ChatPanel(
                                    messages: _messages,
                                    controller: _chatController,
                                    onSend: _sendMessage,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                RaidPanel(
                                  raidService: _raidService,
                                  capacity: RaidService.capacity,
                                  joined: _joined,
                                  feedback: _joinFeedback,
                                  onJoinPressed: _joined ? null : _joinRaid,
                                ),
                                const SizedBox(height: 18),
                                Expanded(
                                  child: ChatPanel(
                                    messages: _messages,
                                    controller: _chatController,
                                    onSend: _sendMessage,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final int minutes = duration.inMinutes;
    final int seconds = duration.inSeconds.remainder(60);
    final int tenths = duration.inMilliseconds.remainder(1000) ~/ 100;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}.$tenths';
  }
}

class _EventHeader extends StatelessWidget {
  const _EventHeader({required this.countdown});

  final String countdown;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF163244), Color(0xFF10222D)],
        ),
        border: Border.all(color: const Color(0xFF24495C)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 16,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF143C39),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.public, color: Color(0xFF70F0D0)),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'World Boss',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFFB9CBD4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ashen Wyrm awakens in',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const _HeaderStat(
                  icon: Icons.location_on,
                  label: 'Region',
                  value: 'NA-East',
                ),
                const SizedBox(width: 10),
                const _HeaderStat(
                  icon: Icons.bolt,
                  label: 'Threat',
                  value: 'Mythic',
                ),
                const SizedBox(width: 16),
                Text(
                  countdown,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFFFFD166),
                    fontWeight: FontWeight.w700,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF091923),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: const Color(0xFFB9CBD4)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF89A1AD),
                ),
              ),
              Text(value),
            ],
          ),
        ],
      ),
    );
  }
}
