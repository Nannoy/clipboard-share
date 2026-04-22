import '../repositories/network_repository.dart';
import '../../core/utils/device_utils.dart';

class StartClipboardService {
  final NetworkRepository _networkRepository;

  StartClipboardService(this._networkRepository);

  Future<void> call({
    required void Function(String content, String fromDevice, String fromPlatform) onReceive,
  }) async {
    final deviceName = await DeviceUtils.getDeviceName();
    final platform = DeviceUtils.getPlatformName();

    await _networkRepository.startServer(onReceive: onReceive);
    await _networkRepository.startBroadcasting(deviceName, platform);
  }
}
