import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'meeting_api.dart';
import 'meeting_ice.dart';

/// Camera, microphone, and the direct connection between the two people.
///
/// The server only stores the setup notes. The picture and voice are not uploaded.
class MeetingCall extends ChangeNotifier {
  MeetingCall({
    required this.api,
    required this.appointmentId,
    required this.host,
  });

  final MeetingApi api;
  final String appointmentId;
  final bool host;

  final localRenderer = RTCVideoRenderer();
  final remoteRenderer = RTCVideoRenderer();

  bool renderersReady = false;
  bool ready = false;
  bool remoteVisible = false;
  bool micOn = true;
  bool cameraOn = true;
  String? error;

  RTCPeerConnection? _pc;
  MediaStream? _local;
  int _generation = -1;
  String _offer = '';
  String _answer = '';
  int _seen = 0;
  final List<MeetingCandidate> _pending = [];
  bool _opening = false;
  bool _syncing = false;
  bool _closed = false;
  bool _captureDone = false;

  /// Opens the camera when this browser can. A second website on the same
  /// computer often cannot, and the call still continues without it.
  Future<void> prepare() async {
    if (_closed || _opening || _captureDone) {
      return;
    }
    _opening = true;
    try {
      if (!renderersReady) {
        await localRenderer.initialize();
        await remoteRenderer.initialize();
        renderersReady = true;
        notifyListeners();
      }
      _local = await _openCapture();
      if (_closed) {
        return;
      }
      if (_local != null) {
        localRenderer.srcObject = _local;
        ready = true;
        error = null;
      } else {
        error = 'This browser could not open the camera. You can still see and hear the other person.';
      }
    } catch (_) {
      error = 'This browser could not open the camera. You can still see and hear the other person.';
    } finally {
      _captureDone = true;
      _opening = false;
    }
    notifyListeners();
  }

  Future<MediaStream?> _openCapture() async {
    final attempts = <Map<String, dynamic>>[
      {
        'audio': {'echoCancellation': true, 'noiseSuppression': true},
        'video': {'facingMode': 'user'},
      },
      {'audio': true},
      {'video': {'facingMode': 'user'}},
    ];
    for (final constraints in attempts) {
      try {
        final stream = await navigator.mediaDevices.getUserMedia(constraints).timeout(const Duration(seconds: 12));
        if (_closed) {
          for (final track in stream.getTracks()) {
            await track.stop();
          }
          return null;
        }
        return stream;
      } catch (_) {
        // The camera may already be open in the other browser.
      }
    }
    return null;
  }

  void setMic(bool on) {
    micOn = on;
    for (final track in _local?.getAudioTracks() ?? const <MediaStreamTrack>[]) {
      track.enabled = on;
    }
    notifyListeners();
  }

  void setCamera(bool on) {
    cameraOn = on;
    for (final track in _local?.getVideoTracks() ?? const <MediaStreamTrack>[]) {
      track.enabled = on;
    }
    notifyListeners();
  }

  Future<void> sync(int generation) async {
    if (_closed || !_captureDone || !renderersReady || _syncing) {
      return;
    }
    _syncing = true;
    try {
      if (generation != _generation) {
        await _closePeer();
        _generation = generation;
        _offer = '';
        _answer = '';
        _seen = 0;
        _pending.clear();
        if (remoteVisible) {
          remoteVisible = false;
          remoteRenderer.srcObject = null;
          notifyListeners();
        }
      }
      if (host && _pc == null) {
        await _makeOffer();
      }
      final signal = await api.readSignal(appointmentId);
      if (_closed || signal.generation != _generation) {
        return;
      }
      if (!host && signal.offer.isNotEmpty && signal.offer != _offer) {
        await _acceptOffer(signal.offer);
      }
      if (host && signal.answer.isNotEmpty && signal.answer != _answer && _pc != null) {
        _answer = signal.answer;
        await _pc!.setRemoteDescription(RTCSessionDescription(signal.answer, 'answer'));
        await _flush();
      }
      _collect(signal);
    } catch (_) {
      // The next poll tries again.
    } finally {
      _syncing = false;
    }
  }

  Future<void> stop() async {
    if (_closed) {
      return;
    }
    _closed = true;
    await _closePeer();
    final local = _local;
    _local = null;
    if (local != null) {
      for (final track in local.getTracks()) {
        await track.stop();
      }
      await local.dispose();
    }
    if (renderersReady) {
      renderersReady = false;
      await localRenderer.dispose();
      await remoteRenderer.dispose();
    }
  }

  Future<void> _makeOffer() async {
    final pc = await _newPeer();
    try {
      final offer = await pc.createOffer(const {});
      await pc.setLocalDescription(offer);
      final sdp = (await pc.getLocalDescription())?.sdp ?? offer.sdp ?? '';
      if (sdp.isEmpty || _closed) {
        await _closePeer();
        return;
      }
      await api.sendSignal(appointmentId, kind: 'offer', sdp: sdp, generation: _generation);
      _offer = sdp;
    } catch (_) {
      await _closePeer();
    }
  }

  Future<void> _acceptOffer(String sdp) async {
    final pc = await _newPeer();
    try {
      await pc.setRemoteDescription(RTCSessionDescription(sdp, 'offer'));
      final answer = await pc.createAnswer(const {});
      await pc.setLocalDescription(answer);
      final local = (await pc.getLocalDescription())?.sdp ?? answer.sdp ?? '';
      if (local.isEmpty || _closed) {
        await _closePeer();
        return;
      }
      await api.sendSignal(appointmentId, kind: 'answer', sdp: local, generation: _generation);
      _offer = sdp;
      _answer = local;
      await _flush();
    } catch (_) {
      await _closePeer();
      _offer = '';
    }
  }

  Future<RTCPeerConnection> _newPeer() async {
    await _closePeer();
    final pc = await createPeerConnection({
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ],
    });
    final generation = _generation;
    pc.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        _showRemote(event.streams.first);
        return;
      }
      unawaited(_showTrack(event.track));
    };
    pc.onAddStream = _showRemote;
    pc.onIceCandidate = (candidate) {
      _sendCandidate(candidate, generation);
    };
    final local = _local;
    if (local != null && local.getTracks().isNotEmpty) {
      for (final track in local.getTracks()) {
        await pc.addTrack(track, local);
      }
    } else if (host) {
      await pc.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
      );
      await pc.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeVideo,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
      );
    }
    _pc = pc;
    return pc;
  }

  Future<void> _showTrack(MediaStreamTrack track) async {
    try {
      final stream = await createLocalMediaStream('remote');
      await stream.addTrack(track);
      _showRemote(stream);
    } catch (_) {}
  }

  void _sendCandidate(RTCIceCandidate candidate, int generation) {
    final value = candidate.candidate;
    if (value == null || value.isEmpty || _closed) {
      return;
    }
    _postCandidate(
      value: value,
      generation: generation,
      sdpMid: candidate.sdpMid ?? '',
      sdpMLineIndex: candidate.sdpMLineIndex ?? 0,
    );
    final loopback = loopbackCandidate(value);
    if (loopback != null) {
      _postCandidate(
        value: loopback,
        generation: generation,
        sdpMid: candidate.sdpMid ?? '',
        sdpMLineIndex: candidate.sdpMLineIndex ?? 0,
      );
    }
  }

  void _postCandidate({
    required String value,
    required int generation,
    required String sdpMid,
    required int sdpMLineIndex,
  }) {
    unawaited(
      api
          .sendSignal(
            appointmentId,
            kind: 'candidate',
            generation: generation,
            candidate: value,
            sdpMid: sdpMid,
            sdpMLineIndex: sdpMLineIndex,
          )
          .then((_) {}, onError: (Object _) {}),
    );
  }

  void _showRemote(MediaStream stream) {
    if (_closed || !renderersReady) {
      return;
    }
    remoteRenderer.srcObject = stream;
    if (!remoteVisible) {
      remoteVisible = true;
      notifyListeners();
    }
  }

  void _collect(MeetingSignal signal) {
    if (signal.candidates.length < _seen) {
      _seen = 0;
    }
    for (var i = _seen; i < signal.candidates.length; i++) {
      final item = signal.candidates[i];
      if (item.role != (host ? 'doctor' : 'patient')) {
        _pending.add(item);
      }
    }
    _seen = signal.candidates.length;
    unawaited(_flush());
  }

  Future<void> _flush() async {
    final pc = _pc;
    if (pc == null || _pending.isEmpty) {
      return;
    }
    final remote = await pc.getRemoteDescription();
    if (remote == null) {
      return;
    }
    final queued = List<MeetingCandidate>.from(_pending);
    _pending.clear();
    for (final item in queued) {
      try {
        await pc.addCandidate(
          RTCIceCandidate(
            item.candidate,
            item.sdpMid.isEmpty ? null : item.sdpMid,
            item.sdpMLineIndex,
          ),
        );
      } catch (_) {
        // A repeated note from the server can be ignored.
      }
    }
  }

  Future<void> _closePeer() async {
    final pc = _pc;
    _pc = null;
    if (pc == null) {
      return;
    }
    try {
      await pc.close();
      await pc.dispose();
    } catch (_) {}
  }
}
