import 'dart:convert';
import '../../domain/entities/clipboard_item.dart';

class ClipboardItemModel extends ClipboardItem {
  const ClipboardItemModel({
    required super.id,
    required super.content,
    required super.timestamp,
    required super.sourceDevice,
    required super.sourcePlatform,
  });

  factory ClipboardItemModel.fromJson(Map<String, dynamic> json) {
    return ClipboardItemModel(
      id: json['id'] as String,
      content: json['content'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      sourceDevice: json['sourceDevice'] as String,
      sourcePlatform: json['sourcePlatform'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'sourceDevice': sourceDevice,
      'sourcePlatform': sourcePlatform,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  factory ClipboardItemModel.fromJsonString(String jsonString) {
    return ClipboardItemModel.fromJson(
      jsonDecode(jsonString) as Map<String, dynamic>,
    );
  }

  factory ClipboardItemModel.fromEntity(ClipboardItem item) {
    return ClipboardItemModel(
      id: item.id,
      content: item.content,
      timestamp: item.timestamp,
      sourceDevice: item.sourceDevice,
      sourcePlatform: item.sourcePlatform,
    );
  }
}
