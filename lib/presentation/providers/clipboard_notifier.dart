import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/device_utils.dart';
import '../../data/datasources/clipboard_local_datasource.dart';
import '../../data/datasources/network_datasource.dart';
import '../../data/models/clipboard_item_model.dart';
import '../../data/repositories/clipboard_repository_impl.dart';
import '../../data/repositories/network_repository_impl.dart';
import '../../domain/entities/clipboard_item.dart';
import '../../domain/entities/peer_device.dart';
import '../../domain/usecases/push_clipboard.dart';
import '../../domain/usecases/start_clipboard_service.dart';
import 'clipboard_state.dart';

// ── dependency providers ──────────────────────────────────────────────────────

final networkDatasourceProvider = Provider<NetworkDatasource>(
  (_) => NetworkDatasourceImpl(),
);

final clipboardLocalDatasourceProvider = Provider<ClipboardLocalDatasource>(
  (_) => ClipboardLocalDatasourceImpl(),
);

final networkRepositoryProvider = Provider(
  (ref) => NetworkRepositoryImpl(ref.watch(networkDatasourceProvider)),
);

final clipboardRepositoryProvider = Provider(
  (ref) => ClipboardRepositoryImpl(
    ref.watch(clipboardLocalDatasourceProvider),
    ref.watch(networkDatasourceProvider),
  ),
);

final startClipboardServiceProvider = Provider(
  (ref) => StartClipboardService(ref.watch(networkRepositoryProvider)),
);

final pushClipboardProvider = Provider(
  (ref) => PushClipboard(ref.watch(clipboardRepositoryProvider)),
);

// ── main state notifier ───────────────────────────────────────────────────────

final clipboardNotifierProvider =
    NotifierProvider<ClipboardNotifier, ClipboardState>(
  ClipboardNotifier.new,
);

class ClipboardNotifier extends Notifier<ClipboardState> {
  final _uuid = const Uuid();
  StreamSubscription<PeerDevice>? _discoverySubscription;

  @override
  ClipboardState build() {
    ref.onDispose(() {
      _discoverySubscription?.cancel();
      ref.read(networkRepositoryProvider).stopServer();
      ref.read(networkRepositoryProvider).stopBroadcasting();
      ref.read(networkRepositoryProvider).stopDiscovery();
    });
    // trigger async init after build
    Future.microtask(_init);
    return const ClipboardState();
  }

  Future<void> _init() async {
    final deviceName = await DeviceUtils.getDeviceName();
    final localIp = await ref.read(networkRepositoryProvider).getLocalIpAddress();
    state = state.copyWith(deviceName: deviceName, localIp: localIp);
    await startService();
  }

  Future<void> startService() async {
    final startService = ref.read(startClipboardServiceProvider);
    try {
      await startService(
        onReceive: (content, fromDevice, fromPlatform) {
          _addItem(ClipboardItemModel(
            id: _uuid.v4(),
            content: content,
            timestamp: DateTime.now(),
            sourceDevice: fromDevice,
            sourcePlatform: fromPlatform,
          ));
          state = state.copyWith(
            statusMessage: 'Received from $fromDevice',
          );
        },
      );
      state = state.copyWith(isServiceRunning: true, clearError: true);
      _startDiscovery();
      // Also do an immediate subnet scan as mDNS can be slow/unreliable
      Future.delayed(const Duration(seconds: 2), scanForPeers);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to start service: $e');
    }
  }

  void _startDiscovery() {
    _discoverySubscription?.cancel();
    final networkRepo = ref.read(networkRepositoryProvider);
    _discoverySubscription = networkRepo.discoverPeers().listen(
      (peer) {
        final peers = List<PeerDevice>.from(state.peers);
        final idx = peers.indexWhere((p) => p.id == peer.id);
        if (idx >= 0) {
          peers[idx] = peer;
        } else {
          peers.add(peer);
        }
        state = state.copyWith(peers: peers);
      },
      onError: (_) {/* ignore discovery errors */},
    );
  }

  Future<void> pushCurrentClipboard() async {
    if (state.isPushing) return;
    state = state.copyWith(isPushing: true, clearError: true);

    final clipboardRepo = ref.read(clipboardRepositoryProvider);
    final pushUsecase = ref.read(pushClipboardProvider);

    try {
      final content = await clipboardRepo.readLocalClipboard();
      if (content == null || content.trim().isEmpty) {
        state = state.copyWith(
          isPushing: false,
          errorMessage: 'Clipboard is empty',
        );
        return;
      }

      final item = await clipboardRepo.buildItemFromLocal(content);
      _addItem(item);

      if (state.peers.isNotEmpty) {
        await pushUsecase(item: item, peers: state.peers);
        state = state.copyWith(
          isPushing: false,
          statusMessage: 'Pushed to ${state.peers.length} device(s)',
        );
      } else {
        state = state.copyWith(
          isPushing: false,
          statusMessage: 'Saved locally (no peers found)',
        );
      }
    } catch (e) {
      state = state.copyWith(isPushing: false, errorMessage: 'Push failed: $e');
    }
  }

  Future<void> copyItemToLocalClipboard(ClipboardItem item) async {
    final clipboardRepo = ref.read(clipboardRepositoryProvider);
    try {
      await clipboardRepo.writeLocalClipboard(item.content);
      state = state.copyWith(statusMessage: 'Copied to clipboard!');
    } catch (e) {
      state = state.copyWith(errorMessage: 'Copy failed: $e');
    }
  }

  void removeItem(String id) {
    final items = state.items.where((i) => i.id != id).toList();
    state = state.copyWith(items: items);
  }

  void clearAll() {
    state = state.copyWith(items: []);
  }

  Future<void> updateDeviceName(String name) async {
    await DeviceUtils.saveDeviceName(name);
    state = state.copyWith(deviceName: name);
    // Re-broadcast with the new name so peers see the updated device name
    final networkRepo = ref.read(networkRepositoryProvider);
    await networkRepo.stopBroadcasting();
    await networkRepo.startBroadcasting(name, DeviceUtils.getPlatformName());
  }

  void _addItem(ClipboardItem item) {
    final items = [item, ...state.items];
    if (items.length > AppConstants.maxClipboardItems) {
      items.removeLast();
    }
    state = state.copyWith(items: items);
  }

  /// Scan the local subnet for ClipShare peers (fallback to mDNS).
  Future<void> scanForPeers() async {
    if (state.isScanning) return;
    state = state.copyWith(isScanning: true);
    try {
      final networkRepo = ref.read(networkRepositoryProvider);
      final found = await networkRepo.scanSubnet();
      if (found.isNotEmpty) {
        final peers = List<PeerDevice>.from(state.peers);
        for (final peer in found) {
          final idx = peers.indexWhere((p) => p.id == peer.id);
          if (idx >= 0) {
            peers[idx] = peer;
          } else {
            peers.add(peer);
          }
        }
        state = state.copyWith(
          peers: peers,
          isScanning: false,
          statusMessage: 'Found ${found.length} device(s)',
        );
      } else {
        state = state.copyWith(
          isScanning: false,
          statusMessage: state.peers.isEmpty ? 'No devices found on network' : null,
        );
      }
    } catch (e) {
      state = state.copyWith(isScanning: false, errorMessage: 'Scan failed: $e');
    }
  }

  void clearStatus() => state = state.copyWith(clearStatus: true);
  void clearError() => state = state.copyWith(clearError: true);
}
