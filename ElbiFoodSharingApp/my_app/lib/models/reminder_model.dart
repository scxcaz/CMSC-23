class PickupReminder {
  final String id;
  final String itemTitle;
  final DateTime pickupTime;
  bool isCompleted;

  PickupReminder({
    required this.id,
    required this.itemTitle,
    required this.pickupTime,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemTitle': itemTitle,
      'pickupTime': pickupTime.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory PickupReminder.fromMap(Map<String, dynamic> map) {
    return PickupReminder(
      id: map['id'] as String,
      itemTitle: map['itemTitle'] as String,
      pickupTime: DateTime.parse(map['pickupTime'] as String),
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }
}
