class Club {
  final String id;
  final String name;
  final String category;
  final String description;
  final String logo;
  final List<Map<String, String>> mainLeads;
  final List<Map<String, dynamic>> subClubs;
  final String contactEmail;
  final String instagramHandle;

  Club({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.logo,
    required this.mainLeads,
    required this.subClubs,
    required this.contactEmail,
    required this.instagramHandle,
  });
}
