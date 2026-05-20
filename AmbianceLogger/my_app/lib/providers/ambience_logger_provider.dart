import 'package:flutter/material.dart';

import '../models/ambience_log.dart';

class AmbienceLoggerProvider extends ChangeNotifier {
  final List<AmbienceLog> _logs = [];

  bool _isRecording = false;
  bool _isPlaying = false;
  String? _playingLogId;

  List<AmbienceLog> get logs => List.unmodifiable(_logs);

  bool get isRecording => _isRecording;
  bool get isPlaying => _isPlaying;
  String? get playingLogId => _playingLogId;

  void addLog(AmbienceLog log) {
    _logs.insert(0, log);
    notifyListeners();
  }

  void setRecordingState(bool value) {
    _isRecording = value;
    notifyListeners();
  }

  void setPlayingState({
    required bool isPlaying,
    String? logId,
  }) {
    _isPlaying = isPlaying;
    _playingLogId = logId;
    notifyListeners();
  }
}