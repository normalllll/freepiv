// app-owned: reader
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A title and a subtitle side by side on one line, sharing the width by what
/// they hold. Both keep their whole width when they fit. Otherwise the
/// shorter keeps its whole width while it needs no more than its share (the
/// subtitle up to [subtitleShare] of the line, the title up to the rest) and
/// the other ends in an ellipsis; two long ones divide the line by those
/// shares. The line is as wide as what it shows, so a short title leaves the
/// rest of the row free.
class ReaderTitleLine extends MultiChildRenderObjectWidget {
  ReaderTitleLine({required Widget title, Widget? subtitle, this.gap = 8, this.subtitleShare = .4, super.key}) : super(children: [title, ?subtitle]);

  final double gap;
  final double subtitleShare;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderReaderTitleLine(gap: gap, subtitleShare: subtitleShare);

  @override
  void updateRenderObject(BuildContext context, RenderReaderTitleLine renderObject) => renderObject
    ..gap = gap
    ..subtitleShare = subtitleShare;
}

class _TitleLineParentData extends ContainerBoxParentData<RenderBox> {}

class RenderReaderTitleLine extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _TitleLineParentData>, RenderBoxContainerDefaultsMixin<RenderBox, _TitleLineParentData> {
  // Named parameters cannot be private, so the fields are set in the list.
  // ignore: prefer_initializing_formals
  RenderReaderTitleLine({required double gap, required double subtitleShare}) : _gap = gap, _subtitleShare = subtitleShare;

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _subtitleShare;
  set subtitleShare(double value) {
    if (value == _subtitleShare) return;
    _subtitleShare = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleLineParentData) child.parentData = _TitleLineParentData();
  }

  RenderBox? get _title => firstChild;
  RenderBox? get _subtitle => _title == null ? null : childAfter(_title!);

  /// The widths the title and the subtitle get within [maxWidth].
  (double, double) _widths(double maxWidth) {
    final title = _title?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    final subtitleBox = _subtitle;
    if (subtitleBox == null) return (math.min(title, maxWidth), 0);
    final subtitle = subtitleBox.getMaxIntrinsicWidth(double.infinity);
    final room = math.max(0.0, maxWidth - _gap);
    if (title + subtitle <= room) return (title, subtitle);
    final subtitleRoom = room * _subtitleShare;
    if (subtitle <= subtitleRoom) return (room - subtitle, subtitle);
    if (title <= room - subtitleRoom) return (title, room - title);
    return (room - subtitleRoom, subtitleRoom);
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final (titleWidth, subtitleWidth) = _widths(constraints.maxWidth);
    Size place(RenderBox? child, double width) {
      if (child == null) return Size.zero;
      final inner = BoxConstraints(maxWidth: width, maxHeight: constraints.maxHeight);
      if (dry) return child.getDryLayout(inner);
      child.layout(inner, parentUsesSize: true);
      return child.size;
    }

    final title = place(_title, titleWidth);
    final subtitle = place(_subtitle, subtitleWidth);
    final width = title.width + (_subtitle == null ? 0 : _gap + subtitle.width);
    final size = constraints.constrain(Size(width, math.max(title.height, subtitle.height)));
    if (!dry) {
      if (_title case final box?) (box.parentData! as _TitleLineParentData).offset = Offset(0, (size.height - title.height) / 2);
      if (_subtitle case final box?) {
        (box.parentData! as _TitleLineParentData).offset = Offset(title.width + _gap, (size.height - subtitle.height) / 2);
      }
    }
    return size;
  }

  @override
  void performLayout() => size = _layout(constraints, dry: false);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _layout(constraints, dry: true);

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) {
    final title = _title?.getMaxIntrinsicWidth(height) ?? 0;
    final subtitle = _subtitle?.getMaxIntrinsicWidth(height);
    return subtitle == null ? title : title + _gap + subtitle;
  }

  @override
  double computeMinIntrinsicHeight(double width) => math.max(_title?.getMinIntrinsicHeight(width) ?? 0, _subtitle?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(_title?.getMaxIntrinsicHeight(width) ?? 0, _subtitle?.getMaxIntrinsicHeight(width) ?? 0);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);
}
