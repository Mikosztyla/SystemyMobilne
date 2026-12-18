class ResidentException implements Exception {
  final String message;

  const ResidentException(this.message);

  @override
  String toString() => message;
}