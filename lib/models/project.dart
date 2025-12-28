import 'dart:convert';

class Project {
  final String id;
  final String name;
  final bool isDefault;

  Project({required this.id, required this.name, this.isDefault = false});

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        name: json['name'] as String,
        isDefault: json['isDefault'] == true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isDefault': isDefault,
      };

  @override
  String toString() => jsonEncode(toJson());
}
