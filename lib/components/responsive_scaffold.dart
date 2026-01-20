import 'package:flutter/material.dart';

class ResponsiveScaffold extends StatelessWidget {
  final String? title;
  final Widget Function(BuildContext context, bool wide) builder;

  const ResponsiveScaffold({
    super.key,
    this.title,
    required this.builder,
  });

  static const double maxContentWidth = 900;
  static const double breakpoint = 600;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title == null ? null : AppBar(title: Text(title!)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= breakpoint;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: builder(context, wide),
              ),
            ),
          );
        },
      ),
    );
  }
}
