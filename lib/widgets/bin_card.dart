// Reusable bin card widget — placeholder file.
// The bin card UI is currently built inline inside DashboardScreen._buildBinCard().
//
// Extracting it here as a standalone widget would:
//   - Allow reuse in MapScreen, SearchScreen, or any future list
//   - Make DashboardScreen shorter and easier to read
//   - Enable independent testing of the card layout
//
// When refactoring, move _buildBinCard() from dashboard_screen.dart here:
//
// import 'package:flutter/material.dart';
// import '../models/bin_model.dart';
// import '../core/theme/app_theme.dart';
// import '../screens/bin_detail/bin_detail_screen.dart';
//
// class BinCard extends StatelessWidget {
//   final BinModel bin;
//   const BinCard({super.key, required this.bin});
//
//   @override
//   Widget build(BuildContext context) {
//     // colour based on fill level
//     final color = bin.fillLevel >= 80
//         ? AppTheme.fullColor
//         : bin.fillLevel >= 50
//             ? AppTheme.fillingColor
//             : AppTheme.emptyColor;
//     // ... card layout with progress bar, status badge, time-ago label
//   }
// }
