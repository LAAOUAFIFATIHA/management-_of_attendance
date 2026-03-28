import 'dart:convert';

class Module {
  final String idModule;
  final String nomModule;

  Module({
    required this.idModule,
    required this.nomModule,
  });

  Module copyWith({
    String? idModule,
    String? nomModule,
  }) {
    return Module(
      idModule: idModule ?? this.idModule,
      nomModule: nomModule ?? this.nomModule,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom_module': nomModule,
    };
  }

  factory Module.fromMap(Map<String, dynamic> map, String id) {
    return Module(
      idModule: id,
      nomModule: map['nom_module'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory Module.fromJson(String source, String id) =>
      Module.fromMap(json.decode(source), id);
}
