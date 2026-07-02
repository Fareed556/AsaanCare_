import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../data/dummy_doctors.dart';
import '../../models/doctor.dart';
import '../../routes/app_routes.dart';
import '../../services/location_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_feedback.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/filter_chip_bar.dart';
import '../../widgets/common/scale_tap.dart';
import '../../widgets/common/shimmer_placeholder.dart';
import '../../widgets/doctors/doctor_list_card.dart';

class FindDoctorsScreen extends StatefulWidget {
  const FindDoctorsScreen({super.key});

  @override
  State<FindDoctorsScreen> createState() => _FindDoctorsScreenState();
}

class _FindDoctorsScreenState extends State<FindDoctorsScreen> {
  String _selectedSpecialty = 'All';
  String _searchQuery = '';
  String _cityDisplay = LocationService.fallbackCity;
  bool _gpsEnabled = false;
  bool _showLocationHint = false;
  bool _loadingLocation = true;

  List<String> get _chips => ['All', ...DoctorsData.specialties];

  List<Doctor> _buildFilteredDoctors() {
    final query = _searchQuery.trim().toLowerCase();
    return DoctorsData.doctors.where((doctor) {
      final matchesSpecialty =
          _selectedSpecialty == 'All' || doctor.specialty == _selectedSpecialty;
      final matchesSearch = query.isEmpty ||
          doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(query);
      return matchesSpecialty && matchesSearch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final result = await LocationService.instance.detectNearestCity();
    if (!mounted) return;
    setState(() {
      _cityDisplay = result.cityName;
      _gpsEnabled = result.isGpsEnabled;
      _showLocationHint = !result.isGpsEnabled && !result.isManual;
      _loadingLocation = false;
    });
  }

  void _selectSpecialty(String specialty) {
    if (kDebugMode) {
      debugPrint('FindDoctors: selected specialty = $specialty');
    }
    setState(() => _selectedSpecialty = specialty);
  }

  void _openCityPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        var detectingGps = false;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> useGps() async {
              setSheetState(() => detectingGps = true);
              final result =
                  await LocationService.instance.useCurrentLocation();
              if (!mounted) return;
              setState(() {
                _cityDisplay = result.cityName;
                _gpsEnabled = result.isGpsEnabled;
                _showLocationHint = !result.isGpsEnabled && !result.isManual;
                _loadingLocation = false;
              });
              if (sheetContext.mounted) Navigator.pop(sheetContext);
            }

            void selectCity(String cityName) {
              LocationService.instance.setManualCity(cityName);
              setState(() {
                _cityDisplay = '$cityName, Pakistan';
                _gpsEnabled = false;
                _showLocationHint = false;
                _loadingLocation = false;
              });
              Navigator.pop(sheetContext);
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.lightBlue,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Location',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: detectingGps ? null : useGps,
                      icon: detectingGps
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : const Icon(Iconsax.gps, size: 20),
                      label: Text(
                        detectingGps
                            ? 'Detecting location...'
                            : 'Use Current Location',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Or choose a city manually',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...LocationService.pakistanCities.map((city) {
                    final selected = _cityDisplay.startsWith(city.name);
                    return SizedBox(
                      width: double.infinity,
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        leading: Icon(
                          Iconsax.location,
                          size: 20,
                          color: selected ? AppColors.primary : AppColors.grey,
                        ),
                        title: Text(
                          '${city.name}, Pakistan',
                          style: GoogleFonts.poppins(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color:
                                selected ? AppColors.primary : AppColors.dark,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(Icons.check_rounded,
                                color: AppColors.primary)
                            : null,
                        onTap: () => selectCity(city.name),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openDoctorProfile(Doctor doctor) {
    Navigator.pushNamed(
      context,
      AppRoutes.doctorProfile,
      arguments: doctor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctors = _buildFilteredDoctors();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.dark,
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          'Find Doctors',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => showComingSoonSnackBar(
              context,
              feature: 'Doctor filters',
            ),
            icon: const Icon(Iconsax.setting_4, color: AppColors.primary),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: AppSearchBar(
              hintText: 'Search doctors, specialty, hospital...',
              showClearButton: true,
              onDebouncedChanged: (value) =>
                  setState(() => _searchQuery = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ScaleTap(
              onTap: _openCityPicker,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Iconsax.location, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Location',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                        if (_loadingLocation)
                          const ShimmerPlaceholder(
                            width: 140,
                            height: 18,
                            borderRadius: BorderRadius.all(Radius.circular(6)),
                          )
                        else
                          Text(
                            _cityDisplay,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.dark,
                            ),
                          ),
                        if (_showLocationHint)
                          Text(
                            'Tap to pick city · enable location in settings',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.primary,
                            ),
                          ),
                        if (_gpsEnabled)
                          Text(
                            'Detected via GPS',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.green,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Iconsax.arrow_down_1, size: 16, color: AppColors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilterChipBar(
            chips: _chips,
            selected: _selectedSpecialty,
            onSelected: _selectSpecialty,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.03),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: doctors.isEmpty
                  ? Center(
                      key: ValueKey<String>('empty-$_selectedSpecialty'),
                      child: Text(
                        'No doctors found for $_selectedSpecialty',
                        style: GoogleFonts.poppins(color: AppColors.grey),
                      ),
                    )
                  : ListView.builder(
                      key: ValueKey<String>(
                        'list-$_selectedSpecialty-$_searchQuery',
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: doctors.length,
                      itemBuilder: (context, index) {
                        final doctor = doctors[index];
                        return StaggeredEntrance(
                          index: index,
                          child: DoctorListCard(
                            doctor: doctor,
                            onFavoriteToggle: () {
                              setState(() {
                                DoctorsData.toggleFavorite(doctor.id);
                              });
                            },
                            onTap: () => _openDoctorProfile(doctor),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
