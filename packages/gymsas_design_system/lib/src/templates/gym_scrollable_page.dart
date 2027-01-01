import 'package:flutter/material.dart';

class GymScrollablePage extends StatelessWidget {
  const GymScrollablePage({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
    this.backgroundColor,
    this.bottomNavigationBar,
    this.header,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;

  /// Contenido que permanece visible encima del desplazamiento.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      bottomNavigationBar: bottomNavigationBar,
      body: SafeArea(
        child: header == null
            ? SingleChildScrollView(padding: padding, child: child)
            : Column(
                children: [
                  header!,
                  Expanded(
                    child: SingleChildScrollView(
                      padding: padding,
                      child: child,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
