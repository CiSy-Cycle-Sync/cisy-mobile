import 'package:material_ui/material_ui.dart';
import "package:flutter/services.dart";

class PhasePageLayout extends StatelessWidget{
  const PhasePageLayout({
    super.key,
    required this.backgroundColor,
    this.child,
    this.action
  });

  final Color backgroundColor;
  final Widget? child;
  final Widget? action;


  @override 
  Widget build(BuildContext context){
     return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // üstteki saat ve ikonlar beyaz
      child: ColoredBox(
        color: backgroundColor,
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 140),
                child: child ?? const SizedBox.shrink(),
              ),
              if (action != null)
                Positioned(
                  right: 20,
                  bottom: 64,
                  child: action!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}