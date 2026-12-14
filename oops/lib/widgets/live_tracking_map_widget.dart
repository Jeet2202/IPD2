import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/services.dart';
import '../l10n/app_translations.dart';
import '../services/mapbox_directions_service.dart';

class LiveTrackingMapWidget extends StatefulWidget {
  final double customerLat;
  final double customerLng;
  final double? workerLat;
  final double? workerLng;
  final int? etaMinutes;
  final double? distanceMeters;
  final String? lastUpdated;

  const LiveTrackingMapWidget({
    super.key,
    required this.customerLat,
    required this.customerLng,
    this.workerLat,
    this.workerLng,
    this.etaMinutes,
    this.distanceMeters,
    this.lastUpdated,
  });

  @override
  State<LiveTrackingMapWidget> createState() => _LiveTrackingMapWidgetState();
}

class _LiveTrackingMapWidgetState extends State<LiveTrackingMapWidget> {
  MapboxMap? _mapboxMap;
  PointAnnotationManager? _pointAnnotationManager;
  PointAnnotation? _customerAnnotation;
  CircleAnnotationManager? _circleAnnotationManager;
  CircleAnnotation? _workerCircle;
  PolylineAnnotationManager? _polylineAnnotationManager;
  PolylineAnnotation? _routeAnnotation;

  @override
  void initState() {
    super.initState();
    final token = dotenv.env['MAPBOX_PUBLIC_TOKEN'] ?? 'YOUR_MAPBOX_PUBLIC_TOKEN_HERE';
    MapboxOptions.setAccessToken(token);
  }

  void _onMapCreated(MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;
    
    _pointAnnotationManager = await mapboxMap.annotations.createPointAnnotationManager();
    _circleAnnotationManager = await mapboxMap.annotations.createCircleAnnotationManager();
    _polylineAnnotationManager = await mapboxMap.annotations.createPolylineAnnotationManager();

    // Create Customer Annotation
    _customerAnnotation = await _pointAnnotationManager!.create(PointAnnotationOptions(
      geometry: Point(coordinates: Position(widget.customerLng, widget.customerLat)),
      iconImage: 'marker-15', // Built-in mapbox marker
    ));

    // Create Worker Annotation if exists
    if (widget.workerLat != null && widget.workerLng != null) {
      _createOrUpdateWorkerAnnotation(widget.workerLat!, widget.workerLng!);
    }
  }

  Future<void> _createOrUpdateWorkerAnnotation(double lat, double lng) async {
    if (_circleAnnotationManager == null) return;
    
    final point = Point(coordinates: Position(lng, lat));
    
    if (_workerCircle == null) {
        _workerCircle = await _circleAnnotationManager!.create(CircleAnnotationOptions(
            geometry: point,
            circleRadius: 8.0,
            circleColor: 0xFF2563EB, // Blue color
            circleStrokeColor: 0xFFFFFFFF, // White outline
            circleStrokeWidth: 3.0,
        ));
    } else {
        _workerCircle!.geometry = point;
        _circleAnnotationManager!.update(_workerCircle!);
    }
    _drawRoute(lat, lng);
    _fitCamera(lat, lng);
  }

  Future<void> _drawRoute(double workerLat, double workerLng) async {
    if (_polylineAnnotationManager == null) return;
    try {
      final coords = await MapboxDirectionsService.instance.getRouteCoordinates(
        workerLat, workerLng, widget.customerLat, widget.customerLng
      );
      if (coords.isEmpty) return;

      final positions = coords.map((c) => Position(c[0], c[1])).toList();
      final lineString = LineString(coordinates: positions);

      if (_routeAnnotation == null) {
        _routeAnnotation = await _polylineAnnotationManager!.create(PolylineAnnotationOptions(
          geometry: lineString,
          lineColor: 0xFF2563EB, // Blue color
          lineWidth: 4.0,
        ));
      } else {
        _routeAnnotation!.geometry = lineString;
        _polylineAnnotationManager!.update(_routeAnnotation!);
      }
    } catch (e) {
      debugPrint("Failed to draw route: $e");
    }
  }

  void _fitCamera(double workerLat, double workerLng) {
     if (_mapboxMap == null) return;
     // To fit both, calculate bounds
     final swLat = workerLat < widget.customerLat ? workerLat : widget.customerLat;
     final neLat = workerLat > widget.customerLat ? workerLat : widget.customerLat;
     final swLng = workerLng < widget.customerLng ? workerLng : widget.customerLng;
     final neLng = workerLng > widget.customerLng ? workerLng : widget.customerLng;

     // Add padding
     final latDiff = neLat - swLat;
     final lngDiff = neLng - swLng;

     final paddedSwLat = swLat - (latDiff * 0.2);
     final paddedNeLat = neLat + (latDiff * 0.2);
     final paddedSwLng = swLng - (lngDiff * 0.2);
     final paddedNeLng = neLng + (lngDiff * 0.2);

     final cameraOptions = _mapboxMap!.cameraForCoordinateBounds(
         CoordinateBounds(
             southwest: Point(coordinates: Position(paddedSwLng, paddedSwLat)),
             northeast: Point(coordinates: Position(paddedNeLng, paddedNeLat)),
             infiniteBounds: false,
         ),
         MbxEdgeInsets(top: 50.0, left: 50.0, bottom: 50.0, right: 50.0),
         0.0, // bearing
         0.0, // pitch
         null, // maxZoom
         null  // offset
     );
     
     cameraOptions.then((options) {
        _mapboxMap!.setCamera(options);
     });
  }

  @override
  void didUpdateWidget(covariant LiveTrackingMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.workerLat != oldWidget.workerLat || widget.workerLng != oldWidget.workerLng) {
      if (widget.workerLat != null && widget.workerLng != null) {
        _createOrUpdateWorkerAnnotation(widget.workerLat!, widget.workerLng!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasWorkerLocation = widget.workerLat != null && widget.workerLng != null;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.slate200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            color: AppColors.slate50,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(LucideIcons.mapPin, color: AppColors.textPrimary, size: 20),
                const SizedBox(width: 8),
                Text('live_worker_location'.tr(context),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.slate900),
                ),
                const Spacer(),
                if (widget.etaMinutes != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'ETA: ${widget.etaMinutes} min',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Map Area
          SizedBox(
            height: 250,
            child: Stack(
              children: [
                MapWidget(
                  onMapCreated: _onMapCreated,
                  gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                    Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer(),
                    ),
                  },
                  cameraOptions: CameraOptions(
                      center: Point(coordinates: Position(
                          hasWorkerLocation ? widget.workerLng! : widget.customerLng, 
                          hasWorkerLocation ? widget.workerLat! : widget.customerLat
                      )),
                      zoom: 14.0,
                  ),
                ),
                
                // Offline overlay / waiting
                if (!hasWorkerLocation)
                  Container(
                    color: Colors.white.withOpacity(0.8),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.mapPinOff, color: AppColors.slate400, size: 32),
                        const SizedBox(height: 8),
                        Text(
                          widget.lastUpdated != null
                              ? 'Location unavailable.\nLast updated: ${widget.lastUpdated}'
                              : 'Waiting for worker to start travelling...',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.slate500,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          
          // Footer / Details
          if (hasWorkerLocation && widget.distanceMeters != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Distance: ${(widget.distanceMeters! / 1000).toStringAsFixed(1)} km',
                    style: const TextStyle(fontSize: 13, color: AppColors.slate500, fontWeight: FontWeight.w500),
                  ),
                  if (widget.lastUpdated != null)
                    Text(
                      'Updated: ${widget.lastUpdated}',
                      style: const TextStyle(fontSize: 12, color: AppColors.slate400),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
