import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

part 'src/aligned_grid_row.dart';

/// A lazy grid of equal-width columns in a vertical scroll view. Each row
/// takes the height of its tallest item. A partially filled row keeps the
/// same column widths as the full rows.
///
/// The column count depends on the width allocated to the sliver, including
/// when it sits beside another sliver. Scrolling does not rebuild the grid.
final class SliverAlignedRows extends AbstractLayoutBuilder<int> {
  ///
  const SliverAlignedRows({
    required this.itemCount,
    required this.itemBuilder,
    required this.maxColumns,
    required this.minColumnWidth,
    this.columnSpacing = 0,
    this.rowSpacing = 0,
    this.equalizeItemHeights = false,
    super.key,
  }) : assert(itemCount >= 0, 'itemCount must be non-negative'),
       assert(maxColumns > 0, 'maxColumns must be positive'),
       assert(
         minColumnWidth > 0 && minColumnWidth < double.infinity,
         'minColumnWidth must be positive and finite',
       ),
       assert(
         columnSpacing >= 0 && columnSpacing < double.infinity,
         'columnSpacing must be non-negative and finite',
       ),
       assert(
         rowSpacing >= 0 && rowSpacing < double.infinity,
         'rowSpacing must be non-negative and finite',
       );

  /// Number of items in the grid.
  final int itemCount;

  /// Builds an item by its index in the full grid, in row-major order.
  final IndexedWidgetBuilder itemBuilder;

  /// Maximum number of columns, even when more would fit.
  final int maxColumns;

  /// Preferred minimum width. The grid uses one column on narrower widths.
  final double minColumnWidth;

  /// Horizontal gap between columns.
  final double columnSpacing;

  /// Vertical gap between rows.
  final double rowSpacing;

  /// Gives each item the full height of its row after measuring the items.
  /// Items must be able to report their natural height with unbounded height.
  final bool equalizeItemHeights;

  ///
  @override
  Widget Function(BuildContext, int) get builder => _buildRows;

  ///
  Widget _buildRows(BuildContext context, int columns) {
    final TextDirection direction = Directionality.of(context);
    return SliverList.separated(
      itemCount: (itemCount + columns - 1) ~/ columns,
      itemBuilder: (context, row) {
        final int firstItem = row * columns;
        final int end = math.min(firstItem + columns, itemCount);
        return _AlignedGridRow(
          columns: columns,
          spacing: columnSpacing,
          direction: direction,
          equalizeItemHeights: equalizeItemHeights,
          children: [
            for (int index = firstItem; index < end; index++)
              itemBuilder(context, index),
          ],
        );
      },
      separatorBuilder: (_, _) => SizedBox(height: rowSpacing),
    );
  }

  ///
  @override
  RenderAbstractLayoutBuilderMixin<int, RenderSliver> createRenderObject(
    BuildContext context,
  ) => _RenderSliverAlignedRows(this);

  ///
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderSliverAlignedRows).configuration = this;
  }
}

/// Exposes the column count as the builder's only input from the sliver
/// constraints. Changes in scroll offset still reach the list's layout.
final class _RenderSliverAlignedRows extends RenderProxySliver
    with
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<int, RenderSliver> {
  ///
  _RenderSliverAlignedRows(this.configuration);

  /// Updated by the widget before the framework schedules its layout callback.
  SliverAlignedRows configuration;

  ///
  @override
  int get layoutInfo {
    final double width = constraints.crossAxisExtent;
    final double gap = configuration.columnSpacing;
    final int fitting = (width + gap) ~/ (configuration.minColumnWidth + gap);
    return fitting.clamp(1, configuration.maxColumns);
  }

  ///
  @override
  void performLayout() {
    assert(constraints.axis == Axis.vertical, 'SliverAlignedRows is vertical');
    runLayoutCallback();
    super.performLayout();
  }
}
