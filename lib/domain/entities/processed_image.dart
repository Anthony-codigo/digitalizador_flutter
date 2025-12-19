class ProcessedImage {
  final String path;
  final int bytes;
  final int kb;
  final bool withinRange;

  const ProcessedImage({
    required this.path,
    required this.bytes,
    required this.kb,
    required this.withinRange,
  });
}
