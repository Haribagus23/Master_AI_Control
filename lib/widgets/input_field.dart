import 'package:flutter/material.dart';
import '../utils/app_styles.dart';
import '../models/chat_message.dart';

import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/voice_provider.dart';

class InputField extends StatefulWidget {
  const InputField({super.key});

  @override
  State<InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<InputField> {
  final TextEditingController _controller = TextEditingController();

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();

    final chatProvider = context.read<ChatProvider>();
    final voiceProvider = context.read<VoiceProvider>();

    await chatProvider.sendMessage(text);

    if (!mounted) return;

    if (voiceProvider.isAutoRead) {
      final messages = chatProvider.messages;
      if (messages.isNotEmpty) {
        final lastMsg = messages.last;
        if (lastMsg.sender != MessageSender.user && !lastMsg.isError) {
          await voiceProvider.speak(lastMsg.message);
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20, right: 10, left: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        decoration: BoxDecoration(
          color: cWhite,
          boxShadow: const [
            BoxShadow(
              color: cGrey,
              offset: Offset(0, 5),
              blurRadius: 5.0,
              spreadRadius: 0.0,
            )
          ],
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                    hintText: "Hello chatGPT, how are you today ?",
                    hintStyle: cSemiBold.copyWith(
                        color: cPrimaryBlue.withValues(alpha: 0.5)),
                    border: InputBorder.none),
              ),
            ),
            // const Spacer(),
            Consumer<VoiceProvider>(
              builder: (context, voiceProvider, child) {
                return IconButton(
                  onPressed: () {
                    if (voiceProvider.isListening) {
                      voiceProvider.stopListening();
                    } else {
                      voiceProvider.startListening((text) {
                        _controller.text = text;
                        // Move cursor to end
                        _controller.selection = TextSelection.fromPosition(
                            TextPosition(offset: _controller.text.length));
                      });
                    }
                  },
                  icon: Icon(
                    voiceProvider.isListening ? Icons.mic : Icons.mic_none,
                    color: voiceProvider.isListening ? Colors.red : cGrey,
                  ),
                );
              },
            ),
            IconButton(
                onPressed: _sendMessage,
                icon: const Icon(
                  Icons.send_rounded,
                  color: cPrimaryBlue,
                )),
          ],
        ),
      ),
    );
  }
}
