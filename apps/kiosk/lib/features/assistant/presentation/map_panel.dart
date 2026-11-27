import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/campus_location.dart';
import 'assistant_design.dart';
import 'assistant_strings.dart';

class MapPanel extends StatefulWidget {
  final CampusLocation? location;
  final LatLng? targetPosition;
  final AssistantStrings strings;

  const MapPanel({
    super.key,
    this.location,
    this.targetPosition,
    this.strings = const AssistantStrings(isArabic: true),
  });

  @override
  State<MapPanel> createState() => _MapPanelState();
}

class _MapPanelState extends State<MapPanel> {
  static const LatLng _campusPosition = LatLng(30.5409898, 31.1683625);

  static const double _initialZoom = 16;
  static const double _focusedZoom = 17.5;
  static const double _minZoom = 3;
  static const double _maxZoom = 19;

  final MapController _mapController = MapController();

  LatLng get _activePoint => widget.targetPosition ?? _campusPosition;

  @override
  void didUpdateWidget(covariant MapPanel oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.location?.name != widget.location?.name ||
        oldWidget.targetPosition != widget.targetPosition) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final zoom = widget.targetPosition != null
            ? _focusedZoom
            : _initialZoom;
        _mapController.move(_activePoint, zoom);
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final zoom = math.max(_minZoom, math.min(_maxZoom, camera.zoom + delta));
    _mapController.move(camera.center, zoom);
  }

  void _recenter() {
    _mapController.move(_activePoint, _initialZoom);
  }

  @override
  Widget build(BuildContext context) {
    final activeLocation = widget.location;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AssistantDesign.panelSurface,
        borderRadius: BorderRadius.circular(AssistantDesign.panelRadius),
        border: Border.all(color: AssistantDesign.panelBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: AssistantDesign.space2),
          Expanded(child: _buildMap(activeLocation)),
          const SizedBox(height: AssistantDesign.space2),
          _buildLocationCard(activeLocation),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AssistantDesign.accentCyan.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AssistantDesign.chipRadius),
            border: Border.all(
              color: AssistantDesign.accentCyan.withValues(alpha: 0.35),
            ),
          ),
          child: const Icon(
            Icons.map_outlined,
            color: AssistantDesign.accentCyan,
            size: 26,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.strings.mapTitle,
                style: const TextStyle(
                  color: AssistantDesign.textPrimary,
                  fontSize: AssistantDesign.textHeading,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.strings.mapSubtitle,
                style: const TextStyle(
                  color: AssistantDesign.textSecondary,
                  fontSize: AssistantDesign.textMeta,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMap(CampusLocation? location) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AssistantDesign.controlRadius),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _activePoint,
              initialZoom: _initialZoom,
              minZoom: _minZoom,
              maxZoom: _maxZoom,
              backgroundColor: AssistantDesign.canvasTop,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'unihub_kiosk',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _activePoint,
                    width: 240,
                    height: 84,
                    alignment: Alignment.topCenter,
                    child: _MapPin(
                      label: location?.name ?? widget.strings.campusDefaultPin,
                    ),
                  ),
                ],
              ),
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('© OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          PositionedDirectional(
            top: 12,
            end: 12,
            child: Column(
              children: [
                _MapControlButton(
                  icon: Icons.add,
                  tooltip: widget.strings.zoomIn,
                  onPressed: () => _zoomBy(1),
                ),
                const SizedBox(height: 8),
                _MapControlButton(
                  icon: Icons.remove,
                  tooltip: widget.strings.zoomOut,
                  onPressed: () => _zoomBy(-1),
                ),
                const SizedBox(height: 8),
                _MapControlButton(
                  icon: Icons.my_location,
                  tooltip: widget.strings.recenterMap,
                  onPressed: _recenter,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(CampusLocation? location) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AssistantDesign.space2),
      decoration: BoxDecoration(
        color: AssistantDesign.panelElevated,
        borderRadius: BorderRadius.circular(AssistantDesign.controlRadius),
        border: Border.all(color: AssistantDesign.panelBorder),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: location == null
            ? _buildEmptyCard()
            : _buildDetailsCard(location),
      ),
    );
  }

  Widget _buildEmptyCard() {
    return Row(
      key: const ValueKey('map-empty'),
      children: [
        const Icon(
          Icons.info_outline,
          color: AssistantDesign.accentCyan,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            widget.strings.mapEmptyHint,
            style: const TextStyle(
              color: AssistantDesign.textSecondary,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsCard(CampusLocation location) {
    return Column(
      key: ValueKey('map-${location.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.place_outlined,
              color: AssistantDesign.accentCyan,
              size: 24,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                location.name,
                style: const TextStyle(
                  color: AssistantDesign.textPrimary,
                  fontSize: AssistantDesign.textBody,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          location.building,
          style: const TextStyle(
            color: AssistantDesign.accentCyan,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          location.description,
          style: const TextStyle(
            color: AssistantDesign.textSecondary,
            fontSize: AssistantDesign.textMeta,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 240),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AssistantDesign.canvasTop,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AssistantDesign.accentCyan.withValues(alpha: 0.7),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Icon(
          Icons.location_on,
          color: AssistantDesign.accentTeal,
          size: 40,
        ),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AssistantDesign.chipRadius),
      side: const BorderSide(color: AssistantDesign.panelBorder),
    );

    return Tooltip(
      message: tooltip,
      child: Material(
        color: AssistantDesign.panelSurface.withValues(alpha: 0.94),
        elevation: 4,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onPressed,
          child: SizedBox(
            width: 50,
            height: 50,
            child: Icon(icon, size: 25, color: AssistantDesign.accentCyan),
          ),
        ),
      ),
    );
  }
}
