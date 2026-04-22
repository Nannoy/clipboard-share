import 'dart:async';
import 'dart:io';
import 'package:bonsoir/bonsoir.dart';
import 'package:http/http.dart' as http;
import 'package:network_info_plus/network_info_plus.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/peer_device.dart';
import '../models/clipboard_item_model.dart';

abstract class NetworkDatasource {
  Future<String?> getLocalIp();
  Future<void> startServer({required void Function(ClipboardItemModel) onReceive});
  Future<void> stopServer();
  Future<void> startBroadcasting(String deviceName, String platform);
  Future<void> stopBroadcasting();
  Stream<PeerDevice> discoverPeers();
  Future<void> stopDiscovery();
  Future<List<PeerDevice>> scanSubnet();
  Future<void> pushToDevice(PeerDevice peer, ClipboardItemModel item);
  Future<ClipboardItemModel?> fetchFromDevice(PeerDevice peer);
  bool get isServerRunning;
}

class NetworkDatasourceImpl implements NetworkDatasource {
  final _networkInfo = NetworkInfo();

  HttpServer? _server;
  BonsoirBroadcast? _broadcast;
  BonsoirDiscovery? _discovery;

  ClipboardItemModel? _latestItem;

  @override
  bool get isServerRunning => _server != null;

  @override
  Future<String?> getLocalIp() async {
    try {
      return await _networkInfo.getWifiIP();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> startServer({required void Function(ClipboardItemModel) onReceive}) async {
    if (_server != null) return;

    final router = Router();

    router.get(AppConstants.pingEndpoint, (_) => Response.ok('pong'));

    router.get(AppConstants.clipboardEndpoint, (_) {
      if (_latestItem == null) {
        return Response.notFound('No clipboard content');
      }
      return Response.ok(
        _latestItem!.toJsonString(),
        headers: {'Content-Type': 'application/json'},
      );
    });

    router.post(AppConstants.clipboardEndpoint, (Request request) async {
      final body = await request.readAsString();
      final item = ClipboardItemModel.fromJsonString(body);
      _latestItem = item;
      onReceive(item);
      return Response.ok('OK');
    });

    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addHandler(router.call);

    _server = await shelf_io.serve(
      handler,
      InternetAddress.anyIPv4,
      AppConstants.serverPort,
    );
  }

  @override
  Future<void> stopServer() async {
    await _server?.close(force: true);
    _server = null;
  }

  @override
  Future<void> startBroadcasting(String deviceName, String platform) async {
    await _broadcast?.stop();

    final service = BonsoirService(
      name: deviceName,
      type: AppConstants.serviceType,
      port: AppConstants.serverPort,
      attributes: {'platform': platform},
    );

    _broadcast = BonsoirBroadcast(service: service);
    await _broadcast!.initialize();
    await _broadcast!.start();
  }

  @override
  Future<void> stopBroadcasting() async {
    await _broadcast?.stop();
    _broadcast = null;
  }

  @override
  Stream<PeerDevice> discoverPeers() async* {
    await _discovery?.stop();

    _discovery = BonsoirDiscovery(type: AppConstants.serviceType);
    await _discovery!.initialize();
    await _discovery!.start();

    await for (final event in _discovery!.eventStream!) {
      if (event is BonsoirDiscoveryServiceResolvedEvent) {
        final service = event.service;
        final ip = service.host;
        if (ip == null) continue;

        final platform = service.attributes['platform'] ?? 'Unknown';

        yield PeerDevice(
          id: '$ip:${service.port}',
          name: service.name,
          ip: ip,
          port: service.port,
          platform: platform,
          lastSeen: DateTime.now(),
        );
      }
    }
  }

  @override
  Future<void> stopDiscovery() async {
    await _discovery?.stop();
    _discovery = null;
  }

  /// Fallback: scan every host on the local /24 subnet for our server port.
  /// Runs up to 30 parallel probes at a time to finish in reasonable time.
  @override
  Future<List<PeerDevice>> scanSubnet() async {
    final localIp = await getLocalIp();
    if (localIp == null) return [];

    final parts = localIp.split('.');
    if (parts.length != 4) return [];
    final subnet = '${parts[0]}.${parts[1]}.${parts[2]}';

    final found = <PeerDevice>[];
    const concurrency = 30;
    const timeout = Duration(milliseconds: 800);

    for (var start = 1; start <= 254; start += concurrency) {
      final end = (start + concurrency - 1).clamp(1, 254);
      final batch = List.generate(end - start + 1, (i) => start + i);

      final results = await Future.wait(
        batch.map((host) async {
          final ip = '$subnet.$host';
          if (ip == localIp) return null; // skip self
          try {
            final uri = Uri.http('$ip:${AppConstants.serverPort}', AppConstants.pingEndpoint);
            final response = await http.get(uri).timeout(timeout);
            if (response.statusCode == 200 && response.body == 'pong') {
              // Try to fetch device info via clipboard endpoint
              final infoUri = Uri.http('$ip:${AppConstants.serverPort}', AppConstants.clipboardEndpoint);
              String deviceName = ip;
              String platform = 'Unknown';
              try {
                final infoResp = await http.get(infoUri).timeout(timeout);
                if (infoResp.statusCode == 200) {
                  final item = ClipboardItemModel.fromJsonString(infoResp.body);
                  deviceName = item.sourceDevice;
                  platform = item.sourcePlatform;
                }
              } catch (_) {}
              return PeerDevice(
                id: '$ip:${AppConstants.serverPort}',
                name: deviceName,
                ip: ip,
                port: AppConstants.serverPort,
                platform: platform,
                lastSeen: DateTime.now(),
              );
            }
          } catch (_) {}
          return null;
        }),
      );

      for (final peer in results) {
        if (peer != null) found.add(peer);
      }
    }

    return found;
  }

  @override
  Future<void> pushToDevice(PeerDevice peer, ClipboardItemModel item) async {
    final uri = Uri.http(
      '${peer.ip}:${peer.port}',
      AppConstants.clipboardEndpoint,
    );
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: item.toJsonString(),
        )
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) {
      throw Exception('Push rejected by ${peer.name}: ${response.statusCode}');
    }
  }

  @override
  Future<ClipboardItemModel?> fetchFromDevice(PeerDevice peer) async {
    final uri = Uri.http(
      '${peer.ip}:${peer.port}',
      AppConstants.clipboardEndpoint,
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      return ClipboardItemModel.fromJsonString(response.body);
    }
    return null;
  }
}
