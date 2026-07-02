enum ConsultationOptionType { video, clinic, chat }

class ConsultationOption {
  const ConsultationOption({
    required this.type,
    required this.price,
    required this.durationLabel,
  });

  final ConsultationOptionType type;
  final double price;
  final String durationLabel;

  String get label {
    switch (type) {
      case ConsultationOptionType.video:
        return 'Video Call';
      case ConsultationOptionType.clinic:
        return 'Clinic Visit';
      case ConsultationOptionType.chat:
        return 'Chat';
    }
  }
}
