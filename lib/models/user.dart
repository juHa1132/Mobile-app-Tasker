class User {
  final String id;
  final String email;
  final String name;
  final String? profileImageUrl;
  final List<String> connectedCalendarsIds;
  final DateTime? createdAt;
  final DateTime? lastActive;
  final bool isActive;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.profileImageUrl,
    required this.connectedCalendarsIds,
    this.createdAt,
    this.lastActive,
    this.isActive = true,
  });

  // Method fromJson
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      profileImageUrl: json['profileImageUrl'],
      connectedCalendarsIds: List<String>.from(json['connectedCalendarsIds'] ?? []),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      lastActive: json['lastActive'] != null
          ? DateTime.parse(json['lastActive'])
          : null,
      isActive: json['isActive'] ?? true,
    );
  }

  // Method toJson
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'profileImageUrl': profileImageUrl,
      'connectedCalendarsIds': connectedCalendarsIds,
      'createdAt': createdAt?.toIso8601String(),
      'lastActive': lastActive?.toIso8601String(),
      'isActive': isActive,
    };
  }

  // Method copyWith
  User copyWith({
    String? id,
    String? email,
    String? name,
    String? profileImageUrl,
    List<String>? connectedCalendarsIds,
    DateTime? createdAt,
    DateTime? lastActive,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      connectedCalendarsIds: connectedCalendarsIds ?? this.connectedCalendarsIds,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      isActive: isActive ?? this.isActive,
    );
  }
}
