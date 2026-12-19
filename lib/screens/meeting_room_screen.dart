import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../language/ui_text.dart';
import '../services/auth_service.dart';
import '../services/meeting_api.dart';
import '../services/meeting_call.dart';

/// The room after a doctor hosts a visit or a patient joins one.
///
/// A patient stays in the waiting room until the doctor lets them in.
/// After that, the camera, microphone, and chat are in this room.
class MeetingRoomScreen extends StatefulWidget {
  const MeetingRoomScreen({
    super.key,
    required this.authService,
    required this.token,
    required this.meeting,
    required this.host,
    required this.selfName,
  });

  final AuthService authService;
  final String token;
  final MeetingRecord meeting;
  final bool host;
  final String selfName;

  @override
  State<MeetingRoomScreen> createState() => _MeetingRoomScreenState();
}

class _MeetingRoomScreenState extends State<MeetingRoomScreen> {
  late MeetingRecord _meeting = widget.meeting;
  late final MeetingCall _call = MeetingCall(
    api: _api,
    appointmentId: widget.meeting.appointmentId,
    host: widget.host,
  );
  final _chat = TextEditingController();
  final _chatScroll = ScrollController();
  Timer? _poll;
  String? _error;
  String? _chatError;
  List<MeetingChatLine> _lines = const [];
  bool _ticking = false;
  bool _sending = false;

  MeetingApi get _api => MeetingApi(authService: widget.authService, token: widget.token);

  @override
  void initState() {
    super.initState();
    _call.addListener(_onCall);
    _poll = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    if (widget.host) {
      unawaited(_call.prepare());
    }
    unawaited(_tick());
  }

  @override
  void dispose() {
    _poll?.cancel();
    _call.removeListener(_onCall);
    unawaited(_call.stop());
    _chat.dispose();
    _chatScroll.dispose();
    super.dispose();
  }

  void _onCall() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _tick() async {
    if (_ticking) {
      return;
    }
    _ticking = true;
    try {
      final next = await _api.read(_meeting.appointmentId);
      if (!mounted) {
        return;
      }
      setState(() {
        _meeting = next;
        _error = null;
      });
      if (next.status == 'ended') {
        await _call.stop();
        return;
      }
      final inRoom = widget.host || next.admitted;
      if (!inRoom) {
        return;
      }
      unawaited(_call.prepare());
      if (next.admitted) {
        await _call.sync(next.callGeneration);
      }
      await _loadChat();
    } on MeetingException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      _ticking = false;
    }
  }

  Future<void> _loadChat() async {
    try {
      final lines = await _api.messages(_meeting.appointmentId);
      if (!mounted) {
        return;
      }
      setState(() {
        _lines = lines;
        _chatError = null;
      });
      _scrollChat();
    } on MeetingException catch (error) {
      if (mounted) {
        setState(() => _chatError = error.message);
      }
    }
  }

  void _scrollChat() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_chatScroll.hasClients) {
        return;
      }
      _chatScroll.jumpTo(_chatScroll.position.maxScrollExtent);
    });
  }

  Future<void> _admit() async {
    try {
      final next = await _api.admit(_meeting.appointmentId);
      if (mounted) {
        setState(() => _meeting = next);
      }
      await _call.sync(next.callGeneration);
    } on MeetingException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    }
  }

  Future<void> _end() async {
    try {
      final next = await _api.end(_meeting.appointmentId);
      await _call.stop();
      if (mounted) {
        setState(() => _meeting = next);
      }
    } on MeetingException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    }
  }

  Future<void> _sendChat() async {
    final text = _chat.text.trim();
    if (text.isEmpty || _sending) {
      return;
    }
    setState(() => _sending = true);
    try {
      await _api.sendMessage(_meeting.appointmentId, text);
      _chat.clear();
      await _loadChat();
    } on MeetingException catch (error) {
      if (mounted) {
        setState(() => _chatError = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final ended = _meeting.status == 'ended';
    final showCall = !ended && (widget.host || _meeting.admitted);
    final otherName = widget.host ? _meeting.patientName : _meeting.doctorName;
    final error = _error ?? _call.error;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(showCall ? l10n.inTheMeeting : (ended ? l10n.meetingEnded : l10n.waitingRoom)),
            Text(
              '${l10n.roomNumber} ${_meeting.roomCode}',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
      body: showCall
          ? _CallBody(
              call: _call,
              otherName: otherName,
              selfName: widget.selfName,
              lines: _lines,
              chat: _chat,
              chatScroll: _chatScroll,
              sending: _sending,
              chatError: _chatError,
              host: widget.host,
              waiting: _meeting.waiting && !_meeting.admitted,
              error: error,
              onMic: () => _call.setMic(!_call.micOn),
              onCamera: () => _call.setCamera(!_call.cameraOn),
              onEnd: widget.host ? _end : null,
              onAdmit: _admit,
              onSend: _sendChat,
            )
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (error != null)
                    Text(localizeMessage(l10n, error), style: TextStyle(color: scheme.error)),
                  if (ended)
                    Text(l10n.meetingEnded)
                  else
                    Text(l10n.waitingForDoctor),
                ],
              ),
            ),
    );
  }
}

class _CallBody extends StatelessWidget {
  const _CallBody({
    required this.call,
    required this.otherName,
    required this.selfName,
    required this.lines,
    required this.chat,
    required this.chatScroll,
    required this.sending,
    required this.chatError,
    required this.host,
    required this.waiting,
    required this.error,
    required this.onMic,
    required this.onCamera,
    required this.onEnd,
    required this.onAdmit,
    required this.onSend,
  });

  final MeetingCall call;
  final String otherName;
  final String selfName;
  final List<MeetingChatLine> lines;
  final TextEditingController chat;
  final ScrollController chatScroll;
  final bool sending;
  final String? chatError;
  final bool host;
  final bool waiting;
  final String? error;
  final VoidCallback onMic;
  final VoidCallback onCamera;
  final VoidCallback? onEnd;
  final VoidCallback onAdmit;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final video = _VideoStage(
      call: call,
      otherName: otherName,
      selfName: selfName,
      host: host,
      waiting: waiting,
      error: error,
      onMic: onMic,
      onCamera: onCamera,
      onEnd: onEnd,
      onAdmit: onAdmit,
    );
    final messages = _ChatPanel(
      lines: lines,
      chat: chat,
      scroll: chatScroll,
      sending: sending,
      error: chatError,
      onSend: onSend,
    );
    if (wide) {
      return Row(
        children: [
          Expanded(child: video),
          SizedBox(width: 320, child: messages),
        ],
      );
    }
    return Column(
      children: [
        Expanded(flex: 3, child: video),
        Expanded(flex: 2, child: messages),
      ],
    );
  }
}

class _VideoStage extends StatelessWidget {
  const _VideoStage({
    required this.call,
    required this.otherName,
    required this.selfName,
    required this.host,
    required this.waiting,
    required this.error,
    required this.onMic,
    required this.onCamera,
    required this.onEnd,
    required this.onAdmit,
  });

  final MeetingCall call;
  final String otherName;
  final String selfName;
  final bool host;
  final bool waiting;
  final String? error;
  final VoidCallback onMic;
  final VoidCallback onCamera;
  final VoidCallback? onEnd;
  final VoidCallback onAdmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: call.remoteVisible && call.renderersReady
                ? RTCVideoView(
                    call.remoteRenderer,
                    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                  )
                : _NamePlate(name: otherName, caption: l10n.videoNotSent),
          ),
          Positioned(
            right: 16,
            top: 16,
            width: 140,
            height: 180,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: const Color(0xFF1F2933),
                child: call.ready && call.cameraOn && call.renderersReady
                    ? RTCVideoView(
                        call.localRenderer,
                        mirror: true,
                        objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      )
                    : _NamePlate(name: selfName, caption: ''),
              ),
            ),
          ),
          if (error != null)
            Positioned(
              left: 16,
              right: 170,
              top: 16,
              child: Text(localizeMessage(l10n, error!), style: TextStyle(color: scheme.error)),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (host && waiting) ...[
                  Text(
                    l10n.patientWaiting(otherName),
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: onAdmit, child: Text(l10n.letThemIn)),
                  const SizedBox(height: 12),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _RoundButton(
                      key: const Key('meetingMicButton'),
                      icon: call.micOn ? Icons.mic : Icons.mic_off,
                      tooltip: call.micOn ? l10n.muteMic : l10n.unmuteMic,
                      onPressed: onMic,
                    ),
                    const SizedBox(width: 12),
                    _RoundButton(
                      key: const Key('meetingCameraButton'),
                      icon: call.cameraOn ? Icons.videocam : Icons.videocam_off,
                      tooltip: call.cameraOn ? l10n.turnCameraOff : l10n.turnCameraOn,
                      onPressed: onCamera,
                    ),
                    if (onEnd != null) ...[
                      const SizedBox(width: 12),
                      _RoundButton(
                        icon: Icons.call_end,
                        tooltip: l10n.endMeeting,
                        onPressed: onEnd!,
                        color: scheme.error,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NamePlate extends StatelessWidget {
  const _NamePlate({required this.name, required this.caption});

  final String name;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person, color: Colors.white, size: 48),
            const SizedBox(height: 8),
            Text(name, style: const TextStyle(color: Colors.white), textAlign: TextAlign.center),
            if (caption.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(caption, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(backgroundColor: color ?? Colors.white24, foregroundColor: Colors.white),
      icon: Icon(icon),
    );
  }
}

class _ChatPanel extends StatelessWidget {
  const _ChatPanel({
    required this.lines,
    required this.chat,
    required this.scroll,
    required this.sending,
    required this.error,
    required this.onSend,
  });

  final List<MeetingChatLine> lines;
  final TextEditingController chat;
  final ScrollController scroll;
  final bool sending;
  final String? error;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(l10n.meetingChat, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(localizeMessage(l10n, error!), style: TextStyle(color: scheme.error)),
            ),
          Expanded(
            child: lines.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(l10n.noMeetingChat),
                  )
                : ListView.builder(
                    controller: scroll,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: lines.length,
                    itemBuilder: (context, index) {
                      final line = lines[index];
                      final clock = _clock(line.sentAt);
                      return Align(
                        alignment: line.mine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          constraints: const BoxConstraints(maxWidth: 260),
                          decoration: BoxDecoration(
                            color: line.mine ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(line.senderName, style: Theme.of(context).textTheme.labelSmall),
                              Text(line.text),
                              Text(clock, style: Theme.of(context).textTheme.labelSmall),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('meetingChatField'),
                    controller: chat,
                    maxLength: 500,
                    decoration: InputDecoration(
                      hintText: l10n.meetingChatHint,
                      counterText: '',
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const Key('meetingChatSend'),
                  tooltip: l10n.sendChat,
                  onPressed: sending ? null : onSend,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _clock(DateTime time) {
  final local = time.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
