import 'package:flutter/material.dart';
import '../../../../app/app_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/product_thumb.dart';

class SellerChatScreen extends StatelessWidget {
  const SellerChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final threads = AppScope.of(context).chat.threads;
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: threads.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final thread = threads[i];
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ChatRoomScreen(threadId: thread.id)),
          ),
          child: AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipOval(
                  child: ProductThumb(
                    path: thread.avatar,
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    borderRadius: 23,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(thread.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(
                        thread.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.gray),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.gray),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key, required this.threadId});

  final String threadId;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _send() {
    AppScope.of(context).chat.sendMessage(widget.threadId, _msgCtrl.text);
    _msgCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final threads = AppScope.of(context).chat.threads;
    final thread = threads.firstWhere(
      (t) => t.id == widget.threadId,
      orElse: () => threads.first,
    );

    return Scaffold(
      appBar: AppBar(title: Text(thread.name)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: thread.messages.length,
              itemBuilder: (ctx, i) {
                final m = thread.messages[i];
                return Align(
                  alignment: m.isSeller ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      color: m.isSeller ? AppColors.brand : AppColors.pureWhite,
                      borderRadius: BorderRadius.circular(12),
                      border: m.isSeller ? null : Border.all(color: AppColors.lightGray),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          m.text,
                          style: TextStyle(
                            fontSize: 13,
                            color: m.isSeller ? AppColors.pureWhite : AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          m.time,
                          style: TextStyle(
                            fontSize: 10,
                            color: m.isSeller ? Colors.white70 : AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.pureWhite,
              border: Border(top: BorderSide(color: AppColors.lightGray)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(hintText: 'Tulis balasan pesan...'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: AppColors.brand),
                  onPressed: _send,
                  icon: const Icon(Icons.send, color: AppColors.pureWhite),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
