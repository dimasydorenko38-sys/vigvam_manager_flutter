import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/dto/selectable_item_dto.dart';

class VigVamSearchableDropdown<T> extends StatefulWidget {
  final String placeholder;
  final Widget icon;
  final T? startValue;
  final List<SelectableGenericItem<T>> items;
  final ValueChanged<T?> onChanged;
  final double fontSize;
  final double openUpwardsThreshold;

  const VigVamSearchableDropdown({
    super.key,
    required this.placeholder,
    required this.icon,
    required this.startValue,
    required this.items,
    required this.onChanged,
    required this.fontSize,
    this.openUpwardsThreshold = 320.0,
  });

  @override
  State<VigVamSearchableDropdown<T>> createState() =>
      _VigVamSearchableDropdownState<T>();
}

class _VigVamSearchableDropdownState<T>
    extends State<VigVamSearchableDropdown<T>> {
  final Object _tapGroupId = Object();
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _overlayController = OverlayPortalController();
  final FocusNode _focusNode = FocusNode();
  late final TextEditingController _textController;

  late T? _currentValue;
  late List<SelectableGenericItem<T>> _allItems;
  SelectableGenericItem<T>? _selectedItem;
  List<SelectableGenericItem<T>> _filteredItems = [];
  bool _isProgrammaticTextUpdate = false;
  bool _isTypingMode = false;

  @override
  void initState() {
    super.initState();
    _currentValue = (widget.startValue == 0 || widget.startValue == '')
        ? null
        : widget.startValue;
    _updateItems();
    _textController = TextEditingController(text: _selectedItem?.title ?? '');
    _filteredItems = List<SelectableGenericItem<T>>.from(_allItems);

    _textController.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant VigVamSearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startValue != oldWidget.startValue ||
        widget.items != oldWidget.items) {
      _currentValue = (widget.startValue == 0 || widget.startValue == '')
          ? null
          : widget.startValue;
      _updateItems();
      _applyFilter();

      if (!_focusNode.hasFocus) {
        _setControllerText(_selectedItem?.title ?? '');
      }
    }
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _updateItems() {
    _allItems = List<SelectableGenericItem<T>>.from(widget.items);
    _allItems.add(SelectableGenericItem(id: null, title: "–"));

    try {
      _selectedItem = _allItems.firstWhere((item) => item.id == _currentValue);
    } catch (_) {
      _selectedItem = null;
    }
  }

  void _setControllerText(String text) {
    if (_textController.text == text) return;
    _isProgrammaticTextUpdate = true;
    _textController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _isProgrammaticTextUpdate = false;
  }

  void _applyFilter() {
    final query = _textController.text.trim().toLowerCase();
    if (!_isTypingMode ||
        query.isEmpty ||
        (_selectedItem != null &&
            _textController.text == _selectedItem!.title)) {
      _filteredItems = List<SelectableGenericItem<T>>.from(_allItems);
    } else {
      _filteredItems = _allItems
          .where((item) => item.title.toLowerCase().contains(query))
          .toList();
    }
  }

  void _onTextChanged() {
    if (_isProgrammaticTextUpdate || !_isTypingMode) return;
    setState(() {
      _applyFilter();
    });
    if (!_overlayController.isShowing) {
      _overlayController.show();
    }
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) {
      if (_isTypingMode) {
        setState(() {
          _isTypingMode = false;
          _filteredItems = List<SelectableGenericItem<T>>.from(_allItems);
        });
      }
      if (_overlayController.isShowing) {
        _overlayController.hide();
      }
      _setControllerText(_selectedItem?.title ?? '');
    }
  }

  void _openWithoutKeyboard() {
    setState(() {
      _isTypingMode = false;
      _filteredItems = List<SelectableGenericItem<T>>.from(_allItems);
    });
    if (_focusNode.hasFocus) {
      _focusNode.unfocus();
    }
    if (!_overlayController.isShowing) {
      _overlayController.show();
    }
  }

  void _openTypingMode() {
    setState(() {
      _isTypingMode = true;
      _filteredItems = List<SelectableGenericItem<T>>.from(_allItems);
    });
    if (_textController.text == (_selectedItem?.title ?? '')) {
      _setControllerText('');
    }
    if (!_overlayController.isShowing) {
      _overlayController.show();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();
      SystemChannels.textInput.invokeMethod('TextInput.show');
    });
  }

  void _handleFieldTap() {
    if (_isTypingMode) {
      if (!_overlayController.isShowing) {
        setState(() {
          _applyFilter();
        });
        _overlayController.show();
      }
      return;
    }

    if (_overlayController.isShowing) {
      _closeDropdown(restoreText: true);
    } else {
      _openWithoutKeyboard();
    }
  }

  void _toggleDropdownByArrow() {
    if (_overlayController.isShowing) {
      _closeDropdown(restoreText: true);
    } else {
      _openWithoutKeyboard();
    }
  }

  void _closeDropdown({bool restoreText = true}) {
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
    if (_focusNode.hasFocus) {
      _focusNode.unfocus();
    }
    if (_isTypingMode) {
      setState(() {
        _isTypingMode = false;
        _filteredItems = List<SelectableGenericItem<T>>.from(_allItems);
      });
    } else {
      _filteredItems = List<SelectableGenericItem<T>>.from(_allItems);
    }
    if (restoreText) {
      _setControllerText(_selectedItem?.title ?? '');
    }
  }

  void _handleSelect(SelectableGenericItem<T> selection) {
    setState(() {
      _currentValue = selection.id;
      _selectedItem = selection;
      _isTypingMode = false;
      _filteredItems = List<SelectableGenericItem<T>>.from(_allItems);
    });
    _setControllerText(selection.title);
    _closeDropdown(restoreText: false);
    widget.onChanged(selection.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _overlayController,
        overlayChildBuilder: (BuildContext overlayContext) {
          const double preferredMaxHeight = 250.0;
          const double gap = 4.0;

          final mediaQuery = MediaQuery.of(overlayContext);
          final bottomSafe = mediaQuery.size.height -
              mediaQuery.viewInsets.bottom -
              mediaQuery.padding.bottom -
              8.0;
          final topSafe = mediaQuery.padding.top + 8.0;

          double spaceBelow = 300.0;
          double spaceAbove = 300.0;
          double popupWidth = mediaQuery.size.width - 60.0;

          final renderBox = context.findRenderObject() as RenderBox?;
          if (renderBox != null && renderBox.attached && renderBox.hasSize) {
            final offset = renderBox.localToGlobal(Offset.zero);
            popupWidth = renderBox.size.width;
            spaceBelow = bottomSafe - (offset.dy + renderBox.size.height);
            spaceAbove = offset.dy - topSafe;
          }

          final openUpwards = spaceBelow <= widget.openUpwardsThreshold;
          final availableHeight = openUpwards ? spaceAbove : spaceBelow;
          final maxPopupHeight =
          (availableHeight - gap).clamp(70.0, preferredMaxHeight);

          return CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            targetAnchor:
            openUpwards ? Alignment.topLeft : Alignment.bottomLeft,
            followerAnchor:
            openUpwards ? Alignment.bottomLeft : Alignment.topLeft,
            offset: Offset(0, openUpwards ? -gap : gap),
            child: Align(
              alignment:
              openUpwards ? Alignment.bottomLeft : Alignment.topLeft,
              child: TapRegion(
                groupId: _tapGroupId,
                child: Material(
                  elevation: 8,
                  borderRadius: VigVamConstants.myBorderRadius,
                  color: theme.colorScheme.surface,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: popupWidth,
                      maxHeight: maxPopupHeight,
                    ),
                    child: _filteredItems.isEmpty
                        ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Нічого не знайдено',
                        style: TextStyle(fontSize: widget.fontSize),
                      ),
                    )
                        : ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      reverse: openUpwards,
                      itemCount: _filteredItems.length,
                      itemBuilder: (BuildContext itemContext, int index) {
                        final item = _filteredItems[index];
                        return InkWell(
                          onTap: () => _handleSelect(item),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                if (item.color != null) ...[
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: item.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  child: Text(
                                    item.title,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                    style: TextStyle(
                                      fontSize: widget.fontSize,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        child: TapRegion(
          groupId: _tapGroupId,
          onTapOutside: (_) => _closeDropdown(restoreText: true),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _handleFieldTap,
            onLongPress: _openTypingMode,
            child: IgnorePointer(
              ignoring: !_isTypingMode,
              child: TextFormField(
                controller: _textController,
                focusNode: _focusNode,
                readOnly: !_isTypingMode,
                showCursor: _isTypingMode,
                enableInteractiveSelection: _isTypingMode,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontSize: widget.fontSize),
                decoration: VigVamInputField.getVigVamInputDecoration(
                  context: context,
                  labelText: widget.placeholder,
                  prefixIcon: widget.icon,
                ).copyWith(
                  prefixIconConstraints:
                  const BoxConstraints(minWidth: 32, minHeight: 32),
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  suffixIcon: IgnorePointer(
                    ignoring: false,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_drop_down_circle_outlined),
                      onPressed: _toggleDropdownByArrow,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
// import 'package:vigvam_manager/configurations/constants.dart';
// import 'package:vigvam_manager/dto/selectable_item_dto.dart';
//
// class VigVamSearchableDropdown<T> extends StatefulWidget {
//   final String placeholder;
//   final Widget icon;
//   final T? startValue;
//   final List<SelectableGenericItem<T>> items;
//   final ValueChanged<T?> onChanged;
//   final double fontSize;
//
//   const VigVamSearchableDropdown({super.key,
//     required this.placeholder,
//     required this.icon,
//     required this.startValue,
//     required this.items,
//     required this.onChanged,
//     required this.fontSize,
//   });
//
//   @override
//   State<VigVamSearchableDropdown<T>> createState() => _VigVamSearchableDropdownState<T>();
// }
//
// class _VigVamSearchableDropdownState<T> extends State<VigVamSearchableDropdown<T>> {
//   late T? _currentValue;
//   late List<SelectableGenericItem<T>> _allItems;
//   SelectableGenericItem<T>? _selectedItem;
//
//   @override
//   void initState() {
//     super.initState();
//     _currentValue = (widget.startValue == 0 || widget.startValue == '') ? null : widget.startValue;
//     _updateItems();
//   }
//
//   @override
//   void didUpdateWidget(covariant VigVamSearchableDropdown<T> oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.startValue != oldWidget.startValue || widget.items != oldWidget.items) {
//       _currentValue = (widget.startValue == 0 || widget.startValue == '') ? null : widget.startValue;
//       _updateItems();
//     }
//   }
//
//   void _updateItems() {
//     _allItems = List<SelectableGenericItem<T>>.from(widget.items);
//     _allItems.add(SelectableGenericItem(id: null, title: "–"));
//
//     try {
//       _selectedItem = _allItems.firstWhere((item) => item.id == _currentValue);
//     } catch (_) {
//       _selectedItem = null;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Autocomplete<SelectableGenericItem<T>>(
//       initialValue: TextEditingValue(text: _selectedItem?.title ?? ''),
//       displayStringForOption: (SelectableGenericItem<T> option) => option.title,
//
//       optionsBuilder: (TextEditingValue textEditingValue) {
//         if (textEditingValue.text.isEmpty ||
//             (_selectedItem != null && textEditingValue.text == _selectedItem!.title)) {
//           return _allItems;
//         }
//         return _allItems.where((item) {
//           return item.title.toLowerCase().contains(textEditingValue.text.toLowerCase());
//         });
//       },
//
//       onSelected: (SelectableGenericItem<T> selection) {
//         setState(() {
//           _currentValue = selection.id;
//           _selectedItem = selection;
//         });
//         widget.onChanged(selection.id);
//       },
//
//       fieldViewBuilder: (
//           BuildContext context,
//           TextEditingController textEditingController,
//           FocusNode focusNode,
//           VoidCallback onFieldSubmitted,
//           ) {
//         if (_selectedItem != null && textEditingController.text != _selectedItem!.title && !focusNode.hasFocus) {
//           textEditingController.text = _selectedItem!.title;
//         }
//
//         // 👈 Використовуємо звичайний TextFormField з налаштуванням onTapOutside без скидання тексту
//         return TextFormField(
//           controller: textEditingController,
//           focusNode: focusNode,
//           style: theme.textTheme.bodyMedium?.copyWith(fontSize: widget.fontSize),
//           onTapOutside: (event) {
//             // При втраті фокусу просто знімаємо фокус, залишаючи актуальний текст
//             focusNode.unfocus();
//             if (_selectedItem != null) {
//               textEditingController.text = _selectedItem!.title;
//             } else {
//               textEditingController.clear();
//             }
//           },
//           decoration: VigVamInputField.getVigVamInputDecoration(
//             context: context,
//             labelText: widget.placeholder,
//             prefixIcon: widget.icon,
//           ).copyWith(
//             prefixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
//             suffixIcon: IconButton(
//               icon: const Icon(Icons.arrow_drop_down_circle_outlined),
//               onPressed: () {
//                 if (focusNode.hasFocus) {
//                   focusNode.unfocus();
//                 } else {
//                   focusNode.requestFocus();
//                   if (textEditingController.text == _selectedItem?.title) {
//                     textEditingController.clear();
//                   }
//                 }
//               },
//             ),
//           ),
//           onFieldSubmitted: (String value) {
//             onFieldSubmitted();
//           },
//         );
//       },
//
//       optionsViewBuilder: (
//           BuildContext context,
//           AutocompleteOnSelected<SelectableGenericItem<T>> onSelected,
//           Iterable<SelectableGenericItem<T>> options,
//           ) {
//         return Align(
//           alignment: Alignment.topLeft,
//           child: Material(
//             elevation: 8,
//             borderRadius: VigVamConstants.myBorderRadius,
//             color: theme.colorScheme.surface,
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxHeight: 250),
//               child: ListView.builder(
//                 padding: EdgeInsets.zero,
//                 shrinkWrap: true,
//                 itemCount: options.length,
//                 itemBuilder: (BuildContext context, int index) {
//                   final SelectableGenericItem<T> item = options.elementAt(index);
//                   return InkWell(
//                     onTap: () {
//                       onSelected(item); // Тепер клік по елементу спрацює ідеально
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                       child: Row(
//                         children: [
//                           if (item.color != null) ...[
//                             Container(
//                               width: 12,
//                               height: 12,
//                               decoration: BoxDecoration(color: item.color, shape: BoxShape.circle),
//                             ),
//                             const SizedBox(width: 10),
//                           ],
//                           Expanded(
//                             child: Text(
//                               item.title,
//                               overflow: TextOverflow.ellipsis,
//                               maxLines: 2,
//                               style: TextStyle(fontSize: widget.fontSize),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }