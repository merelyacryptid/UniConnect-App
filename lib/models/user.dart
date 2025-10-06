class User {
  final String id;
  final String name;
  final String batch;
  final List<String> interests;
  final Map<String, String> timetable;
  final List<String> rsvpEvents; 
  final List<String> friends;     
  final String password;

  User({
    required this.id,
    required this.name,
    required this.batch,
    required this.interests,
    required this.timetable,
    required this.rsvpEvents,
    required this.friends,
    required this.password
  });
}