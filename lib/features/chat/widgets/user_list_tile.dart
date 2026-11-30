import 'package:chat_app/features/chat/models/user_list_model.dart';
import 'package:chat_app/features/chat/models/user_model.dart';
import 'package:chat_app/features/chat/providers/user_list_provider.dart';
import 'package:chat_app/features/chat/providers/user_status_provider.dart';
import 'package:chat_app/features/chat/screens/chat_screen/chat_screen.dart';
import 'package:chat_app/core/utils/chat_id.dart';
import 'package:chat_app/core/widgets/app_snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserListTile extends ConsumerWidget {
  final UserModel user;

  const UserListTile({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(userListProvider(user));
    final notifier = ref.read(userListProvider(user).notifier);

    return ListTile(
      leading: CircleAvatar(
        backgroundImage: (user.photoURL != null && user.photoURL!.isNotEmpty)
            ? NetworkImage(user.photoURL!)
            : null,
        child: (user.photoURL == null || user.photoURL!.isEmpty)
            ? Text(user.name.isNotEmpty ? user.name[0].toLowerCase() : "U")
            : null,
      ),
      title: Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Consumer(
        builder: (context, ref, _) {
          final statusAsync = ref.watch(userStatusProvider(user.uid));
          return statusAsync.when(
            data: (isOnline) => Text(
              isOnline ? "Online" : "Offline",
              style: TextStyle(color: isOnline ? Colors.green : Colors.grey),
            ),
            error: (_, _) => Text(user.email),
            loading: () => Text(user.email),
          );
        },
      ),
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: (MediaQuery.sizeOf(context).width * 0.42)
              .clamp(0.0, 170.0)
              .toDouble(),
        ),
        child: _buildTrailingWidget(context, ref, state, notifier),
      ),
    );
  }

  Widget _buildTrailingWidget(
    BuildContext context,
    WidgetRef ref,
    UserListTileState state,
    UserListNotifier notifier,
  ) {
    if (state.isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (state.areFriends) {
      return MaterialButton(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        color: Colors.green,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onPressed: () => _navigateToChat(context),
        child: buttonName(Icons.chat, "Chat"),
      );
    }
    if (state.requestStatus == "pending") {
      if (state.isRequestSender) {
        return ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.pending_actions, color: Colors.black, size: 20),
                SizedBox(width: 3),
                Flexible(
                  child: Text(
                    "Pending",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        return MaterialButton(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: Colors.orange,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          onPressed: () async {
            final result = await notifier.acceptRequest();
            if (result == "success" && context.mounted) {
              showAppSnackbar(
                context: context,
                type: SnackbarType.success,
                description: "Request Accepted",
              );
            } else {
              if (context.mounted) {
                showAppSnackbar(
                  context: context,
                  type: SnackbarType.error,
                  description: "Failed:$result",
                );
              }
            }
          },
          child: buttonName(Icons.done, "Accept"),
        );
      }
    }
    return MaterialButton(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 0,
      color: Colors.blueAccent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onPressed: () async {
        final result = await notifier.sendRequest();
        if (result == "success" && context.mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.success,
            description: "Request Send Successfully",
          );
        } else {
          if (context.mounted) {
            showAppSnackbar(
              context: context,
              type: SnackbarType.error,
              description: result,
            );
          }
        }
      },
      child: buttonName(Icons.person, "Add Friends"),
    );
  }

  Widget buttonName(IconData icon, String name) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 32),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToChat(BuildContext context) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    final chatId = generateChatId(currentUserId, user.uid);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(chatId: chatId, otherUser: user),
      ),
    );
  }
}
