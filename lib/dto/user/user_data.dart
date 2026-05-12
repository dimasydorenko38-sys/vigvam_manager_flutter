
class UserData {
  final String login;
  final String name;
  final String lastName;

  //<editor-fold desc="Data Methods">
  const UserData({
    required this.login,
    required this.name,
    required this.lastName,
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is UserData &&
              runtimeType == other.runtimeType &&
              login == other.login &&
              name == other.name &&
              lastName == other.lastName
          );


  @override
  int get hashCode =>
      login.hashCode ^
      name.hashCode ^
      lastName.hashCode;


  @override
  String toString() {
    return 'UserData{' +
        ' login: $login,' +
        ' name: $name,' +
        ' lastName: $lastName,' +
        '}';
  }


  UserData copyWith({
    String? login,
    String? name,
    String? lastName,
  }) {
    return UserData(
      login: login ?? this.login,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'login': this.login,
      'name': this.name,
      'lastName': this.lastName,
    };
  }

  factory UserData.fromMap(Map<String, dynamic> map) {
    return UserData(
      login: map['login'] as String,
      name: map['name'] as String,
      lastName: map['lastName'] as String,
    );
  }


//</editor-fold>
}