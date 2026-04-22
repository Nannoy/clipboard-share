class PeerDevice {
  final String id;
  final String name;
  final String ip;
  final int port;
  final String platform;
  final DateTime lastSeen;

  const PeerDevice({
    required this.id,
    required this.name,
    required this.ip,
    required this.port,
    required this.platform,
    required this.lastSeen,
  });

  PeerDevice copyWith({
    String? id,
    String? name,
    String? ip,
    int? port,
    String? platform,
    DateTime? lastSeen,
  }) {
    return PeerDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      ip: ip ?? this.ip,
      port: port ?? this.port,
      platform: platform ?? this.platform,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PeerDevice && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
