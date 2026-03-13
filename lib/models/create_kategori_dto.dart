class CreateKategoriDto {
  final String name;

  const CreateKategoriDto({required this.name});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
    };
  }
}
