import 'package:application_base/presentation/view/sliver_aligned_rows.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

///
void main() {
  ///
  Finder item(int index) => find.byKey(ValueKey(index));

  testWidgets('scrolling builds new rows and keeps existing rows', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(650, 220);
    addTearDown(tester.view.reset);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final built = <int>[];
    int? tapped;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: CustomScrollView(
          controller: controller,
          slivers: [
            SliverCrossAxisGroup(
              slivers: [
                const SliverConstrainedCrossAxis(
                  maxExtent: 200,
                  sliver: SliverToBoxAdapter(child: SizedBox(height: 32)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  sliver: SliverAlignedRows(
                    itemCount: 25,
                    maxColumns: 3,
                    minColumnWidth: 140,
                    columnSpacing: 10,
                    rowSpacing: 20,
                    itemBuilder: (_, index) {
                      built.add(index);
                      return GestureDetector(
                        key: ValueKey(index),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => tapped = index,
                        child: SizedBox(height: index.isEven ? 180 : 160),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    expect(tester.getRect(item(0)), const Rect.fromLTWH(210, 0, 210, 180));
    expect(tester.getRect(item(1)), const Rect.fromLTWH(430, 0, 210, 160));
    expect(tester.getTopLeft(item(2)).dy, 200);
    final firstCard = tester.widget(item(0));
    built.clear();

    controller.jumpTo(150);
    await tester.pump();
    expect(tester.widget(item(0)), same(firstCard));
    expect(built, isNot(contains(0)));
    expect(built, contains(6));
    await tester.tapAt(const Offset(315, 15));
    expect(tapped, 0);

    controller.jumpTo(0);
    await tester.pump();
    tester.view.physicalSize = const Size(680, 220);
    await tester.pump();
    expect(tester.getTopLeft(item(2)).dy, 0);
    expect(tester.getTopLeft(item(3)).dy, 200);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('equalizes item height and reserves empty columns in RTL', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(500, 300);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: CustomScrollView(
          slivers: [
            SliverAlignedRows(
              itemCount: 3,
              maxColumns: 2,
              minColumnWidth: 180,
              columnSpacing: 20,
              rowSpacing: 10,
              equalizeItemHeights: true,
              itemBuilder: (_, index) =>
                  SizedBox(key: ValueKey(index), height: index == 1 ? 60 : 40),
            ),
          ],
        ),
      ),
    );

    expect(tester.getRect(item(0)), const Rect.fromLTWH(260, 0, 240, 60));
    expect(tester.getRect(item(1)), const Rect.fromLTWH(0, 0, 240, 60));
    expect(tester.getRect(item(2)), const Rect.fromLTWH(260, 70, 240, 40));
  });
}
