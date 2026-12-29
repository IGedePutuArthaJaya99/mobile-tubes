import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/seller/chat/models/chat_models.dart';
import 'http_config.dart';

class ChatHttpController {
  static const String baseUrl = HttpConfig.baseUrl;

  // CRUD
  static Future<void> createChat({
    required String name,
    String avatar = 'assets/images/Sakamoto.jpg',
    List<ChatMessage> messages = const [],
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/chats"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "avatar": avatar,
        "messages": messages.map((m) => m.toJson()).toList(),
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Gagal menambah data chat");
    }
  }

  static Future<List<ChatThread>> getChats() async {
    final response = await http.get(Uri.parse("$baseUrl/chats"));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<ChatThread> listChat = data
          .map((item) => ChatThread.fromJson(item as Map<String, dynamic>))
          .toList();
      return listChat;
    } else {
      throw Exception("Gagal memuat data chat");
    }
  }

  static Future<void> updateChat(ChatThread thread) async {
    final response = await http.put(
      Uri.parse("$baseUrl/chats/${thread.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(thread.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update data chat");
    }
  }

  static Future<void> deleteChat(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/chats/$id"));

    if (response.statusCode != 200) {
      throw Exception("Gagal delete data chat");
    }
  }
}
