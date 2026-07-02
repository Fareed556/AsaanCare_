import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/doctor.dart';
import '../../services/maps_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/google_maps_loader.dart';

class HospitalMapScreen extends StatefulWidget {
  const HospitalMapScreen({super.key, required this.doctor});

  final Doctor doctor;

  @override
  State<HospitalMapScreen> createState() => _HospitalMapScreenState();
}

class _HospitalMapScreenState extends State<HospitalMapScreen> {
  late final LatLng _hospitalPosition;
  late final Set<Marker> _markers;
  bool _mapsReady = false;
  String? _mapsError;

  @override
  void initState() {
    super.initState();
    _hospitalPosition =
        LatLng(widget.doctor.latitude, widget.doctor.longitude);
    _markers = {
      Marker(
        markerId: MarkerId(widget.doctor.id),
        position: _hospitalPosition,
        infoWindow: InfoWindow(
          title: widget.doctor.hospitalName,
          snippet: widget.doctor.name,
        ),
      ),
    };
    _loadMaps();
  }

  Future<void> _loadMaps() async {
    try {
      await loadGoogleMapsScript(MapsService.apiKeyPlaceholder);
      if (!mounted) return;
      setState(() => _mapsReady = true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mapsError =
            'Map could not load. Use Get Directions or add your Maps API key.';
      });
    }
  }

  Future<void> _openDirections() async {
    final lat = widget.doctor.latitude;
    final lng = widget.doctor.longitude;
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _callHospital() async {
    final uri = Uri.parse('tel:${widget.doctor.hospitalPhone}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not open dialer. Call ${widget.doctor.hospitalPhone}',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      body: Stack(
        children: [
          if (_mapsReady)
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _hospitalPosition,
                zoom: 15,
              ),
              markers: _markers,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            )
          else
            ColoredBox(
              color: AppColors.lightBlue,
              child: Center(
                child: _mapsError != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _mapsError!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(color: AppColors.grey),
                        ),
                      )
                    : const CircularProgressIndicator(),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CircleAvatar(
                backgroundColor: AppColors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  color: AppColors.dark,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.dark.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    doctor.hospitalName,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.hospitalAddress,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.grey,
                      height: 1.4,
                    ),
                  ),
                  if (doctor.formattedDistance != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Iconsax.location,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          doctor.formattedDistance!,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _openDirections,
                          icon: const Icon(Iconsax.routing, size: 18),
                          label: Text(
                            'Get Directions',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _callHospital,
                          icon: const Icon(Iconsax.call, size: 18),
                          label: Text(
                            'Call Hospital',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
