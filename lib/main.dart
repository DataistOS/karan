// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/job_node.dart';
import 'widgets/job_tree_view.dart';

void main() {
  runApp(const KaranTruthApp());
}

class KaranTruthApp extends StatelessWidget {
  const KaranTruthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Karan — Job Truth Source',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const KaranExplorerPage(),
    );
  }
}

class KaranExplorerPage extends StatefulWidget {
  const KaranExplorerPage({super.key});

  @override
  State<KaranExplorerPage> createState() => _KaranExplorerPageState();
}

class _KaranExplorerPageState extends State<KaranExplorerPage> {
  List<JobNode> _treeNodes = [];
  JobNode? _selectedNode;
  String? _previewContent;
  String? _selectedFile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAllAssets();
  }

  Future<void> _loadAllAssets() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final allAssets = manifest.listAssets();

    final taxonomyAssets =
    allAssets.where((a) => a.startsWith('assets/taxonomies/')).toList();
    final regionAssets =
    allAssets.where((a) => a.startsWith('assets/regions/')).toList();
    final schemaAssets =
    allAssets.where((a) => a.startsWith('assets/schemas/')).toList();

    final taxonomyRoot = _buildSectionRoot(
      groupId: 'group_taxonomies',
      title: 'صنایع و مشاغل (Taxonomies)',
      baseDir: 'assets/taxonomies',
      assetPaths: taxonomyAssets,
      kind: NodeKind.taxonomy,
      collapseSubcategories: true,
    );

    final regionRoot = _buildSectionRoot(
      groupId: 'group_regions',
      title: 'مناطق (Regions)',
      baseDir: 'assets/regions',
      assetPaths: regionAssets,
      kind: NodeKind.region,
      collapseSubcategories: false,
    );

    final schemaRoot = _buildSectionRoot(
      groupId: 'group_schemas',
      title: 'اسکیماها (Schemas)',
      baseDir: 'assets/schemas',
      assetPaths: schemaAssets,
      kind: NodeKind.schema,
      collapseSubcategories: false,
    );

    final roots = [taxonomyRoot, regionRoot, schemaRoot];
    final firstSelectable = _findFirstSelectableNode(roots);

    setState(() {
      _treeNodes = roots;
      _selectedNode = firstSelectable;
      _loading = false;
    });

    if (firstSelectable != null) {
      await _selectNode(firstSelectable);
    }
  }

  JobNode? _findFirstSelectableNode(List<JobNode> nodes) {
    for (final node in nodes) {
      if (node.availableFiles.isNotEmpty) return node;
      final found = _findFirstSelectableNode(node.children);
      if (found != null) return found;
    }
    return nodes.isNotEmpty ? nodes.first : null;
  }

  JobNode _buildSectionRoot({
    required String groupId,
    required String title,
    required String baseDir,
    required List<String> assetPaths,
    required NodeKind kind,
    required bool collapseSubcategories,
  }) {
    final prefix = '$baseDir/';
    final Map<String, Set<String>> dirFiles = {};
    final Set<String> allDirs = {};
    final List<String> rootLevelFiles = [];

    for (final path in assetPaths) {
      if (!path.startsWith(prefix)) continue;
      final rel = path.substring(prefix.length);
      final parts = rel.split('/');

      if (parts.length == 1) {
        rootLevelFiles.add(parts.first);
        continue;
      }

      final fileName = parts.last;
      final dirPath = parts.sublist(0, parts.length - 1).join('/');
      dirFiles.putIfAbsent(dirPath, () => {}).add(fileName);

      for (int i = 1; i <= parts.length - 1; i++) {
        allDirs.add(parts.sublist(0, i).join('/'));
      }
    }

    JobNode buildBranch(String currentPath, int level) {
      final name = currentPath.split('/').last;
      final directChildDirs = allDirs.where((d) {
        if (!d.startsWith('$currentPath/')) return false;
        final rest = d.substring(currentPath.length + 1);
        if (rest.contains('/')) return false;
        if (collapseSubcategories && rest == 'subcategories') return false;
        return true;
      }).toList()
        ..sort();

      final subCatContainer = '$currentPath/subcategories';
      final actualChildren =
      (collapseSubcategories && allDirs.contains(subCatContainer))
          ? (allDirs.where((d) {
        if (!d.startsWith('$subCatContainer/')) return false;
        final rest = d.substring(subCatContainer.length + 1);
        return !rest.contains('/');
      }).toList()
        ..sort())
          : directChildDirs;

      return JobNode(
        id: '$baseDir/$currentPath',
        title: name,
        assetBaseDir: baseDir,
        relativePath: currentPath,
        kind: kind,
        isIndustry: kind == NodeKind.taxonomy && level == 0,
        availableFiles: (dirFiles[currentPath]?.toList() ?? [])..sort(),
        children: actualChildren
            .map((childPath) => buildBranch(childPath, level + 1))
            .toList(),
      );
    }

    final topDirs = allDirs.where((d) => !d.contains('/')).toList()..sort();

    return JobNode(
      id: groupId,
      title: title,
      assetBaseDir: baseDir,
      relativePath: '',
      kind: NodeKind.group,
      availableFiles: rootLevelFiles..sort(),
      children: topDirs.map((dir) => buildBranch(dir, 0)).toList(),
    );
  }

  Future<void> _selectNode(JobNode node) async {
    setState(() {
      _selectedNode = node;
      _selectedFile = null;
      _previewContent = null;
    });

    if (node.availableFiles.isNotEmpty) {
      await _openFile(node, node.availableFiles.first);
    }
  }

  Future<void> _openFile(JobNode node, String fileName) async {
    final fullAssetPath = '${node.fullAssetPath}/$fileName';
    try {
      final content = await rootBundle.loadString(fullAssetPath);
      setState(() {
        _selectedFile = fileName;
        _previewContent = content;
      });
    } catch (e) {
      setState(() {
        _selectedFile = fileName;
        _previewContent = 'خطا در خواندن فایل: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Karan — منبع حقیقت مشاغل، مناطق و اسکیما'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Row(
        children: [
          SizedBox(
            width: 360,
            child: JobTreeView(
              nodes: _treeNodes,
              selectedNode: _selectedNode,
              onSelect: _selectNode,
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _buildDetailsPane()),
        ],
      ),
    );
  }

  Widget _buildDetailsPane() {
    final node = _selectedNode;
    if (node == null) {
      return const Center(child: Text('یک آیتم را انتخاب کنید.'));
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            node.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'مسیر: ${node.fullAssetPath}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: node.availableFiles.map((file) {
              final active = file == _selectedFile;
              return ChoiceChip(
                label: Text(file),
                selected: active,
                onSelected: (_) => _openFile(node, file),
              );
            }).toList(),
          ),
          const Divider(height: 24),
          Expanded(
            child: _previewContent == null
                ? const Center(
              child: Text('این گره فایل مستقیمی ندارد.'),
            )
                : SingleChildScrollView(
              child: SelectableText(
                _previewContent!,
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}