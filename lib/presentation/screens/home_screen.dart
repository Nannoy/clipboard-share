import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/clipboard_notifier.dart';
import '../widgets/clipboard_item_card.dart';
import '../widgets/peer_chip.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // ── Snackbar ──────────────────────────────────────────────────────────────

  void _showSnack(BuildContext context, String msg, {required bool isError}) {
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              size: 15,
              color: isError
                  ? scheme.error
                  : scheme.onInverseSurface,
            ),
            const SizedBox(width: 8),
            Text(msg, style: TextStyle(fontSize: 13, color: scheme.onInverseSurface)),
          ],
        ),
        backgroundColor: scheme.inverseSurface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
        elevation: 0,
      ),
    );
  }

  // ── Rename dialog ─────────────────────────────────────────────────────────

  void _showRenameDialog(BuildContext context, WidgetRef ref, String? current) {
    final controller = TextEditingController(text: current ?? '');
    showDialog(
      context: context,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Device name',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Visible to other devices on your network.',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: controller,
                  autofocus: true,
                  style: TextStyle(fontSize: 14, color: scheme.onSurface),
                  decoration: const InputDecoration(hintText: 'e.g. My MacBook'),
                  onSubmitted: (_) => _saveRename(ctx, ref, controller),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => _saveRename(ctx, ref, controller),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _saveRename(BuildContext ctx, WidgetRef ref, TextEditingController c) {
    final name = c.text.trim();
    if (name.isNotEmpty) {
      ref.read(clipboardNotifierProvider.notifier).updateDeviceName(name);
    }
    Navigator.pop(ctx);
  }

  // ── Clear dialog ──────────────────────────────────────────────────────────

  void _showClearDialog(BuildContext context, ClipboardNotifier notifier) {
    final scheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Clear history?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'All clipboard items will be removed.',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      notifier.clearAll();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(clipboardNotifierProvider);
    final notifier = ref.read(clipboardNotifierProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    ref.listen(clipboardNotifierProvider, (_, next) {
      if (next.statusMessage != null) {
        _showSnack(context, next.statusMessage!, isError: false);
        notifier.clearStatus();
      }
      if (next.errorMessage != null) {
        _showSnack(context, next.errorMessage!, isError: true);
        notifier.clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: scheme.onSurface,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(
                Icons.content_paste_rounded,
                size: 14,
                color: scheme.surface,
              ),
            ),
            const SizedBox(width: 10),
            const Text('ClipShare'),
          ],
        ),
        actions: [
          if (state.items.isNotEmpty)
            _NavBtn(
              icon: Icons.delete_sweep_rounded,
              tooltip: 'Clear history',
              onTap: () => _showClearDialog(context, notifier),
              scheme: scheme,
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          // ── Device banner ─────────────────────────────────────────────
          _DeviceBanner(
            deviceName: state.deviceName,
            localIp: state.localIp,
            isRunning: state.isServiceRunning,
            scheme: scheme,
            onTap: () => _showRenameDialog(context, ref, state.deviceName),
          ),
          // ── Peers ─────────────────────────────────────────────────────
          _PeersSection(
            peers: state.peers,
            isScanning: state.isScanning,
            scheme: scheme,
            onScan: notifier.scanForPeers,
          ),
          const Divider(),
          // ── List ──────────────────────────────────────────────────────
          Expanded(
            child: state.items.isEmpty
                ? _EmptyState(scheme: scheme)
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 12, bottom: 120),
                    itemCount: state.items.length,
                    itemBuilder: (_, i) => ClipboardItemCard(
                      item: state.items[i],
                      onCopy: () =>
                          notifier.copyItemToLocalClipboard(state.items[i]),
                      onDelete: () => notifier.removeItem(state.items[i].id),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: _PushFab(
        isPushing: state.isPushing,
        peerCount: state.peers.length,
        scheme: scheme,
        onPressed: notifier.pushCurrentClipboard,
      ),
    );
  }
}

// ── Nav button ────────────────────────────────────────────────────────────────

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final ColorScheme scheme;

  const _NavBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: scheme.onSurface),
        ),
      ),
    );
  }
}

// ── Device banner ─────────────────────────────────────────────────────────────

class _DeviceBanner extends StatelessWidget {
  final String? deviceName;
  final String? localIp;
  final bool isRunning;
  final ColorScheme scheme;
  final VoidCallback onTap;

  const _DeviceBanner({
    required this.deviceName,
    required this.localIp,
    required this.isRunning,
    required this.scheme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            _PulseDot(isRunning: isRunning, scheme: scheme),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        deviceName ?? 'This Device',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.edit_rounded,
                        size: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  if (localIp != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '$localIp  ·  port 54321',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _StatusPill(isRunning: isRunning, scheme: scheme),
          ],
        ),
      ),
    );
  }
}

// ── Animated pulse dot ────────────────────────────────────────────────────────

class _PulseDot extends StatefulWidget {
  final bool isRunning;
  final ColorScheme scheme;
  const _PulseDot({required this.isRunning, required this.scheme});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.35, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = widget.scheme;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.isRunning
              ? Colors.green.withValues(alpha: _anim.value)
              : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

// ── Status pill ───────────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  final bool isRunning;
  final ColorScheme scheme;
  const _StatusPill({required this.isRunning, required this.scheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isRunning
            ? scheme.onSurface
            : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isRunning ? 'Live' : 'Offline',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isRunning ? scheme.surface : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

// ── Peers section ─────────────────────────────────────────────────────────────

class _PeersSection extends StatelessWidget {
  final List peers;
  final bool isScanning;
  final ColorScheme scheme;
  final VoidCallback onScan;

  const _PeersSection({
    required this.peers,
    required this.isScanning,
    required this.scheme,
    required this.onScan,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          // Scan / rescan button
          Tooltip(
            message: 'Scan network for devices',
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: isScanning ? null : onScan,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    isScanning
                        ? SizedBox(
                            width: 10,
                            height: 10,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              color: scheme.onSurfaceVariant,
                            ),
                          )
                        : Icon(Icons.wifi_find_rounded,
                            size: 12, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      isScanning ? 'Scanning…' : 'Scan',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (peers.isNotEmpty) ...[
            Text(
              '${peers.length} found',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 28,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: peers.length,
                  separatorBuilder: (context, i) => const SizedBox(width: 6),
                  itemBuilder: (_, i) => PeerChip(peer: peers[i]),
                ),
              ),
            ),
          ] else
            Text(
              'No devices found',
              style: TextStyle(
                fontSize: 11,
                color: scheme.outlineVariant,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final ColorScheme scheme;
  const _EmptyState({required this.scheme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outlineVariant, width: 1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.content_paste_rounded,
              size: 28,
              color: scheme.outlineVariant,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Nothing here yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Copy something, then press Push Clipboard',
            style: TextStyle(
              fontSize: 12,
              color: scheme.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Push FAB ──────────────────────────────────────────────────────────────────

class _PushFab extends StatelessWidget {
  final bool isPushing;
  final int peerCount;
  final ColorScheme scheme;
  final VoidCallback onPressed;

  const _PushFab({
    required this.isPushing,
    required this.peerCount,
    required this.scheme,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final label = isPushing
        ? 'Pushing…'
        : peerCount > 0
            ? 'Push to $peerCount device${peerCount == 1 ? '' : 's'}'
            : 'Push Clipboard';

    return FloatingActionButton.extended(
      onPressed: isPushing ? null : onPressed,
      backgroundColor: isPushing
          ? scheme.surfaceContainerHigh
          : scheme.onSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isPushing ? scheme.outline : scheme.onSurface,
        ),
      ),
      icon: isPushing
          ? SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: scheme.onSurfaceVariant,
              ),
            )
          : Icon(Icons.upload_rounded, color: scheme.surface, size: 17),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isPushing ? scheme.onSurfaceVariant : scheme.surface,
        ),
      ),
    );
  }
}
