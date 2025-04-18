class User {
  final String id;
  final String email;
  final String name;
  final String? profileImageUrl;
  final List<String> connectedCalendarsIds;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.profileImageUrl,
    required this.connectedCalendarsIds,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      profileImageUrl: json['profileImageUrl'],
      connectedCalendarsIds: List<String>.from(
        json['connectedCalendarsIds'] ?? [],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'profileImageUrl': profileImageUrl,
      'connectedCalendarsIds': connectedCalendarsIds,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? profileImageUrl,
    List<String>? connectedCalendarsIds,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      connectedCalendarsIds: connectedCalendarsIds ?? this.connectedCalendarsIds,
    );
  }
}
