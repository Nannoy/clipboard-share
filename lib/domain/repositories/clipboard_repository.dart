import '../entities/clipboard_item.dart';
import '../entities/peer_device.dart';

abstract class ClipboardRepository {
  /// Read current system clipboard text
  Future<String?> readLocalClipboard();

  /// Write text to system clipboard
  Future<void> writeLocalClipboard(String text);

  /// Push clipboard to all known peers
  Future<void> pushToPeers(ClipboardItem item, List<PeerDevice> peers);

  /// Fetch latest clipboard from a specific peer
  Future<ClipboardItem?> fetchFromPeer(PeerDevice peer);
}
