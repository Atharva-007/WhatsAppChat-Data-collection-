import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../shared/widgets/async_value_view.dart';
import '../controllers/chat_controller.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _picker = ImagePicker();
  String? _imagePath;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatControllerProvider);
    final isSending = messages.isLoading && messages.hasValue;
    return Scaffold(
      appBar: AppBar(title: Text('chat'.tr())),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AsyncValueView(
                value: messages,
                onRetry: () => ref.invalidate(chatControllerProvider),
                data: (items) => ListView.builder(
                  padding: const EdgeInsets.all(16),
                  reverse: false,
                  itemCount: items.length + (isSending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= items.length) {
                      return const _TypingBubble();
                    }
                    final message = items[index];
                    return _MessageBubble(message: message);
                  },
                ),
              ),
            ),
            if (_imagePath != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    const Icon(Icons.image_outlined),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_imagePath!)),
                    IconButton(
                      onPressed: () => setState(() => _imagePath = null),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Image',
                    onPressed: _pickImage,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'type_message'.tr(),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Voice',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Voice input will be connected later.'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.mic_none_outlined),
                  ),
                  IconButton.filled(
                    tooltip: 'Send',
                    onPressed: _send,
                    icon: const Icon(Icons.send_outlined),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1600,
    );
    if (file != null) setState(() => _imagePath = file.path);
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    _controller.clear();
    final imagePath = _imagePath;
    setState(() => _imagePath = null);
    await ref
        .read(chatControllerProvider.notifier)
        .send(text, imagePath: imagePath);
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final dynamic message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isFarmer = message.isFarmer as bool;
    return Align(
      alignment: isFarmer ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: MediaQuery.sizeOf(context).width * 0.78,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isFarmer
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: MarkdownBody(data: message.text as String),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Text('AI is typing...'),
      ),
    );
  }
}
