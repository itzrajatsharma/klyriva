import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Service responsible for file copying, checksum verification,
/// collision-resistant disk storage, and deletion in app-managed storage.
class FileStorageService {
  static const String _documentsDirName = 'klyriva_documents';
  final Uuid _uuid = const Uuid();

  /// Gets or creates the app-managed documents directory inside ApplicationDocumentsDirectory.
  Future<Directory> getStorageDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final docsDir = Directory(p.join(appDir.path, _documentsDirName));
    if (!await docsDir.exists()) {
      await docsDir.create(recursive: true);
    }
    return docsDir;
  }

  /// Calculates sha256 checksum of a file efficiently via stream chunking.
  /// Does not load entire large files into memory.
  Future<String> calculateChecksum(File file) async {
    final stream = file.openRead();
    final digest = await sha256.bind(stream).first;
    return digest.toString();
  }

  /// Imports a file from an external path (e.g. Storage Access Framework or cache)
  /// into the app's persistent storage.
  ///
  /// Preserves collision-free filenames using UUID prefixes while retaining
  /// the sanitized original filename for filesystem readability.
  /// Uses streaming I/O for large file safety without memory exhaustion.
  Future<File> saveFileToAppStorage({
    required File sourceFile,
    required String originalFileName,
  }) async {
    final storageDir = await getStorageDirectory();

    // Sanitize original file name
    final cleanName = p.basename(originalFileName).replaceAll(RegExp(r'[^a-zA-Z0-9._\-]'), '_');
    final uniquePrefix = _uuid.v4();
    final targetFileName = '${uniquePrefix}_$cleanName';
    final targetPath = p.join(storageDir.path, targetFileName);
    final targetFile = File(targetPath);

    // Stream-based copy to protect against large memory consumption
    final readStream = sourceFile.openRead();
    final writeSink = targetFile.openWrite();
    await readStream.pipe(writeSink);

    return targetFile;
  }

  /// Checks if a file exists at the given path.
  Future<bool> fileExists(String path) async {
    final file = File(path);
    return file.exists();
  }

  /// Safely deletes a file from disk if it exists.
  Future<bool> deleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Returns the byte length of a file.
  Future<int> getFileSize(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }
}
