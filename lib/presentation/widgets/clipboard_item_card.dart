import 'package:flutter/material.dart';
import '../../domain/entities/clipboard_item.dart';

class ClipboardItemCard extends StatefulWidget {
  final ClipboardItem item;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  const ClipboardItemCard({
    super.key,
    required this.item,
    required this.onCopy,
    required this.onDelete,
  });

  @override
  State<ClipboardItemCard> createState() => _ClipboardItemCardState();
}

class _ClipboardItemCardState extends State<ClipboardItemCard> {
  bool _hovered = false;
  bool _copied = false;

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month}';
  }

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

  Future<void> _handleCopy() async {
    widget.onCopy();
    setState(() => _copied = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _copied = false);
  }

  bool _looksLikeCode(String s) =>
      s.contains('{') || s.contains('(') || s.contains('//') || s.startsWith('  ');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        decoration: BoxDecoration(
          color: _hovered ? scheme.surfaceContainerLow : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered ? scheme.outline : scheme.outlineVariant,
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _handleCopy,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Content ──────────────────────────────────────────
                  Text(
                    widget.item.content,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      fontFamily: _looksLikeCode(widget.item.content)
                          ? 'monospace'
                          : null,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // ── Footer ───────────────────────────────────────────
                  Row(
                    children: [
                      Text(
                        _platformEmoji(widget.item.sourcePlatform),
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.item.sourceDevice,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        _formatTime(widget.item.timestamp),
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Copy button
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: _copied
                            ? _PillBtn(
                                key: const ValueKey('done'),
                                label: 'Copied',
                                icon: Icons.check_rounded,
                                scheme: scheme,
                                filled: true,
                                onTap: () {},
                              )
                            : _PillBtn(
                                key: const ValueKey('copy'),
                                label: 'Copy',
                                icon: Icons.copy_rounded,
                                scheme: scheme,
                                filled: false,
                                onTap: _handleCopy,
                              ),
                      ),
                      const SizedBox(width: 6),
                      // Delete
                      _DeleteBtn(
                        onTap: widget.onDelete,
                        scheme: scheme,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final ColorScheme scheme;
  final bool filled;
  final VoidCallback onTap;

  const _PillBtn({
    super.key,
    required this.label,
    required this.icon,
    required this.scheme,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: filled ? scheme.onSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: filled ? scheme.onSurface : scheme.outline,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 11,
              color: filled ? scheme.surface : scheme.onSurface,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: filled ? scheme.surface : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteBtn extends StatelessWidget {
  final VoidCallback onTap;
  final ColorScheme scheme;

  const _DeleteBtn({required this.onTap, required this.scheme});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: scheme.outlineVariant, width: 1),
        ),
        child: Icon(
          Icons.close_rounded,
          size: 13,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
