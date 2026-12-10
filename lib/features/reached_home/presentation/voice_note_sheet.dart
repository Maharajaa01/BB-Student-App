import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';

/// A recorded voice note on disk.
class VoiceNote {
  const VoiceNote(this.path, this.duration);

  final String path;
  final Duration duration;
}

/// Longest note; recording stops by itself here.
const voiceNoteMaxLength = Duration(seconds: 60);

/// Shorter than this is almost always an accidental tap.
const voiceNoteMinLength = Duration(seconds: 2);

/// The microphone, behind a seam so widget tests can fake it.
abstract class VoiceRecorder {
  Future<bool> hasPermission();
  Future<void> start(String path);

  /// Stops and returns the note (null if nothing was recorded).
  Future<VoiceNote?> stop();

  /// Input level in dBFS (about -60 silent .. 0 loud), for the meter.
  Stream<double> levels();
  Future<void> dispose();
}

class _DeviceRecorder implements VoiceRecorder {
  final _recorder = AudioRecorder();
  DateTime? _startedAt;

  @override
  Future<bool> hasPermission() => _recorder.hasPermission();

  // Speech only: mono AAC at 32 kbps is about 240 KB a minute.
  @override
  Future<void> start(String path) async {
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 32000, sampleRate: 22050, numChannels: 1),
      path: path,
    );
    _startedAt = DateTime.now();
  }

  @override
  Future<VoiceNote?> stop() async {
    final path = await _recorder.stop();
    final startedAt = _startedAt;
    if (path == null || startedAt == null) return null;
    return VoiceNote(path, DateTime.now().difference(startedAt));
  }

  @override
  Stream<double> levels() =>
      _recorder.onAmplitudeChanged(const Duration(milliseconds: 120)).map((a) => a.current);

  @override
  Future<void> dispose() => _recorder.dispose();
}

final voiceRecorderProvider = Provider.autoDispose<VoiceRecorder Function()>((ref) => _DeviceRecorder.new);

/// Opens the recorder. [onSend] uploads the note and throws on failure; the
/// sheet then shows the error and keeps the recording so the parent can
/// retry without recording again. Returns true once a note was sent.
Future<bool> showVoiceNoteSheet(
  BuildContext context, {
  required String childName,
  required Future<void> Function(VoiceNote note) onSend,
  VoidCallback? onOpenSettings,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    isDismissible: true,
    builder: (ctx) => VoiceNoteSheet(childName: childName, onSend: onSend, onOpenSettings: onOpenSettings),
  );
  return sent ?? false;
}

enum _Phase { idle, recording, recorded, sending }

class VoiceNoteSheet extends ConsumerStatefulWidget {
  const VoiceNoteSheet({super.key, required this.childName, required this.onSend, this.onOpenSettings});

  final String childName;
  final Future<void> Function(VoiceNote note) onSend;
  final VoidCallback? onOpenSettings;

  @override
  ConsumerState<VoiceNoteSheet> createState() => _VoiceNoteSheetState();
}

class _VoiceNoteSheetState extends ConsumerState<VoiceNoteSheet> {
  late final VoiceRecorder _recorder = ref.read(voiceRecorderProvider)();
  AudioPlayer? _player;

  _Phase _phase = _Phase.idle;
  String? _path;
  Duration _elapsed = Duration.zero;
  Duration _length = Duration.zero;
  Duration _playedTo = Duration.zero;
  bool _playing = false;
  double _level = 0; // 0..1
  String? _error;
  bool _permissionDenied = false;

  Timer? _ticker;
  StreamSubscription<double>? _levelSub;
  final List<StreamSubscription<Object?>> _playerSubs = [];
  DateTime? _startedAt;

  @override
  void dispose() {
    _ticker?.cancel();
    _levelSub?.cancel();
    for (final s in _playerSubs) {
      s.cancel();
    }
    _player?.dispose();
    _recorder.dispose();
    _deleteFile();
    super.dispose();
  }

  void _deleteFile() {
    final path = _path;
    if (path == null) return;
    File(path).delete().ignore();
  }

  Future<void> _start() async {
    setState(() {
      _error = null;
      _permissionDenied = false;
    });
    if (!await _recorder.hasPermission()) {
      if (mounted) setState(() => _permissionDenied = true);
      return;
    }
    await _stopPlayback();
    _deleteFile();
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/reached_home_${DateTime.now().millisecondsSinceEpoch}.m4a';
    try {
      await _recorder.start(path);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.voiceNoteRecordFailed);
      return;
    }
    if (!mounted) return;
    _path = path;
    _startedAt = DateTime.now();
    setState(() {
      _phase = _Phase.recording;
      _elapsed = Duration.zero;
      _level = 0;
    });
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final elapsed = DateTime.now().difference(_startedAt!);
      if (elapsed >= voiceNoteMaxLength) {
        _stop();
      } else {
        setState(() => _elapsed = elapsed);
      }
    });
    _levelSub = _recorder.levels().listen((db) {
      if (!mounted) return;
      setState(() => _level = ((db + 50) / 50).clamp(0.0, 1.0));
    });
  }

  Future<void> _stop() async {
    if (_phase != _Phase.recording) return;
    _ticker?.cancel();
    await _levelSub?.cancel();
    VoiceNote? note;
    try {
      note = await _recorder.stop();
    } catch (_) {
      note = null;
    }
    if (!mounted) return;
    if (note == null || note.duration < voiceNoteMinLength) {
      _deleteFile();
      _path = null;
      setState(() {
        _phase = _Phase.idle;
        _error = note == null ? context.l10n.voiceNoteRecordFailed : context.l10n.voiceNoteTooShort;
      });
      return;
    }
    _path = note.path;
    setState(() {
      _phase = _Phase.recorded;
      _length = note!.duration > voiceNoteMaxLength ? voiceNoteMaxLength : note.duration;
      _playedTo = Duration.zero;
    });
  }

  Future<void> _togglePlay() async {
    final path = _path;
    if (path == null) return;
    var player = _player;
    if (player == null) {
      player = _player = AudioPlayer();
      _playerSubs
        ..add(player.onPositionChanged.listen((p) => mounted ? setState(() => _playedTo = p) : null))
        ..add(
          player.onPlayerComplete.listen(
            (_) => mounted
                ? setState(() {
                    _playing = false;
                    _playedTo = Duration.zero;
                  })
                : null,
          ),
        );
    }
    if (_playing) {
      await player.pause();
      setState(() => _playing = false);
    } else {
      setState(() => _playing = true);
      try {
        await player.play(DeviceFileSource(path));
      } catch (_) {
        if (mounted) setState(() => _playing = false);
      }
    }
  }

  Future<void> _stopPlayback() async {
    if (_player == null) return;
    await _player!.stop();
    if (mounted) {
      setState(() {
        _playing = false;
        _playedTo = Duration.zero;
      });
    }
  }

  Future<void> _send() async {
    final path = _path;
    if (path == null) return;
    await _stopPlayback();
    setState(() {
      _phase = _Phase.sending;
      _error = null;
    });
    try {
      await widget.onSend(VoiceNote(path, _length));
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.recorded;
        _error = context.errorText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final recording = _phase == _Phase.recording;
    final hasNote = _phase == _Phase.recorded || _phase == _Phase.sending;
    final sending = _phase == _Phase.sending;

    return PopScope(
      canPop: !sending,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.voiceNoteTitle, style: context.text.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: Spacing.sm),
              Text(
                l.voiceNoteBody(widget.childName),
                style: context.text.bodyLarge?.copyWith(color: p.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Spacing.lg),
              if (!hasNote) ...[
                Center(
                  child: _MicButton(
                    key: const ValueKey('voice-mic'),
                    recording: recording,
                    level: _level,
                    onTap: recording ? _stop : _start,
                  ),
                ),
                const SizedBox(height: Spacing.md),
                Text(
                  recording
                      ? '${_clock(_elapsed)} / ${_clock(voiceNoteMaxLength)}'
                      : l.voiceNoteTapToRecord,
                  style: (recording ? context.text.titleMedium : context.text.bodyMedium)?.copyWith(
                    color: recording ? p.red : p.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  textAlign: TextAlign.center,
                ),
                if (recording) ...[
                  const SizedBox(height: Spacing.xs),
                  Text(
                    l.voiceNoteTapToStop,
                    style: context.text.bodySmall?.copyWith(color: p.textTertiary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ] else
                _Preview(
                  playing: _playing,
                  position: _playedTo,
                  length: _length,
                  onPlay: sending ? null : _togglePlay,
                ),
              if (_permissionDenied) ...[
                const SizedBox(height: Spacing.md),
                Text(
                  l.voiceNoteMicNeeded,
                  style: context.text.bodyMedium?.copyWith(color: context.colors.error),
                  textAlign: TextAlign.center,
                ),
                if (widget.onOpenSettings != null)
                  TextButton(onPressed: widget.onOpenSettings, child: Text(l.openSettings)),
              ],
              if (_error != null) ...[
                const SizedBox(height: Spacing.md),
                Text(
                  _error!,
                  key: const ValueKey('voice-error'),
                  style: context.text.bodyMedium?.copyWith(color: context.colors.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: Spacing.lg),
              if (hasNote) ...[
                FilledButton.icon(
                  key: const ValueKey('voice-send'),
                  onPressed: sending ? null : _send,
                  icon: sending
                      ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send_rounded),
                  label: Text(l.voiceNoteSend),
                ),
                const SizedBox(height: Spacing.sm),
                TextButton.icon(
                  onPressed: sending ? null : _start,
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(l.voiceNoteRecordAgain),
                ),
              ] else
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l.cancel),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String _clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// Round mic button; while recording it turns red and a halo follows the voice.
class _MicButton extends StatelessWidget {
  const _MicButton({super.key, required this.recording, required this.level, required this.onTap});

  final bool recording;
  final double level;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final colour = recording ? p.red : p.safety;
    const size = 84.0;
    return Semantics(
      button: true,
      label: recording ? l.voiceNoteTapToStop : l.voiceNoteTapToRecord,
      child: SizedBox.square(
        dimension: size + 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: Motion.fast,
              width: size + (recording ? 12 + 28 * level : 0),
              height: size + (recording ? 12 + 28 * level : 0),
              decoration: BoxDecoration(shape: BoxShape.circle, color: colour.withValues(alpha: 0.18)),
            ),
            Material(
              color: colour,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox.square(
                  dimension: size,
                  child: Icon(
                    recording ? Icons.stop_rounded : Icons.mic_rounded,
                    size: 40,
                    color: recording ? Colors.white : p.onSafety,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The recorded note: play/pause and how far along it is.
class _Preview extends StatelessWidget {
  const _Preview({required this.playing, required this.position, required this.length, required this.onPlay});

  final bool playing;
  final Duration position;
  final Duration length;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final progress = length.inMilliseconds == 0
        ? 0.0
        : (position.inMilliseconds / length.inMilliseconds).clamp(0.0, 1.0);
    return Container(
      key: const ValueKey('voice-preview'),
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: Spacing.sm),
      decoration: BoxDecoration(
        color: p.safety.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: p.safety.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          IconButton.filled(
            onPressed: onPlay,
            tooltip: playing ? l.voiceNotePause : l.voiceNotePlay,
            style: IconButton.styleFrom(backgroundColor: p.safety, foregroundColor: p.onSafety),
            icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
          ),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Radii.pill),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                color: p.safety,
                backgroundColor: p.safety.withValues(alpha: 0.18),
              ),
            ),
          ),
          const SizedBox(width: Spacing.md),
          Text(
            _clock(playing || position > Duration.zero ? position : length),
            style: context.text.titleSmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          const SizedBox(width: Spacing.sm),
        ],
      ),
    );
  }
}
