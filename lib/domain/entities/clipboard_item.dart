class ClipboardItem {
  final String id;
  final String content;
  final DateTime timestamp;
  final String sourceDevice;
  final String sourcePlatform;

  const ClipboardItem({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.sourceDevice,
    required this.sourcePlatform,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ClipboardItem && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
