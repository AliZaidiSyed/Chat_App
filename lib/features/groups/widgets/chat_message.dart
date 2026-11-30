import 'package:chat_app/core/utils/current_time.dart';
import 'package:chat_app/features/groups/models/group_message_model.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/core/theme/app_colors.dart';

class ChatMessage extends StatelessWidget {
  final GroupMessageModel message;
  final bool isMe;

  const ChatMessage({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final hasImage = message.imageUrl != null && message.imageUrl!.isNotEmpty;

    final hasPhoto =
        message.senderPhotoURL != null && message.senderPhotoURL!.isNotEmpty;

    final senderName = message.senderName.isNotEmpty
        ? message.senderName
        : 'User';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe)
              CircleAvatar(
                radius: 16,
                backgroundImage: hasPhoto
                    ? NetworkImage(message.senderPhotoURL!)
                    : null,
                child: !hasPhoto ? Text(senderName[0].toUpperCase()) : null,
              ),

            if (!isMe) const SizedBox(width: 8),

            Flexible(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: (MediaQuery.sizeOf(context).width * 0.70)
                      .clamp(0.0, 560.0)
                      .toDouble(),
                ),
                padding: EdgeInsets.all(hasImage ? 5 : 10),
                decoration: BoxDecoration(
                  color: isMe
                      ? AppColors.primarySoft
                      : AppColors.incomingBubble,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isMe ? 18 : 5),
                    bottomRight: Radius.circular(isMe ? 5 : 18),
                  ),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isMe)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          senderName,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                    if (hasImage)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.network(
                          message.imageUrl!,
                          width: (MediaQuery.sizeOf(context).width * 0.62)
                              .clamp(0.0, 496.0)
                              .toDouble(),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Padding(
                              padding: EdgeInsets.all(15),
                              child: Icon(Icons.broken_image, size: 35),
                            );
                          },
                        ),
                      ),

                    if (message.message.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: hasImage ? 6 : 0),
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          crossAxisAlignment: WrapCrossAlignment.end,
                          spacing: 8,
                          children: [
                            Text(
                              message.message,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                              ),
                            ),

                            currentTime(
                              message.timestamp,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (hasImage && message.message.isEmpty)
                      Align(
                        alignment: Alignment.centerRight,
                        child: currentTime(
                          message.timestamp,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
