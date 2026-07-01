class LessonType {
  String name;

  //<editor-fold desc="Data Methods">
  LessonType({
    required this.name,
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is LessonType &&
              runtimeType == other.runtimeType &&
              name == other.name
          );


  @override
  int get hashCode =>
      name.hashCode;


  @override
  String toString() {
    return 'LessonType{' +
        ' name: $name,' +
        '}';
  }


  LessonType copyWith({
    String? name,
  }) {
    return LessonType(
      name: name ?? this.name,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'name': this.name,
    };
  }

  factory LessonType.fromMap(Map<String, dynamic> map) {
    return LessonType(
      name: map['name'] as String,
    );
  }


//</editor-fold>
}