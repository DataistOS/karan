// lib/models/job_node.dart
enum NodeKind {
  taxonomy,
  region,
  schema,
  group,
}

class JobNode {
  final String id;
  final String title;
  final String assetBaseDir; // مثلاً assets/karan/taxonomies یا assets/regions یا assets/schemas
  final String relativePath; // مسیر نسبی داخل assetBaseDir (برای ریشه گروه می‌تواند خالی باشد)
  final NodeKind kind;
  final bool isIndustry;
  final List<String> availableFiles;
  final List<JobNode> children;

  const JobNode({
    required this.id,
    required this.title,
    required this.assetBaseDir,
    this.relativePath = '',
    this.kind = NodeKind.taxonomy,
    this.isIndustry = false,
    this.availableFiles = const [],
    this.children = const [],
  });

  String get fullAssetPath =>
      relativePath.isEmpty ? assetBaseDir : '$assetBaseDir/$relativePath';

  bool get hasMetadata => availableFiles.contains('metadata.json');
  bool get hasServices => availableFiles.contains('base-services.yaml');
  bool get hasPackages => availableFiles.contains('base-packages.txt');
}