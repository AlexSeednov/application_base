part of '../sliver_aligned_rows.dart';

/// A row reserves column space for missing cells and measures item heights
/// during layout. Only shorter items need a second layout when stretching.
final class _AlignedGridRow extends MultiChildRenderObjectWidget {
  ///
  const _AlignedGridRow({
    required this.columns,
    required this.spacing,
    required this.direction,
    required this.equalizeItemHeights,
    required super.children,
  });

  ///
  final int columns;

  ///
  final double spacing;

  ///
  final TextDirection direction;

  ///
  final bool equalizeItemHeights;

  ///
  @override
  _RenderAlignedGridRow createRenderObject(BuildContext context) =>
      _RenderAlignedGridRow(this);

  ///
  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderAlignedGridRow renderObject,
  ) {
    renderObject.updateConfiguration(this);
  }
}

///
final class _GridItemParentData extends ContainerBoxParentData<RenderBox> {}

///
final class _RenderAlignedGridRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GridItemParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GridItemParentData> {
  ///
  _RenderAlignedGridRow(this._configuration);

  ///
  _AlignedGridRow _configuration;

  ///
  void updateConfiguration(_AlignedGridRow configuration) {
    final previous = _configuration;
    _configuration = configuration;
    if (previous.columns != configuration.columns ||
        previous.spacing != configuration.spacing ||
        previous.direction != configuration.direction ||
        previous.equalizeItemHeights != configuration.equalizeItemHeights) {
      markNeedsLayout();
    }
  }

  ///
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GridItemParentData) {
      child.parentData = _GridItemParentData();
    }
  }

  ///
  @override
  void performLayout() {
    final double width = constraints.maxWidth;
    final int columns = _configuration.columns;
    final double gap = _configuration.spacing;
    final double columnWidth = (width - (columns - 1) * gap) / columns;
    final itemConstraints = BoxConstraints.tightFor(width: columnWidth);
    double height = 0;
    for (var item = firstChild; item != null; item = childAfter(item)) {
      item.layout(itemConstraints, parentUsesSize: true);
      height = math.max(height, item.size.height);
    }
    size = constraints.constrain(Size(width, height));

    final fullHeight = itemConstraints.tighten(height: height);
    int column = 0;
    for (var item = firstChild; item != null; item = childAfter(item)) {
      if (_configuration.equalizeItemHeights && item.size.height != height) {
        item.layout(fullHeight, parentUsesSize: true);
      }
      final int position = _configuration.direction == TextDirection.rtl
          ? columns - column - 1
          : column;
      (item.parentData! as _GridItemParentData).offset = Offset(
        position * (columnWidth + gap),
        0,
      );
      column++;
    }
  }

  ///
  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  ///
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
