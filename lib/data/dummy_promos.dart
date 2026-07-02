import '../models/promo.dart';
import '../theme/app_colors.dart';

class DummyPromos {
  DummyPromos._();

  static const List<Promo> promos = [
    Promo(
      id: '1',
      title: 'Consult Top\nDoctors',
      subtitle: 'Anytime, Anywhere',
      ctaLabel: 'Book Now',
      gradientStart: AppColors.primary,
      gradientEnd: AppColors.secondary,
    ),
    Promo(
      id: '2',
      title: 'Lab Tests\nat Home',
      subtitle: 'Sample collection at your doorstep',
      ctaLabel: 'Book Test',
      gradientStart: AppColors.dark,
      gradientEnd: AppColors.primary,
    ),
    Promo(
      id: '3',
      title: 'Free Health\nCheckup',
      subtitle: 'This week only — limited slots',
      ctaLabel: 'Claim Offer',
      gradientStart: AppColors.primary,
      gradientEnd: AppColors.green,
    ),
    Promo(
      id: '4',
      title: '24/7 Online\nConsultation',
      subtitle: 'Talk to specialists anytime',
      ctaLabel: 'Start Now',
      gradientStart: AppColors.primary,
      gradientEnd: AppColors.lightBlue,
    ),
  ];
}
