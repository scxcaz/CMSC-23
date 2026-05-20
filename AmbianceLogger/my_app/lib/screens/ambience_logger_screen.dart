import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/ambience_log.dart';
import '../providers/ambience_logger_provider.dart';

class AmbienceLoggerScreen extends StatefulWidget {
  const AmbienceLoggerScreen({super.key});

  @override
  State<AmbienceLoggerScreen> createState() => _AmbienceLoggerScreenState();
}

class _AmbienceLoggerScreenState extends State<AmbienceLoggerScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();

  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<void>? _playerCompleteSubscription;

  String _permissionMessage = 'checking permissions...';
  Position? _currentPosition;

  double _currentMotionIntensity = 0;
  double _motionIntensitySum = 0;
  int _motionIntensityCount = 0;

  @override
  void initState() {
    super.initState();

    // asks for the required permissions when the app starts
    _requestPermissions();

    // starts listening to motion sensor updates
    _startMotionUpdates();

    // clears the playing state when the audio finishes
    _listenToPlayerCompletion();
  }

  Future<void> _requestPermissions() async {
    // checks if the app can access the microphone
    final hasMicrophonePermission = await _recorder.hasPermission();

    // checks if the app can access the device location
    final hasLocationPermission = await _requestLocationPermission();

    if (!mounted) return;

    setState(() {
      if (hasMicrophonePermission && hasLocationPermission) {
        _permissionMessage = 'permissions granted';
      } else if (!hasMicrophonePermission && !hasLocationPermission) {
        _permissionMessage = 'microphone and location permissions are needed';
      } else if (!hasMicrophonePermission) {
        _permissionMessage = 'microphone permission is needed';
      } else {
        _permissionMessage =
            'location permission or location services are needed';
      }
    });

    if (hasLocationPermission) {
      _startLocationUpdates();
    }
  }

  Future<bool> _requestLocationPermission() async {
    // checks the current location permission status
    LocationPermission permission = await Geolocator.checkPermission();

    // requests location permission if it has not been granted yet
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    // prevents the app from continuing if permission is permanently denied
    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    final hasPermission =
        permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;

    if (!hasPermission) {
      return false;
    }

    // checks if location services are enabled after permission is handled
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    return serviceEnabled;
  }

  void _startLocationUpdates() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 1,
    );

    // prevents duplicate location listeners from being created
    _positionSubscription?.cancel();

    // listens to location changes while the app is running
    _positionSubscription =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) {
            if (!mounted) return;

            setState(() {
              _currentPosition = position;
            });
          },
        );
  }

  void _startMotionUpdates() {
    // prevents duplicate accelerometer listeners from being created
    _accelerometerSubscription?.cancel();

    // listens to accelerometer changes every 250 ms
    _accelerometerSubscription =
        accelerometerEventStream(
          samplingPeriod: const Duration(milliseconds: 250),
        ).listen((AccelerometerEvent event) {
          final motionIntensity = sqrt(
            pow(event.x, 2) + pow(event.y, 2) + pow(event.z, 2),
          );

          if (!mounted) return;

          final loggerProvider = context.read<AmbienceLoggerProvider>();

          if (loggerProvider.isRecording) {
            _motionIntensitySum += motionIntensity;
            _motionIntensityCount++;
          }

          setState(() {
            _currentMotionIntensity = motionIntensity;
          });
        });
  }

  void _listenToPlayerCompletion() {
    // listens for when the current audio file finishes playing
    _playerCompleteSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (!mounted) return;

      context.read<AmbienceLoggerProvider>().setPlayingState(isPlaying: false);
    });
  }

  Future<void> _toggleRecording() async {
    final loggerProvider = context.read<AmbienceLoggerProvider>();

    if (loggerProvider.isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    final loggerProvider = context.read<AmbienceLoggerProvider>();

    if (loggerProvider.isPlaying) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('stop playback before recording a new log'),
        ),
      );

      return;
    }

    // checks microphone permission again before recording
    final hasPermission = await _recorder.hasPermission();

    if (!hasPermission) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('microphone permission is needed to start recording'),
        ),
      );

      return;
    }

    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'ambience_log_$timestamp.m4a';
    final filePath = '${directory.path}/$fileName';

    // resets the motion values for this recording session
    _motionIntensitySum = 0;
    _motionIntensityCount = 0;

    // starts saving audio into the app documents directory
    await _recorder.start(const RecordConfig(), path: filePath);

    loggerProvider.setRecordingState(true);
  }

  Future<void> _stopRecording() async {
    final loggerProvider = context.read<AmbienceLoggerProvider>();

    // stops the recorder and returns the saved file path
    final filePath = await _recorder.stop();

    loggerProvider.setRecordingState(false);

    if (filePath == null) {
      return;
    }

    final averageMotionIntensity = _motionIntensityCount == 0
        ? 0.0
        : _motionIntensitySum / _motionIntensityCount;

    final fileName = filePath.split('/').last;
    final now = DateTime.now();

    final log = AmbienceLog(
      id: now.microsecondsSinceEpoch.toString(),
      fileName: fileName,
      filePath: filePath,
      latitude: _currentPosition?.latitude,
      longitude: _currentPosition?.longitude,
      averageMotionIntensity: averageMotionIntensity,
      recordedAt: now,
    );

    // saves the finished recording in the provider
    loggerProvider.addLog(log);
  }

  Future<void> _togglePlayback(AmbienceLog log) async {
    final loggerProvider = context.read<AmbienceLoggerProvider>();

    if (loggerProvider.isRecording) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('stop recording before playing a saved log'),
        ),
      );

      return;
    }

    final isThisLogPlaying =
        loggerProvider.isPlaying && loggerProvider.playingLogId == log.id;

    if (isThisLogPlaying) {
      await _stopPlayback();
    } else {
      await _playLog(log);
    }
  }

  Future<void> _playLog(AmbienceLog log) async {
    final loggerProvider = context.read<AmbienceLoggerProvider>();

    // stops any currently playing log before starting another one
    await _audioPlayer.stop();

    // plays the saved audio file from the app documents directory
    await _audioPlayer.play(DeviceFileSource(log.filePath));

    loggerProvider.setPlayingState(isPlaying: true, logId: log.id);
  }

  Future<void> _stopPlayback() async {
    final loggerProvider = context.read<AmbienceLoggerProvider>();

    // stops the current playback manually
    await _audioPlayer.stop();

    loggerProvider.setPlayingState(isPlaying: false);
  }

  @override
  void dispose() {
    // stops listening to location updates when the screen is removed
    _positionSubscription?.cancel();

    // stops listening to motion updates when the screen is removed
    _accelerometerSubscription?.cancel();

    // stops listening to audio completion events when the screen is removed
    _playerCompleteSubscription?.cancel();

    // releases the recorder when the screen is removed
    _recorder.dispose();

    // releases the audio player when the screen is removed
    _audioPlayer.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loggerProvider = context.watch<AmbienceLoggerProvider>();

    final latitude =
        _currentPosition?.latitude.toStringAsFixed(6) ?? 'waiting...';
    final longitude =
        _currentPosition?.longitude.toStringAsFixed(6) ?? 'waiting...';

    final motionStatus = _currentMotionIntensity >= 15
        ? 'high intensity'
        : 'normal intensity';

    final recordingStatus = loggerProvider.isRecording
        ? 'recording active'
        : 'ready to record';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ambience Logger',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.4),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatusCard(
                permissionMessage: _permissionMessage,
                recordingStatus: recordingStatus,
                isRecording: loggerProvider.isRecording,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _InfoCard(
                      icon: Icons.location_on_outlined,
                      title: 'Location',
                      value: latitude,
                      subtitle: longitude,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoCard(
                      icon: Icons.speed_outlined,
                      title: 'Motion',
                      value: _currentMotionIntensity.toStringAsFixed(2),
                      subtitle: motionStatus,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _toggleRecording,
                  icon: Icon(
                    loggerProvider.isRecording
                        ? Icons.stop_rounded
                        : Icons.mic_rounded,
                  ),
                  label: Text(
                    loggerProvider.isPlaying
                        ? 'Playback Active'
                        : loggerProvider.isRecording
                        ? 'Stop Recording'
                        : 'Start Recording',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Saved Recordings',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: loggerProvider.logs.isEmpty
                    ? const _EmptyRecordings()
                    : ListView.separated(
                        itemCount: loggerProvider.logs.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final log = loggerProvider.logs[index];

                          final logLatitude =
                              log.latitude?.toStringAsFixed(6) ?? 'unknown';
                          final logLongitude =
                              log.longitude?.toStringAsFixed(6) ?? 'unknown';

                          final recordedAt =
                              '${log.recordedAt.month}/${log.recordedAt.day}/${log.recordedAt.year} '
                              '${log.recordedAt.hour.toString().padLeft(2, '0')}:'
                              '${log.recordedAt.minute.toString().padLeft(2, '0')}';

                          final isThisLogPlaying =
                              loggerProvider.isPlaying &&
                              loggerProvider.playingLogId == log.id;

                          return _RecordingCard(
                            fileName: log.fileName,
                            recordedAt: recordedAt,
                            location: '$logLatitude, $logLongitude',
                            averageMotion: log.averageMotionIntensity
                                .toStringAsFixed(2),
                            motionStatus: log.hasHighMotionIntensity
                                ? 'high intensity'
                                : 'normal intensity',
                            isPlaying: isThisLogPlaying,
                            onPressed: () => _togglePlayback(log),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String permissionMessage;
  final String recordingStatus;
  final bool isRecording;

  const _StatusCard({
    required this.permissionMessage,
    required this.recordingStatus,
    required this.isRecording,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: isRecording
                    ? const Color(0xFFFF6B6B).withValues(alpha: 0.16)
                    : const Color(0xFF8B9DFF).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                isRecording ? Icons.fiber_manual_record : Icons.graphic_eq,
                color: isRecording
                    ? const Color(0xFFFF6B6B)
                    : const Color(0xFF8B9DFF),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recordingStatus,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    permissionMessage,
                    style: const TextStyle(color: Color(0xFF9CA3AF)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF8B9DFF)),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordingCard extends StatelessWidget {
  final String fileName;
  final String recordedAt;
  final String location;
  final String averageMotion;
  final String motionStatus;
  final bool isPlaying;
  final VoidCallback onPressed;

  const _RecordingCard({
    required this.fileName,
    required this.recordedAt,
    required this.location,
    required this.averageMotion,
    required this.motionStatus,
    required this.isPlaying,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            IconButton.filledTonal(
              onPressed: onPressed,
              icon: Icon(
                isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    recordedAt,
                    style: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'location: $location',
                    style: const TextStyle(
                      color: Color(0xFFD1D5DB),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'average motion: $averageMotion • $motionStatus',
                    style: const TextStyle(
                      color: Color(0xFFD1D5DB),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyRecordings extends StatelessWidget {
  const _EmptyRecordings();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.audio_file_outlined,
                size: 42,
                color: Color(0xFF8B9DFF),
              ),
              SizedBox(height: 12),
              Text(
                'No recordings yet',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 4),
              Text(
                'Start a log to capture audio, motion, and location.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9CA3AF)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
