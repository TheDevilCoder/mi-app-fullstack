class UserDiscovery {
  final int id;
  final String username;
  final int totalFigus;
  final int duplicates;
  final int albumCompletion;

  UserDiscovery({
    required this.id,
    required this.username,
    required this.totalFigus,
    required this.duplicates,
    required this.albumCompletion,
  });

  factory UserDiscovery.fromJson(Map<String, dynamic> json) {
    return UserDiscovery(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      totalFigus: json['total_figus'] ?? 0,
      duplicates: json['duplicates'] ?? 0,
      albumCompletion: json['album_completion'] ?? 0,
    );
  }
}
