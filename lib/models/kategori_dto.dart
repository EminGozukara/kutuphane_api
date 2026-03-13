class KategoriDto {
  final int id;
  final String name;

  const KategoriDto({
    required this.id,
    required this.name,
  });

  factory KategoriDto.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'] ?? json['Id'];
    final dynamic rawName = json['name'] ?? json['Name'];

    final int id = rawId is int ? rawId : (rawId as num).toInt();
    final String name = rawName?.toString() ?? '';

    return KategoriDto(id: id, name: name);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
