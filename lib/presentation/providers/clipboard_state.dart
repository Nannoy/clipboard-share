import '../../domain/entities/clipboard_item.dart';
import '../../domain/entities/peer_device.dart';

class ClipboardState {
  final List<ClipboardItem> items;
  final List<PeerDevice> peers;
  final String? localIp;
  final String? deviceName;
  final bool isServiceRunning;
  final bool isPushing;
  final bool isScanning;
  final String? errorMessage;
  final String? statusMessage;

  const ClipboardState({
    this.items = const [],
    this.peers = const [],
    this.localIp,
    this.deviceName,
    this.isServiceRunning = false,
    this.isPushing = false,
    this.isScanning = false,
    this.errorMessage,
    this.statusMessage,
  });

  ClipboardState copyWith({
    List<ClipboardItem>? items,
    List<PeerDevice>? peers,
    String? localIp,
    String? deviceName,
    bool? isServiceRunning,
    bool? isPushing,
    bool? isScanning,
    String? errorMessage,
    String? statusMessage,
    bool clearError = false,
    bool clearStatus = false,
  }) {
    return ClipboardState(
      items: items ?? this.items,
      peers: peers ?? this.peers,
      localIp: localIp ?? this.localIp,
      deviceName: deviceName ?? this.deviceName,
      isServiceRunning: isServiceRunning ?? this.isServiceRunning,
      isPushing: isPushing ?? this.isPushing,
      isScanning: isScanning ?? this.isScanning,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      statusMessage: clearStatus ? null : statusMessage ?? this.statusMessage,
    );
  }
}
