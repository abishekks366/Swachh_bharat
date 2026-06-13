// Reusable animated fill gauge widget — placeholder file.
// The circular fill gauge is currently built inline inside
// BinDetailScreen._buildGaugeCard().
//
// Extracting it here as a standalone widget would allow:
//   - Reuse on any screen that needs a circular fill indicator
//   - Passing fillLevel and color as parameters from outside
//   - The animation controller to be self-contained inside this widget
//
// When refactoring, create a widget like:
//
// import 'package:flutter/material.dart';
//
// class FillGauge extends StatefulWidget {
//   final double fillLevel;   // 0.0 – 100.0
//   final Color color;        // derived from fill level by the caller
//   const FillGauge({super.key, required this.fillLevel, required this.color});
//
//   @override
//   State<FillGauge> createState() => _FillGaugeState();
// }
//
// class _FillGaugeState extends State<FillGauge>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _anim;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1200),
//     );
//     _anim = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeOut),
//     );
//     _controller.forward();
//   }
//
//   @override
//   void dispose() { _controller.dispose(); super.dispose(); }
//
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _anim,
//       builder: (_, __) {
//         final level = widget.fillLevel * _anim.value;
//         return CircularProgressIndicator(
//           value: level / 100,
//           strokeWidth: 12,
//           valueColor: AlwaysStoppedAnimation<Color>(widget.color),
//           strokeCap: StrokeCap.round,
//         );
//       },
//     );
//   }
// }
