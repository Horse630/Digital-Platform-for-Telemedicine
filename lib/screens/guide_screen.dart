import 'package:flutter/material.dart';

import '../language/ui_text.dart';
import '../services/auth_service.dart';
import '../services/chatbot_api.dart';

/// HKBU GenAI chatbot screen opened from the AI chatbot tile on Home.
///
/// Sends user questions to `POST /api/chatbot`, which calls the HKBU GenAI
/// REST v1 API (DeepSeek Flash) and stores the transcript in `chatbot_messages`.
class GuideScreen extends StatefulWidget {
  const GuideScreen({
    super.key,
    required this.authService,
    required this.user,
  });

  final AuthService authService;
  final SignedInUser user;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  late final ChatbotApi _api = ChatbotApi(
    authService: widget.authService,
    token: widget.user.token,
  );
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatbotMessageRecord> _messages = [];

  bool _loading = true;
  bool _sending = false;
  bool _clearing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final history = await _api.list();
      if (!mounted) {
        return;
      }
      setState(() {
        _messages
          ..clear()
          ..addAll(history.messages);
        _error = null;
      });
      _scrollToBottom();
    } on ChatbotException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _sending) {
      return;
    }
    if (preset == null) {
      _input.clear();
    }
    final optimistic = ChatbotMessageRecord(
      id: 'pending-${DateTime.now().microsecondsSinceEpoch}',
      speaker: 'user',
      text: text,
      createdAt: DateTime.now(),
    );
    setState(() {
      _sending = true;
      _error = null;
      _messages.add(optimistic);
    });
    _scrollToBottom();

    try {
      final reply = await _api.send(text);
      if (!mounted) {
        return;
      }
      setState(() {
        final index = _messages.indexOf(optimistic);
        if (index >= 0) {
          _messages[index] = reply.userMessage;
        } else {
          _messages.add(reply.userMessage);
        }
        _messages.add(reply.assistantMessage);
        _error = null;
      });
      _scrollToBottom();
    } on ChatbotException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.remove(optimistic);
        _error = error.message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizeMessage(context.l10n, error.message))),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  Future<void> _clear() async {
    if (_clearing || _sending || _messages.isEmpty) {
      return;
    }
    setState(() => _clearing = true);
    try {
      await _api.clear();
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.clear();
        _error = null;
      });
    } on ChatbotException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizeMessage(context.l10n, error.message))),
      );
    } finally {
      if (mounted) {
        setState(() => _clearing = false);
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) {
        return;
      }
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final prompts = [
      l10n.chatbotPromptAppointments,
      l10n.chatbotPromptMeetings,
      l10n.chatbotPromptDelivery,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiChatbot),
        actions: [
          if (_messages.isNotEmpty)
            IconButton(
              key: const Key('chatbotClearButton'),
              tooltip: l10n.chatbotClear,
              onPressed: (_clearing || _sending) ? null : _clear,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.smart_toy_outlined,
                    size: 18,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.chatbotHint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(child: _body(l10n, prompts)),
          if (_sending)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Row(
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.chatbotThinking,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('chatbotInputField'),
                      controller: _input,
                      enabled: !_sending,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 1000,
                      textInputAction: TextInputAction.send,
                      decoration: InputDecoration(
                        hintText: l10n.chatbotInputHint,
                        border: const OutlineInputBorder(),
                        isDense: true,
                        counterText: '',
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    key: const Key('chatbotSendButton'),
                    tooltip: l10n.send,
                    onPressed: _sending ? null : () => _send(),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l10n, List<String> prompts) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                localizeMessage(l10n, _error!),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _load,
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }
    if (_messages.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 16),
          Icon(
            Icons.smart_toy_outlined,
            size: 44,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.chatbotEmpty,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final prompt in prompts)
                ActionChip(
                  label: Text(prompt),
                  onPressed: _sending ? null : () => _send(prompt),
                ),
            ],
          ),
        ],
      );
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        return _ChatBubble(message: _messages[index]);
      },
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final ChatbotMessageRecord message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isUser = message.isUser;
    final local = message.createdAt.toLocal();
    final time = TimeOfDay.fromDateTime(local).format(context);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 460),
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SelectableText(message.text),
            ),
            const SizedBox(height: 2),
            Text(
              time,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
