import 'package:flutter/services.dart';

abstract class ClipboardLocalDatasource {
  Future<String?> readText();
  Future<void> writeText(String text);
}

class ClipboardLocalDatasourceImpl implements ClipboardLocalDatasource {
  @override
  Future<String?> readText() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      return data?.text;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }
}
