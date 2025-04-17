class User{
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


}