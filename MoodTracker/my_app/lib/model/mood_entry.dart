class MoodEntry {
  String name; 
  String? nickname; 
  int age; 
  bool exercisedToday; 
  String emotion;
  double intensity; 
  String weather; 
  DateTime dateTime; 

  MoodEntry({
    required this.name,
    this.nickname,
    required this.age,
    required this.exercisedToday,
    required this.emotion,
    required this.intensity,
    required this.weather,
    required this.dateTime,
  });
}