enum DocumentType {
  pdf,
  image,
  other;

  static DocumentType fromExtension(String extension) {
    final ext = extension.toLowerCase().replaceAll('.', '').trim();
    switch (ext) {
      case 'pdf':
        return DocumentType.pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'webp':
        return DocumentType.image;
      default:
        return DocumentType.other;
    }
  }

  String get displayName {
    switch (this) {
      case DocumentType.pdf:
        return 'PDF';
      case DocumentType.image:
        return 'Image';
      case DocumentType.other:
        return 'Document';
    }
  }
}

/// Domain model representing a managed document in Klyriva.
class DocumentModel {
  final String id;
  final String displayName;
  final String localPath;
  final String extension;
  final DocumentType type;
  final int byteSize;
  final DateTime importedAt;
  final DateTime lastOpenedAt;
  final String? sha256Checksum;
  final Map<String, dynamic> metadata;

  const DocumentModel({
    required this.id,
    required this.displayName,
    required this.localPath,
    required this.extension,
    required this.type,
    required this.byteSize,
    required this.importedAt,
    required this.lastOpenedAt,
    this.sha256Checksum,
    this.metadata = const {},
  });

  /// Formatted file size string (e.g. 1.0 MB, 345 KB).
  String get formattedSize {
    if (byteSize <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    double size = byteSize.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(i > 0 && size < 10 ? 1 : 0)} ${suffixes[i]}';
  }

  /// Formatted import or modified date for UI presentation.
  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(lastOpenedAt);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        if (diff.inMinutes <= 1) return 'Just now';
        return '${diff.inMinutes}m ago';
      }
      return '${diff.inHours}h ago';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${lastOpenedAt.day}/${lastOpenedAt.month}/${lastOpenedAt.year}';
    }
  }

  DocumentModel copyWith({
    String? id,
    String? displayName,
    String? localPath,
    String? extension,
    DocumentType? type,
    int? byteSize,
    DateTime? importedAt,
    DateTime? lastOpenedAt,
    String? sha256Checksum,
    Map<String, dynamic>? metadata,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      localPath: localPath ?? this.localPath,
      extension: extension ?? this.extension,
      type: type ?? this.type,
      byteSize: byteSize ?? this.byteSize,
      importedAt: importedAt ?? this.importedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      sha256Checksum: sha256Checksum ?? this.sha256Checksum,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'localPath': localPath,
      'extension': extension,
      'type': type.name,
      'byteSize': byteSize,
      'importedAt': importedAt.toIso8601String(),
      'lastOpenedAt': lastOpenedAt.toIso8601String(),
      'sha256Checksum': sha256Checksum,
      'metadata': metadata,
    };
  }

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    final ext = (json['extension'] as String?) ?? '';
    final typeName = json['type'] as String?;
    final type = typeName != null
        ? DocumentType.values.firstWhere(
            (e) => e.name == typeName,
            orElse: () => DocumentType.fromExtension(ext),
          )
        : DocumentType.fromExtension(ext);

    return DocumentModel(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      localPath: json['localPath'] as String,
      extension: ext,
      type: type,
      byteSize: (json['byteSize'] as num?)?.toInt() ?? 0,
      importedAt: DateTime.tryParse(json['importedAt'] as String? ?? '') ?? DateTime.now(),
      lastOpenedAt: DateTime.tryParse(json['lastOpenedAt'] as String? ?? '') ?? DateTime.now(),
      sha256Checksum: json['sha256Checksum'] as String?,
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
    );
  }
}
