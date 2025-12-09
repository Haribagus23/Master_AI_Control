import 'package:chatgpt_app_ui/utils/app_styles.dart';
import 'package:chatgpt_app_ui/utils/responsive.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/voice_provider.dart';

import '../widgets/getting_started_tips_builder.dart';
import '../widgets/input_field.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';

class Chat extends StatefulWidget {
  const Chat({super.key});

  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  bool showSteps = true;

  void _toggleSteps() {
    setState(() {
      showSteps = !showSteps;
    });
  }

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    final chatProvider = context.watch<ChatProvider>();
    final messages = chatProvider.messages;

    // Auto-hide steps if there are messages
    if (messages.isNotEmpty && showSteps) {
      showSteps = false;
    } else if (messages.isEmpty && !showSteps) {
      showSteps = true;
    }

    // Trigger scroll on new message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (messages.isNotEmpty) {
        // _scrollToBottom(); // Optional: might be redundant with reverse: true
      }
    });

    return Scaffold(
      backgroundColor: cWhite,
      appBar: _buildChatScreenAppBar(_toggleSteps),
      body: Stack(children: [
        Column(
          children: [
            SizedBox(height: SizeConfig.horizontalBlockSize! * 2),
            const Divider(
              color: cGrey,
              thickness: 1,
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.horizontalBlockSize! * 3),
                child: showSteps
                    ? const GettingStartedTipsBuilder()
                    : ListView.builder(
                        controller: _scrollController,
                        reverse: true, // Scroll to bottom
                        itemCount:
                            messages.length + (chatProvider.isLoading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (chatProvider.isLoading && index == 0) {
                            return const Align(
                              alignment: Alignment.centerLeft,
                              child: TypingIndicator(),
                            );
                          }

                          // Adjust index because of reverse list and loading indicator
                          final msgIndex =
                              chatProvider.isLoading ? index - 1 : index;
                          // Reverse the list for display
                          final message =
                              messages[messages.length - 1 - msgIndex];

                          return MessageBubble(
                            message: message.message,
                            isMe: message.sender.isUser,
                            isError: message.isError,
                            onRetry: message.isError
                                ? () => chatProvider.retryLastMessage()
                                : null,
                          );
                        },
                      ),
              ),
            ),
            // Space for InputField
            SizedBox(height: 80),
          ],
        ),
        const InputField()
      ]),
    );
  }

  AppBar _buildChatScreenAppBar(Function toggleSteps) {
    return AppBar(
      elevation: 0,
      backgroundColor: cWhite,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: cBlack),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border:
                  Border.all(color: cPrimaryBlue.withOpacity(0.2), width: 1),
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: cPrimaryBlue.withOpacity(0.1),
              backgroundImage: const AssetImage('assets/avatar.png'),
              // Fallback if asset missing:
              // child: const Icon(Icons.smart_toy_rounded, color: cPrimaryBlue, size: 20),
            ),
          ),
          SizedBox(width: SizeConfig.horizontalBlockSize! * 3),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ChatGPT',
                style: cBold.copyWith(
                  color: cPrimaryBlue,
                  fontSize: 18,
                )),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: cGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text('Online',
                    style: cSemiBold.copyWith(
                      color: cGrey.withOpacity(0.8),
                      fontSize: 12,
                    )),
              ],
            ),
          ]),
        ],
      ),
      actions: [
        Consumer<VoiceProvider>(
          builder: (context, voiceProvider, child) {
            return IconButton(
                splashRadius: 20,
                onPressed: () {
                  voiceProvider.toggleAutoRead();
                },
                icon: Icon(
                  voiceProvider.isAutoRead
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  color: voiceProvider.isAutoRead ? cPrimaryBlue : cGrey,
                ));
          },
        ),
        IconButton(
            splashRadius: 20,
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  title: const Text("Clear History"),
                  content: const Text(
                      "Are you sure you want to delete all messages?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        context.read<ChatProvider>().clearHistory();
                        Navigator.pop(context);
                      },
                      child: const Text("Clear",
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: cGrey,
            )),
        const SizedBox(width: 10),
      ],
    );
  }
}
