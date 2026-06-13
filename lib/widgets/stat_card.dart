// Reusable stat card widget — placeholder file.
// The stat card (Total / Full / Filling / Empty counts) is currently
// built inline inside DashboardScreen._statCard().
//
// Extracting it here would allow the same card style to be reused
// in Analytics, Reports, or any future summary screen.
//
// When refactoring, create a widget like:
//
// import 'package:flutter/material.dart';
//
// class StatCard extends StatelessWidget {
//   final String label;   // e.g. 'Full', 'Empty'
//   final String value;   // e.g. '3', '12'
//   final IconData icon;  // e.g. Icons.warning_amber_outlined
//   final Color color;    // e.g. AppTheme.fullColor
//
//   const StatCard({
//     super.key,
//     required this.label,
//     required this.value,
//     required this.icon,
//     required this.color,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: const Color(0xFF1A1A2E),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: color.withOpacity(0.2)),
//         ),
//         child: Row(children: [
//           // Tinted icon box
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: color, size: 18),
//           ),
//           const SizedBox(width: 10),
//           // Value + label stacked vertically
//           Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text(value,
//                 style: TextStyle(
//                     color: color, fontSize: 20, fontWeight: FontWeight.bold)),
//             Text(label,
//                 style: const TextStyle(color: Colors.white38, fontSize: 11)),
//           ]),
//         ]),
//       ),
//     );
//   }
// }
