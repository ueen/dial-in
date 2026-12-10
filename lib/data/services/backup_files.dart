import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'backup_files.g.dart';

/// Where a backup file goes and comes from. A seam for tests.
abstract interface class BackupFiles {
  /// Hands [bytes] to the share sheet (or a download on the web).
  Future<void> save(String name, Uint8List bytes);

  /// A file the user picks; `null` when they cancel.
  Future<Uint8List?> pick();
}

class PluginBackupFiles implements BackupFiles {
  @override
  Future<void> save(String name, Uint8List bytes) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'application/json')],
        fileNameOverrides: [name],
      ),
    );
  }

  @override
  Future<Uint8List?> pick() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'JSON',
          extensions: ['json'],
          mimeTypes: ['application/json'],
          uniformTypeIdentifiers: ['public.json'],
        ),
      ],
    );
    return file?.readAsBytes();
  }
}

@Riverpod(keepAlive: true)
BackupFiles backupFiles(Ref ref) => PluginBackupFiles();
