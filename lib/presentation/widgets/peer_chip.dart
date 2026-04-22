import 'package:flutter/material.dart';
import '../../domain/entities/peer_device.dart';

class PeerChip extends StatelessWidget {
  final PeerDevice peer;

  const PeerChip({super.key, required this.peer});

  String _platformEmoji(String platform) {
    return switch (platform.toLowerCase()) {
      'android' => '🤖',
      'ios'     => '📱',
      'macos'   => '🍎',
      'windows' => '🪟',
      'linux'   => '🐧',
      _         => '💻',
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: '${peer.ip}:${peer.port}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.outline, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _platformEmoji(peer.platform),
              style: const TextStyle(fontSize: 11),
            ),
            const SizedBox(width: 5),
            Text(
              peer.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
