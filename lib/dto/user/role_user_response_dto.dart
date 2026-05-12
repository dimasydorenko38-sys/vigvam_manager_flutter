class RoleUserResponseDto {
  final String apiName;
  final String displayName;
  final List<String> navItems;

  //<editor-fold desc="Data Methods">
  const RoleUserResponseDto({required this.apiName, required this.displayName, required this.navItems});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoleUserResponseDto &&
          runtimeType == other.runtimeType &&
          apiName == other.apiName &&
          displayName == other.displayName &&
          navItems == other.navItems);

  @override
  int get hashCode => apiName.hashCode ^ displayName.hashCode ^ navItems.hashCode;

  @override
  String toString() {
    return 'RoleUserResponseDto{' + ' apiName: $apiName,' + ' displayName: $displayName,' + ' navItems: $navItems,' + '}';
  }

  RoleUserResponseDto copyWith({String? apiName, String? displayName, List<String>? navItems}) {
    return RoleUserResponseDto(
      apiName: apiName ?? this.apiName,
      displayName: displayName ?? this.displayName,
      navItems: navItems ?? this.navItems,
    );
  }

  Map<String, dynamic> toMap() {
    return {'apiName': this.apiName, 'displayName': this.displayName, 'navItems': this.navItems};
  }

  factory RoleUserResponseDto.fromMap(Map<String, dynamic> map) {
    return RoleUserResponseDto(
      apiName: map['apiName'] as String,
      displayName: map['displayName'] as String,
      navItems: (map['navItems'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  //</editor-fold>
}
