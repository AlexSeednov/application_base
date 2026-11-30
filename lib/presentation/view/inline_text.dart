import 'dart:ui' show BoxHeightStyle;

import 'package:application_base/core/service/platform_service.dart';
import 'package:application_base/presentation/view/empty_button.dart';
import 'package:application_base/presentation/view/route_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// A paragraph part with optional link or button behavior.
final class InlineTextPart {
  /// Ordinary text, optionally with a style of its own.
  const InlineTextPart.text(this.text, {this.style})
    : url = null,
      onClick = null,
      _isAddress = false;

  /// A link caption that can wrap at spaces.
  const InlineTextPart.link(
    this.text, {
    required String this.url,
    required TextStyle this.style,
    required VoidCallback this.onClick,
  }) : _isAddress = false;

  /// A visible URL or email address that can also wrap at URL separators.
  const InlineTextPart.address(
    this.text, {
    required String this.url,
    required TextStyle this.style,
    required VoidCallback this.onClick,
  }) : _isAddress = true;

  /// A button in a sentence, with the specified text style.
  const InlineTextPart.action(
    this.text, {
    required TextStyle this.style,
    required VoidCallback this.onClick,
  }) : url = null,
       _isAddress = false;

  /// The visible text and, for controls, the accessible name.
  final String text;

  ///
  final TextStyle? style;

  ///
  final String? url;

  ///
  final VoidCallback? onClick;

  ///
  final bool _isAddress;
}

/// Builds an inline paragraph for [Text.rich], [RichText] or a text wrapper.
///
/// Each link or button has one Tab stop and one accessibility label. Its
/// fragments share a focus outline and keep their individual pointer targets
/// so the paragraph can wrap them and the browser can handle link gestures.
final class InlineText extends StatefulWidget {
  ///
  const InlineText({required this.parts, required this.builder, super.key});

  ///
  final List<InlineTextPart> parts;

  /// Builds the surrounding paragraph with the generated text span.
  final Widget Function(TextSpan span) builder;

  ///
  @override
  State<InlineText> createState() => _InlineTextState();
}

///
final class _InlineTextState extends State<InlineText> {
  /// Spaces remain text so the parent paragraph can wrap at them.
  static final RegExp _wordOrSpace = RegExp(r'\S+|\s+');

  /// URL separators belong to the fragment on their left. Keep the expression
  /// free of lookbehind for Safari versions that do not support it.
  static final RegExp _addressFragment = RegExp('[^/.?&=#_@-]*[/.?&=#_@-]*');

  /// Keep a right-to-left address in one fragment so its parts stay in order.
  static final RegExp _rightToLeft = RegExp(
    r'[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]',
  );

  ///
  int? _focusedPart;

  ///
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
  }

  ///
  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    super.dispose();
  }

  ///
  void _onHighlightModeChanged(FocusHighlightMode mode) {
    if (_focusedPart != null) setState(() {});
  }

  /// A previous part losing focus must not clear the next focused part.
  void _onFocusChanged(int index, bool focused) {
    if (_focusedPart == index ? !focused : focused) {
      setState(() => _focusedPart = focused ? index : null);
    }
  }

  ///
  @override
  Widget build(BuildContext context) {
    final keyboardFocus =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final List<InlineSpan> spans = [];
    TextSpan? focusedSpan;
    for (final (index, part) in widget.parts.indexed) {
      if (part.onClick == null || part.text.trim().isEmpty) {
        spans.add(TextSpan(text: part.text, style: part.style));
        continue;
      }
      final TextSpan span = _interactiveSpan(part, index: index);
      spans.add(span);
      if (keyboardFocus && _focusedPart == index) focusedSpan = span;
    }
    return _InlineFocusOutline(
      span: focusedSpan,
      color: Theme.of(context).colorScheme.primary,
      child: widget.builder(TextSpan(children: spans)),
    );
  }

  ///
  TextSpan _interactiveSpan(InlineTextPart part, {required int index}) {
    final TextStyle base = part.style!;
    final TextStyle style = part.url == null
        ? base
        : base.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: base.decorationColor ?? base.color,
          );
    final Iterable<String> fragments = switch (part) {
      InlineTextPart(_isAddress: true, :final text)
          when _rightToLeft.hasMatch(text) =>
        [text],
      InlineTextPart(_isAddress: true, :final text) =>
        _addressFragment
            .allMatches(text)
            .map((match) => match[0]!)
            .where((fragment) => fragment.isNotEmpty),
      _ => _wordOrSpace.allMatches(part.text).map((match) => match[0]!),
    };

    bool first = true;
    final List<InlineSpan> spans = [];
    for (final String fragment in fragments) {
      if (fragment.trim().isEmpty) {
        spans.add(TextSpan(text: fragment, style: style));
        continue;
      }

      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: _target(part, fragment, style, index: index, first: first),
        ),
      );
      first = false;
    }
    return TextSpan(style: style, children: spans);
  }

  /// Each fragment keeps the native browser link overlay. Only the first
  /// fragment exposes the control to keyboard traversal and assistive tech.
  Widget _target(
    InlineTextPart part,
    String fragment,
    TextStyle style, {
    required int index,
    required bool first,
  }) {
    final target = Material(
      type: MaterialType.transparency,
      child: RouteLink(
        path: part.url,
        onClick: part.onClick,
        showFocusRing: false,
        child: Text(
          fragment,
          style: style,
          semanticsLabel: first ? part.text : null,
          // The paragraph already scales its WidgetSpan placeholders.
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
    if (!first) return ExcludeSemantics(child: ExcludeFocus(child: target));

    return Focus(
      canRequestFocus: false,
      includeSemantics: false,
      onFocusChange: (focused) => _onFocusChanged(index, focused),
      child: Semantics(
        container: true,
        button: part.url == null ? true : null,
        // On the web RouteLink also binds the link to the browser overlay.
        link: part.url != null && !isWeb ? true : null,
        child: target,
      ),
    );
  }
}

/// Paints the outline using the surrounding paragraph's final line layout.
final class _InlineFocusOutline extends SingleChildRenderObjectWidget {
  ///
  const _InlineFocusOutline({
    required this.span,
    required this.color,
    required super.child,
  });

  ///
  final TextSpan? span;

  ///
  final Color color;

  ///
  @override
  _RenderInlineFocusOutline createRenderObject(BuildContext context) =>
      _RenderInlineFocusOutline(span, color);

  ///
  @override
  void updateRenderObject(
    BuildContext context,
    _RenderInlineFocusOutline renderObject,
  ) => renderObject.update(span, color);
}

///
final class _RenderInlineFocusOutline extends RenderProxyBox {
  ///
  _RenderInlineFocusOutline(this._span, this._color);

  ///
  TextSpan? _span;

  ///
  Color _color;

  ///
  void update(TextSpan? span, Color color) {
    if (identical(_span, span) && _color == color) return;
    _span = span;
    _color = color;
    markNeedsPaint();
  }

  ///
  @override
  void paint(PaintingContext context, Offset offset) {
    if (_span case final TextSpan span) {
      void paintOutline(RenderObject object) {
        if (object is RenderParagraph) {
          final int? start = _findOffset(object.text, span);
          if (start != null) {
            _paintOutline(context.canvas, offset, object, span, start);
            return;
          }
        }
        object.visitChildren(paintOutline);
      }

      visitChildren(paintOutline);
    }
    super.paint(context, offset);
  }

  /// Locate the span in the actual paragraph, including any text the builder
  /// wraps around it. Each widget placeholder occupies one code unit.
  int? _findOffset(InlineSpan paragraph, TextSpan target) {
    int offset = 0;
    int? start;
    bool visit(InlineSpan span) {
      if (identical(span, target)) {
        start = offset;
        return false;
      }
      offset += switch (span) {
        TextSpan(:final text) => text?.length ?? 0,
        PlaceholderSpan() => 1,
        _ => 0,
      };
      return span.visitDirectChildren(visit);
    }

    visit(paragraph);
    return start;
  }

  /// Join adjacent boxes on each visual line, including intervening spaces.
  /// Disjoint runs in bidirectional text keep their own outline.
  void _paintOutline(
    Canvas canvas,
    Offset offset,
    RenderParagraph paragraph,
    TextSpan span,
    int start,
  ) {
    final Rect? visibleBounds = paragraph.overflow == TextOverflow.visible
        ? null
        : Offset.zero & paragraph.size;
    final List<({Rect bounds, bool isWord})> boxes = [];
    int fragmentStart = start;
    for (final InlineSpan fragment in span.children!) {
      final bool isWord = fragment is WidgetSpan;
      final int end =
          fragmentStart + (isWord ? 1 : (fragment as TextSpan).text!.length);
      for (final box in paragraph.getBoxesForSelection(
        TextSelection(baseOffset: fragmentStart, extentOffset: end),
        boxHeightStyle: BoxHeightStyle.max,
      )) {
        final Rect rect = box.toRect();
        final Rect bounds = visibleBounds == null
            ? rect
            : rect.intersect(visibleBounds);
        if (!bounds.isEmpty) boxes.add((bounds: bounds, isWord: isWord));
      }
      fragmentStart = end;
    }
    if (boxes.isEmpty) return;
    boxes.sort((a, b) => a.bounds.left.compareTo(b.bounds.left));

    // Spaces connect adjacent words. At a line wrap they can extend past the
    // last word, so keep word bounds separately for the sides of the outline.
    final List<({Rect bounds, Rect? words})> lines = [];
    for (final (bounds: box, :isWord) in boxes) {
      final int lineIndex = lines.indexWhere(
        (line) =>
            line.bounds.top < box.bottom &&
            box.top < line.bounds.bottom &&
            box.left <= line.bounds.right + 0.01,
      );
      if (lineIndex == -1) {
        lines.add((bounds: box, words: isWord ? box : null));
      } else {
        final line = lines[lineIndex];
        lines[lineIndex] = (
          bounds: line.bounds.expandToInclude(box),
          words: isWord ? line.words?.expandToInclude(box) ?? box : line.words,
        );
      }
    }

    const double width = EmptyButton.focusRingWidth;
    const double halfWidth = width / 2;
    final Paint paint = Paint()
      ..color = _color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..transform(paragraph.getTransformTo(this).storage);
    for (final (bounds: line, :words) in lines) {
      // The top and bottom stay within the line, even with tight leading.
      if (words == null || line.height <= width) continue;
      final Rect outline = Rect.fromLTRB(
        words.left,
        line.top + halfWidth,
        words.right,
        line.bottom - halfWidth,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(outline, const Radius.circular(3)),
        paint,
      );
    }
    canvas.restore();
  }
}
