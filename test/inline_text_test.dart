import 'package:application_base/presentation/view/inline_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

///
void main() {
  ///
  const style = TextStyle(fontSize: 10, color: Colors.black);

  ///
  const firstLabel = 'first document';

  ///
  const secondLabel = 'show help';

  ///
  const address = 'https://example.test/guide';

  ///
  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  testWidgets('Tab and Shift+Tab traverse whole controls and Enter opens one', (
    tester,
  ) async {
    final List<String> pressed = [];
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 110,
            child: InlineText(
              builder: (span) => Text.rich(span, style: style),
              parts: [
                const InlineTextPart.text('Read '),
                InlineTextPart.link(
                  firstLabel,
                  url: 'https://example.test/document',
                  style: style,
                  onClick: () => pressed.add(firstLabel),
                ),
                const InlineTextPart.text(' or '),
                InlineTextPart.action(
                  secondLabel,
                  style: style,
                  onClick: () => pressed.add(secondLabel),
                ),
                const InlineTextPart.text(' at '),
                InlineTextPart.address(
                  address,
                  url: address,
                  style: style,
                  onClick: () => pressed.add(address),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('document')).dy,
      greaterThan(tester.getTopLeft(find.text('first')).dy),
    );
    for (final label in [firstLabel, secondLabel, address]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    expect(find.bySemanticsLabel('document'), findsNothing);
    expect(find.bySemanticsLabel('help'), findsNothing);
    expect(find.bySemanticsLabel('guide'), findsNothing);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel(firstLabel))
          .flagsCollection
          .isLink,
      isTrue,
    );
    expect(
      tester
          .getSemantics(find.bySemanticsLabel(secondLabel))
          .flagsCollection
          .isButton,
      isTrue,
    );
    semantics.dispose();

    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);

    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);

    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await press(tester, LogicalKeyboardKey.enter);
    expect(pressed, [firstLabel, secondLabel, address, secondLabel]);

    await tester.tap(find.text('document'));
    await tester.pump();
    expect(pressed.last, firstLabel);
  });

  testWidgets('keyboard focus outlines each wrapped line of a link', (
    tester,
  ) async {
    const TextStyle lineStyle = TextStyle(
      color: Colors.black,
      fontSize: 10,
      height: 1.6,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 113,
            child: InlineText(
              builder: (span) => Text.rich(
                TextSpan(text: 'Go ', children: [span]),
                style: lineStyle,
              ),
              parts: [
                InlineTextPart.link(
                  'one two three four',
                  url: 'https://example.test/document',
                  style: lineStyle,
                  onClick: () {},
                ),
                const InlineTextPart.text('.'),
              ],
            ),
          ),
        ),
      ),
    );

    final RenderBox paragraph = tester.renderObject(find.byType(InlineText));
    expect(paragraph, paintsExactlyCountTimes(#drawRRect, 0));
    await press(tester, LogicalKeyboardKey.tab);

    final Offset origin = tester.getTopLeft(find.byType(InlineText));
    final Rect one = tester.getRect(find.text('one')).shift(-origin);
    final Rect two = tester.getRect(find.text('two')).shift(-origin);
    final Rect three = tester.getRect(find.text('three')).shift(-origin);
    final Rect four = tester.getRect(find.text('four')).shift(-origin);
    expect(one.top, two.top);
    expect(three.top, four.top);
    expect(three.top, greaterThan(one.top));

    final Color color = Theme.of(
      tester.element(find.text('one')),
    ).colorScheme.primary;
    final TestRecordingCanvas canvas = TestRecordingCanvas();
    paragraph.paint(TestRecordingPaintingContext(canvas), Offset.zero);
    final List<Rect> outlines = [];
    for (final RecordedInvocation record in canvas.invocations) {
      if (record.invocation.memberName != #drawRRect) continue;
      final List<dynamic> arguments = record.invocation.positionalArguments;
      final Paint paint = arguments[1] as Paint;
      if (paint.color.toARGB32() != color.toARGB32()) continue;
      expect(paint.style, PaintingStyle.stroke);
      expect(paint.strokeWidth, 2);
      outlines.add((arguments[0] as RRect).outerRect);
    }
    outlines.sort((a, b) => a.top.compareTo(b.top));
    expect(outlines, hasLength(2), reason: canvas.invocations.join('\n'));
    final List<(Rect, Rect)> rows = [(one, two), (three, four)];
    for (final (index, outline) in outlines.indexed) {
      final (first, last) = rows[index];
      expect(outline.left, closeTo(first.left, 0.01));
      expect(outline.right, closeTo(last.right, 0.01));
      expect(outline.top, lessThan(first.center.dy));
      expect(outline.bottom, greaterThan(first.center.dy));
    }
    final TextStyle? word = tester.widget<Text>(find.text('one')).style;
    expect(word?.color, lineStyle.color);
    expect(word?.decoration, TextDecoration.underline);
  });
}
