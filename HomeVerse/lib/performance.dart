import 'package:flutter/material.dart';

/// Use a small number of reusable decoded image sizes. Small cards no
/// longer require the same bitmap as a full-width illustration.
int artDecodeWidth(double logicalWidth, double pixelRatio) {
  if (!logicalWidth.isFinite || logicalWidth <= 0 ||
      !pixelRatio.isFinite || pixelRatio <= 0) {
    return 960;
  }
  final pixels = logicalWidth * pixelRatio;
  for (final bucket in const [128, 256, 384, 512, 768, 960]) {
    if (pixels <= bucket) return bucket;
  }
  return 960;
}

/// Only mount a tab on its first visit. Visited pages stay mounted so
/// scrolling, editor state and undo history survive a tab switch.
class LazyTabStack extends StatefulWidget {
  final int index;
  final List<WidgetBuilder> builders;
  const LazyTabStack({super.key, required this.index, required this.builders});

  @override
  State<LazyTabStack> createState() => _LazyTabStackState();
}

class _LazyTabStackState extends State<LazyTabStack> {
  final Set<int> _visited = {};

  @override
  void initState() {
    super.initState();
    _visited.add(widget.index);
  }

  @override
  void didUpdateWidget(covariant LazyTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    _visited.removeWhere((i) => i >= widget.builders.length);
    _visited.add(widget.index);
  }

  @override
  Widget build(BuildContext context) => IndexedStack(
    index: widget.index,
    children: [
      for (var i = 0; i < widget.builders.length; i++)
        TickerMode(enabled: i == widget.index,
          child: _visited.contains(i)
              ? Builder(builder: widget.builders[i])
              : const SizedBox.shrink()),
    ],
  );
}
