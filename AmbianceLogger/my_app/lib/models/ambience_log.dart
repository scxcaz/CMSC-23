class AmbienceLog {
  final String id;
  final String fileName;
  final String filePath;
  final double? latitude;
  final double? longitude;
  final double averageMotionIntensity;
  final DateTime recordedAt;

  const AmbienceLog({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.latitude,
    required this.longitude,
    required this.averageMotionIntensity,
    required this.recordedAt,
  });

  // helps check that motion intensity of at least 15 is considered high intensity
  bool get hasHighMotionIntensity => averageMotionIntensity >= 15;
}