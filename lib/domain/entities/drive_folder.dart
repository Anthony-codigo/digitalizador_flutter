class DriveFolder {
  final String id;
  final String name;

  const DriveFolder({
    required this.id,
    required this.name,
  });

  @override
  String toString() => 'DriveFolder(id: $id, name: $name)';
}
