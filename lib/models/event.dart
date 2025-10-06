class Event {
  final String id;
  final String title;
  final String clubName;
  final String? subClubName; 
  final Set<String> tags;
  final DateTime dateTime;
  final String place;
  final List<String> attendees; 
  final String description; 
  final String image;
  bool isRsvp;

  Event({
    required this.id,
    required this.title,
    required this.clubName,
    this.subClubName,
    required this.tags,
    required this.dateTime,
    required this.place,
    required this.attendees,
    required this.description,
 required this.image,
    this.isRsvp = false, 
  });
}
