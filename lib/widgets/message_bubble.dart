import 'package:chatgpt_app_ui/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_markdown/flutter_markdown.dart';

class MessageBubble extends StatelessWidget {
  final String message;
  final bool isMe;
  final bool isError;
  final VoidCallback? onRetry;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.isError = false,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 50),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onLongPress: () {
                // Copy text to clipboard
                final data = ClipboardData(text: message);
                Clipboard.setData(data);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Text copied to clipboard"),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                color: isError
                    ? Colors.red[100]
                    : (isMe ? cPrimaryBlue : cSenderBubbleCar),
                child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: MarkdownBody(
                      data: message,
                      selectable: true,
                      styleSheet: MarkdownStyleSheet(
                        p: cSemiBold.copyWith(
                            color: isError
                                ? Colors.red[900]
                                : (isMe ? cWhite : cBlack),
                            fontSize: 16),
                        code: TextStyle(
                            backgroundColor:
                                isMe ? Colors.black26 : Colors.white70,
                            fontFamily: 'monospace',
                            fontSize: 14),
                        codeblockDecoration: BoxDecoration(
                          color: isMe ? Colors.black26 : Colors.white70,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    )),
              ),
            ),
            if (isError && onRetry != null)
              Padding(
                padding: const EdgeInsets.only(right: 15),
                child: TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 16, color: Colors.red),
                  label:
                      const Text("Retry", style: TextStyle(color: Colors.red)),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(50, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
