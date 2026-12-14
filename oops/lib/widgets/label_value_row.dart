import 'package:flutter/material.dart';

/// A "label ........ value" row that cannot overflow.
///
/// The label takes its natural width (up to [maxLabelFraction] of the row), the
/// value gets the remaining space, is right-aligned and wraps onto extra lines
/// when it is long ("Site visit / Quote dependent", long names, translations,
/// large text scale). Replaces
/// `Row(mainAxisAlignment: spaceBetween, children: [Text, Text])`, which
/// overflows as soon as both texts do not fit on one line.
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({
    super.key,
    required this.label,
    required this.value,
    this.maxLabelFraction = 0.6,
    this.gap = 12,
    this.crossAxisAlignment = CrossAxisAlignment.baseline,
  });

  final Text label;
  final Text value;
  final double maxLabelFraction;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final valueText = value.data == null
        ? value
        : Text(
            value.data!,
            style: value.style,
            textAlign: value.textAlign ?? TextAlign.right,
            maxLines: value.maxLines,
            overflow: value.overflow,
            softWrap: value.softWrap,
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded = constraints.maxWidth.isFinite;
        return Row(
          crossAxisAlignment: crossAxisAlignment,
          textBaseline: TextBaseline.alphabetic,
          children: [
            if (bounded)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * maxLabelFraction,
                ),
                child: label,
              )
            else
              label,
            SizedBox(width: gap),
            if (bounded) Expanded(child: valueText) else valueText,
          ],
        );
      },
    );
  }
}
