// Campus map screen — renders a custom-painted top-down map with
// colour-coded bin markers, zone filtering, and a "full bins" alert strip.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/bin_provider.dart';
import '../../models/bin_model.dart';
import '../../core/theme/app_theme.dart';
import '../bin_detail/bin_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String _selectedZone = 'All'; // active zone filter
  BinModel? _selectedBin;       // bin tapped on the map (shows info card)

  // Normalised (0–1) positions for each bin on the canvas.
  // Multiply by canvas width/height at paint time to get pixel coordinates.
  final Map<String, Offset> _binPositions = {
    'BIN-01': const Offset(0.20, 0.20),
    'BIN-02': const Offset(0.55, 0.30),
    'BIN-03': const Offset(0.75, 0.55),
    'BIN-04': const Offset(0.35, 0.60),
    'BIN-05': const Offset(0.15, 0.70),
    'BIN-06': const Offset(0.65, 0.75),
    'BIN-07': const Offset(0.45, 0.20),
    'BIN-08': const Offset(0.80, 0.25),
  };

  // Return the correct theme colour for a bin's fill level
  Color _binColor(BinModel bin) {
    if (bin.fillLevel >= 80) return AppTheme.fullColor;
    if (bin.fillLevel >= 50) return AppTheme.fillingColor;
    return AppTheme.emptyColor;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text('Bin Map'),
        backgroundColor: const Color(0xFF1A1A2E),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: () => context.read<BinProvider>().loadBins(),
          ),
        ],
      ),
      body: Consumer<BinProvider>(
        builder: (context, provider, _) {
          // Filter bins by the selected zone (or show all)
          final bins = _selectedZone == 'All'
              ? provider.bins
              : provider.bins.where((b) => b.zone == _selectedZone).toList();

          return Column(children: [
            _buildZoneFilter(provider.bins), // horizontal scrollable zone pills
            Expanded(
              child: Stack(children: [
                _buildMapCanvas(bins),        // custom-painted campus map
                if (_selectedBin != null) _buildBinInfoCard(_selectedBin!), // overlay card
              ]),
            ),
            _buildLegend(),                   // colour key at the bottom
            _buildNearbyFullList(provider.bins), // alert strip for full bins
          ]);
        },
      ),
    );
  }

  // Horizontally scrollable row of zone filter pills
  Widget _buildZoneFilter(List<BinModel> bins) {
    // Build unique sorted zone list, prepend 'All'
    final zones = ['All', ...bins.map((b) => b.zone).toSet().toList()..sort()];
    return Container(
      height: 44,
      color: const Color(0xFF0F0F1A),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: zones.length,
        itemBuilder: (_, i) {
          final zone = zones[i];
          final selected = _selectedZone == zone;
          return GestureDetector(
            onTap: () => setState(() {
              _selectedZone = zone;
              _selectedBin = null; // dismiss any open info card when filter changes
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF4FC3F7) : const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? const Color(0xFF4FC3F7) : Colors.white12,
                ),
              ),
              child: Text(zone,
                  style: TextStyle(
                      color: selected ? const Color(0xFF0F0F1A) : Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
          );
        },
      ),
    );
  }

  // LayoutBuilder measures the canvas and passes dimensions to _CampusMapPainter.
  // Tap detection computes the pixel position of each bin and checks proximity.
  Widget _buildMapCanvas(List<BinModel> bins) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapDown: (details) {
            final tapPos = details.localPosition;
            for (final bin in bins) {
              final pos = _binPositions[bin.id];
              if (pos == null) continue;
              final dx = pos.dx * constraints.maxWidth;
              final dy = pos.dy * constraints.maxHeight;
              // 24-pixel hit area around each bin marker
              if ((tapPos.dx - dx).abs() < 24 && (tapPos.dy - dy).abs() < 24) {
                // Tapping the same bin again dismisses the card (toggle)
                setState(() => _selectedBin = _selectedBin?.id == bin.id ? null : bin);
                return;
              }
            }
            // Tap on empty area dismisses any open info card
            setState(() => _selectedBin = null);
          },
          child: CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _CampusMapPainter(bins: bins, positions: _binPositions),
          ),
        );
      },
    );
  }

  // Floating info card that appears at the top of the map when a bin is tapped
  Widget _buildBinInfoCard(BinModel bin) {
    final color = _binColor(bin);
    return Positioned(
      top: 10, left: 16, right: 16,
      child: GestureDetector(
        // Tapping the card opens the full BinDetailScreen
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BinDetailScreen(bin: bin)),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.4)),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.delete_outline, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(bin.id,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  Text('${bin.location} · ${bin.zone}',
                      style: const TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('${bin.fillLevel.toInt()}%',
                  style: TextStyle(
                      color: color, fontSize: 16, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(bin.status,
                    style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.white24, size: 16),
          ]),
        ),
      ),
    );
  }

  // Colour legend row at the bottom of the map
  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF0F0F1A),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _legendDot('Full',    AppTheme.fullColor),
        const SizedBox(width: 16),
        _legendDot('Filling', AppTheme.fillingColor),
        const SizedBox(width: 16),
        _legendDot('Empty',   AppTheme.emptyColor),
        const SizedBox(width: 16),
        _legendDot('Tap bin for details', Colors.white24, small: true),
      ]),
    );
  }

  Widget _legendDot(String label, Color color, {bool small = false}) {
    return Row(children: [
      Container(
        width:  small ? 6 : 10,
        height: small ? 6 : 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(label,
          style: TextStyle(
              color: small ? Colors.white24 : Colors.white54,
              fontSize: small ? 10 : 11)),
    ]);
  }

  // Horizontal scrollable strip showing bins that need immediate collection
  Widget _buildNearbyFullList(List<BinModel> bins) {
    final fullBins = bins.where((b) => b.fillLevel >= 80).toList();
    if (fullBins.isEmpty) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.warning_amber_rounded,
                color: Color(0xFFE74C3C), size: 14),
            const SizedBox(width: 6),
            Text(
              '${fullBins.length} bin${fullBins.length > 1 ? 's' : ''} need collection',
              style: const TextStyle(
                  color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: fullBins.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final bin = fullBins[i];
                final color = _binColor(bin);
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => BinDetailScreen(bin: bin)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Row(children: [
                      Icon(Icons.location_on, color: color, size: 12),
                      const SizedBox(width: 4),
                      Text('${bin.id} · ${bin.fillLevel.toInt()}%',
                          style: TextStyle(
                              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Custom Campus Map Painter ──────────────────────────────────────────────────
// Draws the background grid, building footprints, road paths,
// and interactive bin markers directly onto a Canvas.
class _CampusMapPainter extends CustomPainter {
  final List<BinModel> bins;
  final Map<String, Offset> positions;

  _CampusMapPainter({required this.bins, required this.positions});

  Color _binColor(BinModel bin) {
    if (bin.fillLevel >= 80) return AppTheme.fullColor;
    if (bin.fillLevel >= 50) return AppTheme.fillingColor;
    return AppTheme.emptyColor;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Fill the canvas with a dark map background
    final bgPaint = Paint()..color = const Color(0xFF111827);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    _drawGrid(canvas, size);
    _drawBuildings(canvas, size);
    _drawPaths(canvas, size);
    _drawBins(canvas, size);
  }

  // Faint grid lines give depth to the map background
  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  // Draw rounded-rectangle building footprints with label text
  void _drawBuildings(Canvas canvas, Size size) {
    final buildings = [
      {'rect': Rect.fromLTWH(size.width*0.05, size.height*0.05, size.width*0.25, size.height*0.20), 'label': 'Admin Block'},
      {'rect': Rect.fromLTWH(size.width*0.40, size.height*0.05, size.width*0.20, size.height*0.18), 'label': 'CS Dept'},
      {'rect': Rect.fromLTWH(size.width*0.68, size.height*0.08, size.width*0.24, size.height*0.22), 'label': 'Hostel A'},
      {'rect': Rect.fromLTWH(size.width*0.05, size.height*0.45, size.width*0.18, size.height*0.25), 'label': 'Sports'},
      {'rect': Rect.fromLTWH(size.width*0.60, size.height*0.42, size.width*0.22, size.height*0.20), 'label': 'Library'},
      {'rect': Rect.fromLTWH(size.width*0.35, size.height*0.70, size.width*0.28, size.height*0.22), 'label': 'Canteen'},
    ];

    final fillPaint   = Paint()..color = const Color(0xFF1E2535);
    final strokePaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final b in buildings) {
      final rect  = b['rect'] as Rect;
      final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      canvas.drawRRect(rRect, fillPaint);
      canvas.drawRRect(rRect, strokePaint);

      // Centre the building name label inside the footprint
      final tp = TextPainter(
        text: TextSpan(
          text: b['label'] as String,
          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(
        rect.center.dx - tp.width / 2,
        rect.center.dy - tp.height / 2,
      ));
    }
  }

  // Three wide semi-transparent strokes representing campus roads
  void _drawPaths(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final paths = [
      [Offset(size.width*0.30, 0),    Offset(size.width*0.30, size.height)], // vertical road
      [Offset(0, size.height*0.40),   Offset(size.width, size.height*0.40)], // horizontal road
      [Offset(size.width*0.60, 0),    Offset(size.width*0.60, size.height)], // second vertical
    ];

    for (final p in paths) {
      canvas.drawLine(p[0], p[1], paint);
    }
  }

  // Draw each bin as concentric circles with an ID and fill-% label
  void _drawBins(Canvas canvas, Size size) {
    for (final bin in bins) {
      final pos = positions[bin.id];
      if (pos == null) continue; // skip bins without a defined position

      final dx    = pos.dx * size.width;
      final dy    = pos.dy * size.height;
      final color = _binColor(bin);

      // Outer glow — large translucent circle
      canvas.drawCircle(
        Offset(dx, dy),
        18,
        Paint()..color = color.withOpacity(0.15),
      );

      // Status ring
      canvas.drawCircle(
        Offset(dx, dy),
        14,
        Paint()
          ..color = color.withOpacity(0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      // Dark inner fill circle (background for the colour dot)
      canvas.drawCircle(
        Offset(dx, dy),
        11,
        Paint()..color = const Color(0xFF1A1A2E),
      );

      // Solid colour dot in the centre
      canvas.drawCircle(
        Offset(dx, dy),
        6,
        Paint()..color = color,
      );

      // Bin ID label below the marker
      final tp = TextPainter(
        text: TextSpan(
          text: bin.id,
          style: const TextStyle(
              color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(dx - tp.width / 2, dy + 16));

      // Fill percentage label below the ID
      final fp = TextPainter(
        text: TextSpan(
          text: '${bin.fillLevel.toInt()}%',
          style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      fp.paint(canvas, Offset(dx - fp.width / 2, dy + 26));
    }
  }

  // Always repaint when bins data changes (fill levels update every 15 s)
  @override
  bool shouldRepaint(_CampusMapPainter old) => true;
}
