import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../repositories/foundations/model/form_model.dart';
import '../../utils/extensions.dart';
import '../repositories/modules/theme/theme_provider.dart';

/// 下拉选择组件
class SelectWidget<T> extends StatefulWidget {
  /// 表单配置项
  final FormItem<T> config;

  /// 下拉框宽度
  final double? width;

  /// 下拉框高度
  final double? height;

  /// 是否显示边框
  final bool showBorder;

  /// 边框圆角
  final BorderRadiusGeometry? borderRadius;

  /// 下拉菜单的最大高度
  final double dropdownMaxHeight;

  /// 是否支持搜索
  final bool enableSearch;

  /// 搜索框提示文字
  final String? searchHintText;

  /// 自定义空状态Widget
  final Widget? emptyWidget;

  /// 自定义选项构建器
  final Widget Function(OptionItemModel<T> option)? itemBuilder;

  /// 自定义选中项显示构建器
  final Widget Function(OptionItemModel<T>? selectedOption)? selectedItemBuilder;

  const SelectWidget({
    super.key,
    required this.config,
    this.width,
    this.height = 42,
    this.showBorder = true,
    this.borderRadius,
    this.dropdownMaxHeight = 300,
    this.enableSearch = false,
    this.searchHintText,
    this.emptyWidget,
    this.itemBuilder,
    this.selectedItemBuilder,
  });

  @override
  State<SelectWidget<T>> createState() => _SelectWidgetState<T>();
}

class _SelectWidgetState<T> extends State<SelectWidget<T>> {
  T? _selectedValue;
  List<OptionItemModel<T>> _filteredOptions = [];
  late TextEditingController _searchController;
  late FocusNode _focusNode;
  late FocusNode _searchFocusNode;
  OverlayEntry? _dropdownOverlayEntry;
  final LayerLink _layerLink = LayerLink();
  bool _isDropdownOpen = false;
  final GlobalKey _containerKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.config.value ?? widget.config.defaultValue;
    _searchController = TextEditingController();
    _focusNode = FocusNode();
    _filteredOptions = _getItemOptions();
    _searchFocusNode = FocusNode();

    // 延迟添加监听器，确保initState完成后
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.addListener(_onFocusChanged);
      _searchController.addListener(_onSearchChanged);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 确保组件树已经完成
    if (_filteredOptions.isEmpty) {
      _filteredOptions = _getItemOptions();
    }
  }

  @override
  void didUpdateWidget(covariant SelectWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 只有当值确实改变时才更新
    if (oldWidget.config.value != widget.config.value) {
      _selectedValue = widget.config.value ?? widget.config.defaultValue;
      // 异步更新，避免在build过程中调用setState
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _filteredOptions = _getItemOptions();
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _closeDropdown();

    // 移除监听器
    _focusNode.removeListener(_onFocusChanged);
    _searchController.removeListener(_onSearchChanged);
    _searchFocusNode.dispose();

    // 延迟销毁，确保所有异步操作完成
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchController.dispose();
      _focusNode.dispose();
    });

    super.dispose();
  }

  /// 获取所有非分组的选项
  List<OptionItemModel<T>> _getItemOptions() {
    final params = widget.config.optionParams;
    if (params == null) return [];

    try {
      return params.options.where((option) => option.isItem && option.value != null).toList();
    } catch (e) {
      return [];
    }
  }

  /// 获取当前选中的选项
  OptionItemModel<T>? _getSelectedOption() {
    try {
      return _filteredOptions.firstWhereOrElse(
        (option) => option.value == _selectedValue,
        orElse: () => _filteredOptions.getOrNull(0),
      );
    } catch (e) {
      return null;
    }
  }

  /// 处理值变化
  void _handleValueChange(T? newValue) {
    if (newValue == null) return;
    if (widget.config.readonly ?? false) return;

    _selectedValue = newValue;

    // 触发回调
    widget.config.setValue?.call(newValue);

    // 延迟关闭下拉，避免立即触发重建
    Future.delayed(Duration.zero, () {
      if (mounted) {
        setState(() {});
        _closeDropdown();
      }
    });
  }

  /// 构建默认选项
  Widget _buildDefaultItem(OptionItemModel<T> option, bool isSelected) {
    final themeState = Provider.of<ThemeProvider>(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[50] : Colors.transparent,
          border: isSelected ? Border(left: BorderSide(color: Theme.of(context).primaryColor, width: 3)) : null,
        ),
        child: Row(
          children: [
            if (isSelected) ...[
              Icon(Icons.check, size: 14, color: Theme.of(context).primaryColor),
              SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                option.label,
                style: TextStyle(
                  fontSize: 14,
                  color: themeState.isDarkMode
                      ? (isSelected ? Colors.black.withValues(alpha: .8) : Colors.black.withValues(alpha: .4))
                      : (isSelected ? Theme.of(context).primaryColor : Colors.black87),
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建搜索框
  Widget? _buildSearchField() {
    if (!widget.enableSearch) return null;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        autofocus: true,
        decoration: InputDecoration(
          hintText: widget.searchHintText ?? '搜索...',
          prefixIcon: Icon(Icons.search, size: 20, color: Colors.blue[200]!),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: 14,
          ),
          border: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.blue[200]!),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.blue[400]!),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Colors.blue[400]!,
              width: 2.0,
            ),
          ),
          disabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
        ),
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  /// 构建下拉菜单内容
  Widget _buildDropdownContent() {
    if (_filteredOptions.isEmpty) {
      return widget.emptyWidget ?? _buildEmptyState();
    }

    final children = <Widget>[];
    // 搜索框
    final searchField = _buildSearchField();
    if (searchField != null) {
      children.add(searchField);
    }

    // 选项列表
    children.add(
      Expanded(
        child: ListView.builder(
          shrinkWrap: true,
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: _filteredOptions.length,
          itemBuilder: (context, index) {
            final option = _filteredOptions[index];
            final isSelected = _selectedValue == option.value;

            return InkWell(
              onTap: () => _handleValueChange(option.value),
              child: widget.itemBuilder != null ? widget.itemBuilder!(option) : _buildDefaultItem(option, isSelected),
            );
          },
        ),
      ),
    );

    return Container(
      constraints: BoxConstraints(maxHeight: widget.dropdownMaxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  /// 构建选中项显示
  Widget _buildSelectedDisplay() {
    final selectedOption = _getSelectedOption();
    final themeState = Provider.of<ThemeProvider>(context);

    if (widget.selectedItemBuilder != null && selectedOption != null) {
      return widget.selectedItemBuilder!(selectedOption);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            selectedOption?.label ?? widget.config.placeholder ?? '请选择',
            style: TextStyle(
              fontSize: 14,
              color: themeState.isDarkMode
                  ? (selectedOption != null ? Colors.white.withValues(alpha: .6) : Colors.white.withValues(alpha: .2))
                  : (selectedOption != null ? Colors.grey.shade700 : Colors.grey.shade500),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Icon(
          _isDropdownOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down,
          color: Colors.grey.shade600,
        ),
      ],
    );
  }

  /// 下拉菜单
  void _showDropdown() {
    if (_isDropdownOpen || (widget.config.readonly ?? false) || !mounted) {
      return;
    }

    try {
      final renderBox = _containerKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null) return;

      final size = renderBox.size;
      final offset = renderBox.localToGlobal(Offset.zero);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _isDropdownOpen) return;

        _dropdownOverlayEntry = OverlayEntry(
          builder: (context) => Positioned(
            left: offset.dx,
            top: offset.dy + size.height + 4,
            width: widget.width ?? size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 4),
              child: Container(
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Material(
                    child: _buildDropdownContent(),
                  ),
                ),
              ),
            ),
          ),
        );

        Overlay.of(context, rootOverlay: true).insert(_dropdownOverlayEntry!);
        if (mounted) {
          setState(() => _isDropdownOpen = true);
        }
      });
    } catch (e) {
      // 如果出错，重置状态
      _isDropdownOpen = false;
    }
  }

  /// 安全地关闭下拉菜单
  void _closeDropdown() {
    if (!_isDropdownOpen) return;

    try {
      _dropdownOverlayEntry?.remove();
      _dropdownOverlayEntry = null;

      if (mounted) {
        setState(() => _isDropdownOpen = false);
      }

      _searchController.clear();
      // 延迟重置过滤选项
      Future.delayed(Duration.zero, () {
        if (mounted) {
          _filteredOptions = _getItemOptions();
        }
      });
    } catch (e) {
      // 如果出错，确保状态被重置
      _isDropdownOpen = false;
    }
  }

  /// 切换下拉菜单
  void _toggleDropdown() {
    if (_isDropdownOpen) {
      _closeDropdown();
    } else {
      _showDropdown();
    }
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus && _isDropdownOpen) {
      _closeDropdown();
    }
  }

  void _onSearchChanged() {
    if (!mounted) return;

    final searchText = _searchController.text.toLowerCase();

    if (searchText.isEmpty) {
      setState(() => _filteredOptions = _getItemOptions());
      return;
    }

    final allOptions = _getItemOptions();
    setState(() {
      _filteredOptions = allOptions.where((option) {
        return option.label.toLowerCase().contains(searchText);
      }).toList();
    });
  }

  /// 默认空状态
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              '没有找到选项',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            if (widget.enableSearch)
              Text(
                '请尝试其他搜索词',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isReadonly = widget.config.readonly ?? false;
    final params = widget.config.optionParams;
    final themeState = Provider.of<ThemeProvider>(context);
    // 空状态处理
    if (params == null || params.options.isEmpty) {
      return widget.emptyWidget ?? _buildEmptyState();
    }

    final decoration = BoxDecoration(
      border: Border.all(
        color: _isDropdownOpen ? Colors.blue.shade300 : Colors.grey.shade300,
        width: 1,
      ),
      borderRadius: widget.borderRadius ?? BorderRadius.circular(4),
      color: isReadonly ? Colors.grey.shade100 : (themeState.isDarkMode ? Colors.white.withValues(alpha: .2) : Colors.white),
    );
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: isReadonly ? null : _toggleDropdown,
        child: Container(
          key: _containerKey,
          width: widget.width,
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: widget.showBorder ? decoration : null,
          child: _buildSelectedDisplay(),
        ),
      ),
    );
  }
}
