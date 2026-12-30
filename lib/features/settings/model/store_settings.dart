/// What andina changes in "Configuración" of the panel.
class StoreSettings {
  const StoreSettings({
    required this.deliveryCost,
    required this.whatsApp,
    required this.terms,
    required this.privacy,
    required this.isTestPayment,
  });

  factory StoreSettings.fromJson(Map<String, dynamic> json) => StoreSettings(
    deliveryCost: (json['deliveryCost'] as num).toDouble(),
    whatsApp: json['whatsapp'] as String,
    terms: json['terms'] as String,
    privacy: json['privacy'] as String,
    isTestPayment: json['payment'] != 'payphone',
  );

  final double deliveryCost;

  /// With its country code. Empty until andina adds it.
  final String whatsApp;
  final String terms;
  final String privacy;

  /// True until andina's Payphone keys are in the API.
  final bool isTestPayment;
}
