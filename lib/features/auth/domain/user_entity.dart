class UserEntity {
  const UserEntity({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.jobTitle,
    this.characterConfig,
    this.spaceIds = const [],
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? jobTitle;
  final Map<String, dynamic>? characterConfig;
  final List<String> spaceIds;

  UserEntity copyWith({
    String? displayName,
    String? photoUrl,
    String? jobTitle,
    Map<String, dynamic>? characterConfig,
    List<String>? spaceIds,
  }) =>
      UserEntity(
        uid: uid,
        email: email,
        displayName: displayName ?? this.displayName,
        photoUrl: photoUrl ?? this.photoUrl,
        jobTitle: jobTitle ?? this.jobTitle,
        characterConfig: characterConfig ?? this.characterConfig,
        spaceIds: spaceIds ?? this.spaceIds,
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'jobTitle': jobTitle,
        'characterConfig': characterConfig,
        'spaceIds': spaceIds,
      };

  factory UserEntity.fromMap(Map<String, dynamic> map) => UserEntity(
        uid: map['uid'] as String,
        email: map['email'] as String,
        displayName: map['displayName'] as String,
        photoUrl: map['photoUrl'] as String?,
        jobTitle: map['jobTitle'] as String?,
        characterConfig:
            map['characterConfig'] as Map<String, dynamic>?,
        spaceIds: List<String>.from(map['spaceIds'] as List? ?? []),
      );
}
