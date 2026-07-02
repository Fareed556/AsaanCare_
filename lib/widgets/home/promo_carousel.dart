import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/dummy_promos.dart';
import '../../models/promo.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_feedback.dart';
import '../../utils/route_visibility.dart';
import '../common/app_network_image.dart';

class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final _pageController = PageController();
  Timer? _autoTimer;
  int _currentIndex = 0;
  bool? _lastVisible;

  @override
  void didUpdateWidget(PromoCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _lastVisible = null;
      _updateAutoScroll();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAutoScroll();
  }

  void _updateAutoScroll() {
    if (!mounted) return;
    final visible = RouteVisibilityScope.of(context) && widget.isActive;
    if (_lastVisible == visible) return;
    _lastVisible = visible;
    if (visible) {
      _startAutoScroll();
    } else {
      _autoTimer?.cancel();
      _autoTimer = null;
    }
  }

  void _startAutoScroll() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      if (!RouteVisibilityScope.of(context) || !widget.isActive) return;
      final current = _pageController.page?.round() ?? _currentIndex;
      final next = (current + 1) % DummyPromos.promos.length;
      _goToPage(next);
    });
  }

  void _goToPage(int index) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
    );
  }

  void _onPageChanged(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final promos = DummyPromos.promos;

    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _pageController,
            itemCount: promos.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              return RepaintBoundary(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _PromoCard(promo: promos[index]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(promos.length, (index) {
            final active = index == _currentIndex;
            return GestureDetector(
              onTap: () => _goToPage(index),
              behavior: HitTestBehavior.deferToChild,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 18 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.promo});

  final Promo promo;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          showComingSoonSnackBar(context, feature: promo.title);
        },
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 160,
          child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [promo.gradientStart, promo.gradientEnd],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      promo.title,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white,
                        height: 1.15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      promo.subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.white.withValues(alpha: 0.9),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: promo.gradientStart,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: () {
                          showComingSoonSnackBar(context, feature: promo.title);
                        },
                        child: Text(
                          promo.ctaLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (promo.imageAsset != null)
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(20),
                  ),
                  child: AppNetworkImage(
                    imageUrl: promo.imageAsset!,
                    height: 160,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else if (promo.imageUrl != null)
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(20),
                  ),
                  child: AppNetworkImage(
                    imageUrl: promo.imageUrl!,
                    height: 160,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
          ],
        ),
          ),
        ),
      ),
    );
  }
}
