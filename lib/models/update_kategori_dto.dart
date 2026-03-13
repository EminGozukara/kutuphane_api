class UpdateKategoriDto {
  final String name;

  const UpdateKategoriDto({required this.name});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
    };
  }
}
