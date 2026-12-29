class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.street = '',
    this.city = '',
    this.orderAlerts = true,
    this.offerAlerts = false,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String? ?? '',
    street: json['street'] as String? ?? '',
    city: json['city'] as String? ?? '',
    orderAlerts: json['notifyOrders'] as bool? ?? true,
    offerAlerts: json['notifyOffers'] as bool? ?? false,
  );

  final String id;
  final String name;
  final String email;
  final String phone;
  final String street;
  final String city;

  /// Push notifications about order status changes.
  final bool orderAlerts;

  /// Push notifications about special offers.
  final bool offerAlerts;

  bool get hasAddress => street.isNotEmpty && city.isNotEmpty;

  String get firstName => name.split(' ').first;

  String get initials {
    final words = name.split(' ').where((w) => w.isNotEmpty).take(2);
    return words.map((w) => w[0].toUpperCase()).join();
  }

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? street,
    String? city,
    bool? orderAlerts,
    bool? offerAlerts,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      street: street ?? this.street,
      city: city ?? this.city,
      orderAlerts: orderAlerts ?? this.orderAlerts,
      offerAlerts: offerAlerts ?? this.offerAlerts,
    );
  }
}
