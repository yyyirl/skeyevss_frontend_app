import 'package:flutter/material.dart';
import 'package:flutter_fancy_tree_view2/flutter_fancy_tree_view2.dart';

import '../repositories/foundations/model/base_model.dart';
import '../repositories/foundations/model/tree_model.dart';

/// 树形选择器
class TreeSelectWidget<T extends XModel> extends StatefulWidget {
  final List<TreeNode<T>> options;
  final TreeNode<T>? defaultValue;
  final void Function(TreeNode<T>? item) setValue;
  final bool expansionState;

  const TreeSelectWidget({
    super.key,
    required this.options,
    required this.setValue,
    this.defaultValue,
    this.expansionState = false,
  });

  @override
  State<TreeSelectWidget<T>> createState() => _TreeSelectState<T>();
}

class _TreeSelectState<T extends XModel> extends State<TreeSelectWidget<T>> {
  late final treeController = TreeController<TreeNode<T>>(
    roots: widget.options,
    defaultExpansionState: widget.expansionState,
    childrenProvider: (TreeNode<T> node) => node.children ?? [],
  );

  late TreeNode<T>? value = widget.defaultValue;

  @override
  Widget build(BuildContext context) {
    return AnimatedTreeView<TreeNode<T>>(
      treeController: treeController,
      nodeBuilder: (BuildContext context, TreeEntry<TreeNode<T>> entry) {
        return InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () {
            value = entry.node.id != value?.id ? entry.node : null;
            if (mounted) setState(() {});

            widget.setValue(value);
            treeController.toggleExpansion(entry.node);
          },
          child: TreeIndentation(
            entry: entry,
            child: Padding(
              padding: const EdgeInsetsGeometry.symmetric(vertical: 10, horizontal: 12),
              child: Text(
                entry.node.name,
                style: value?.id == entry.node.id ? const TextStyle(color: Colors.blue) : null,
              ),
            ),
          ),
        );
      },
    );
  }
}
