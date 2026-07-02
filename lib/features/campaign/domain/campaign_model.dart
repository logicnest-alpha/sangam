class Campaign {
  final String title;
  final String location;
  final String description;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final List<String> tasks;
  final int volunteerCount;
  final bool isJoined;

  Campaign({
    required this.title,
    required this.location,
    required this.description,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.tasks,
    required this.volunteerCount,
    required this.isJoined,
  });
}
