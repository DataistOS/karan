// lib/widgets/job_tree_view.dart
import 'package:flutter/material.dart';
import '../models/job_node.dart';

class JobTreeView extends StatelessWidget {
  final List<JobNode> nodes;
  final JobNode? selectedNode;
  final ValueChanged<JobNode> onSelect;

  const JobTreeView({
    super.key,
    required this.nodes,
    required this.selectedNode,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: nodes.length,
      itemBuilder: (context, index) => _buildTile(context, nodes[index], 0),
    );
  }

  IconData _iconForNode(JobNode node, bool hasChildren) {
    switch (node.kind) {
      case NodeKind.group:
        return Icons.folder_copy_outlined;
      case NodeKind.region:
        return hasChildren ? Icons.public : Icons.location_on_outlined;
      case NodeKind.schema:
        return Icons.schema_outlined;
      case NodeKind.taxonomy:
        if (node.isIndustry) return Icons.domain;
        return hasChildren ? Icons.folder_outlined : Icons.work_outline;
    }
  }

  Widget _buildTile(BuildContext context, JobNode node, int depth) {
    final isSelected = selectedNode?.id == node.id;
    final hasChildren = node.children.isNotEmpty;

    if (!hasChildren) {
      return ListTile(
        contentPadding: EdgeInsets.only(left: 16.0 + depth * 16.0, right: 12),
        selected: isSelected,
        leading: Icon(_iconForNode(node, false), size: 20),
        title: Text(node.title),
        subtitle: node.availableFiles.isEmpty
            ? null
            : Text(
          node.availableFiles.join(' • '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        onTap: () => onSelect(node),
      );
    }

    return ExpansionTile(
      key: PageStorageKey(node.id),
      tilePadding: EdgeInsets.only(left: 16.0 + depth * 12.0, right: 12),
      initiallyExpanded: depth == 0,
      leading: Icon(_iconForNode(node, true), size: 20),
      title: InkWell(
        onTap: () => onSelect(node),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            node.title,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
      children: node.children
          .map((child) => _buildTile(context, child, depth + 1))
          .toList(),
    );
  }
}