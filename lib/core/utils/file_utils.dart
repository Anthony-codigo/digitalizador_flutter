import 'dart:io';

class FileUtils {
  static Future<int> bytesOf(String path) async {
    final f = File(path);
    return f.length();
  }

  static int toKb(int bytes) => (bytes / 1024).round();
}
