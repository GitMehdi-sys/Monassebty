class UserStats {
  final int estimations;
  final num totalEstimationCost;
  final int bookings;
  final int pendingBookings;
  final int confirmedBookings;
  final int completedBookings;
  final int upcomingEvents;
  final int reviews;
  final double avgRating;

  const UserStats({
    this.estimations = 0,
    this.totalEstimationCost = 0,
    this.bookings = 0,
    this.pendingBookings = 0,
    this.confirmedBookings = 0,
    this.completedBookings = 0,
    this.upcomingEvents = 0,
    this.reviews = 0,
    this.avgRating = 0,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      estimations: (json['estimations'] as num?)?.toInt() ?? 0,
      totalEstimationCost: (json['totalEstimationCost'] as num?) ?? 0,
      bookings: (json['bookings'] as num?)?.toInt() ?? 0,
      pendingBookings: (json['pendingBookings'] as num?)?.toInt() ?? 0,
      confirmedBookings: (json['confirmedBookings'] as num?)?.toInt() ?? 0,
      completedBookings: (json['completedBookings'] as num?)?.toInt() ?? 0,
      upcomingEvents: (json['upcomingEvents'] as num?)?.toInt() ?? 0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0,
    );
  }
}

class EstimationServiceItem {
  final String serviceId;
  final String name;
  final String priceRange;
  final String packageId;
  final String packageName;
  final num packagePrice;
  final int quantity;

  const EstimationServiceItem({
    required this.serviceId,
    required this.name,
    required this.priceRange,
    required this.packageId,
    required this.packageName,
    required this.packagePrice,
    required this.quantity,
  });

  num get subtotal => packagePrice * quantity;

  factory EstimationServiceItem.fromJson(Map<String, dynamic> json) {
    return EstimationServiceItem(
      serviceId: (json['service_id'] ?? '').toString(),
      name: (json['name'] ?? 'Service').toString(),
      priceRange: (json['price_range'] ?? '').toString(),
      packageId: (json['package_id'] ?? '').toString(),
      packageName: (json['package_name'] ?? 'Package').toString(),
      packagePrice: (json['package_price'] as num?) ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

class EstimationCardItem {
  final String cardId;
  final String name;
  final num pricePerCard;
  final int quantity;

  const EstimationCardItem({
    required this.cardId,
    required this.name,
    required this.pricePerCard,
    required this.quantity,
  });

  num get subtotal => pricePerCard * quantity;

  factory EstimationCardItem.fromJson(Map<String, dynamic> json) {
    return EstimationCardItem(
      cardId: (json['card_id'] ?? '').toString(),
      name: (json['name'] ?? 'Wedding Card').toString(),
      pricePerCard: (json['price_per_card'] as num?) ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

class EstimationModel {
  final String estimationId;
  final List<EstimationServiceItem> services;
  final List<EstimationCardItem> cards;
  final num totalCost;
  final String status;
  final String createdAt;

  const EstimationModel({
    required this.estimationId,
    required this.services,
    required this.cards,
    required this.totalCost,
    required this.status,
    required this.createdAt,
  });

  factory EstimationModel.fromJson(Map<String, dynamic> json) {
    return EstimationModel(
      estimationId: (json['estimation_id'] ?? json['_id'] ?? '').toString(),
      services: (json['services'] as List?)
              ?.map((e) => EstimationServiceItem.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      cards: (json['cards'] as List?)
              ?.map((e) => EstimationCardItem.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      totalCost: (json['total_cost'] as num?) ?? 0,
      status: (json['status'] ?? 'active').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }
}

class BookingModel {
  final String bookingId;
  final String serviceId;
  final String name;
  final String status;
  final String date;
  final String vendorId;
  final String vendorPhone;
  final String userName;
  final String userPhone;
  final String vendorName;
  final num price;
  final int quantity;
  final String? completedAt;

  const BookingModel({
    required this.bookingId,
    required this.serviceId,
    required this.name,
    required this.status,
    required this.date,
    this.vendorId = '',
    this.vendorPhone = '',
    this.userName = '',
    this.userPhone = '',
    this.vendorName = '',
    required this.price,
    this.quantity = 1,
    this.completedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: (json['booking_id'] ?? json['_id'] ?? '').toString(),
      serviceId: (json['service_id'] ?? '').toString(),
      name: (json['name'] ?? json['service_name'] ?? 'Booking').toString(),
      status: (json['status'] ?? 'pending').toString(),
      date: (json['date'] ?? json['date_time'] ?? '').toString(),
      vendorId: (json['vendor_id'] ?? '').toString(),
      vendorPhone: (json['vendor_phone'] ?? '').toString(),
      userName: (json['user_name'] ?? '').toString(),
      userPhone: (json['user_phone'] ?? '').toString(),
      vendorName: (json['vendor_name'] ?? '').toString(),
      price: (json['price'] as num?) ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      completedAt: json['completed_at']?.toString(),
    );
  }
}

class UserReviewEntry {
  final String bookingId;
  final String serviceId;
  final String name;
  final String date;
  final String? completedAt;
  final String? eventDate;
  final Map<String, dynamic>? review;

  const UserReviewEntry({
    required this.bookingId,
    required this.serviceId,
    required this.name,
    required this.date,
    this.completedAt,
    this.eventDate,
    this.review,
  });

  bool get hasReview => review != null;

  factory UserReviewEntry.fromJson(Map<String, dynamic> json) {
    return UserReviewEntry(
      bookingId: (json['booking_id'] ?? '').toString(),
      serviceId: (json['service_id'] ?? '').toString(),
      name: (json['name'] ?? 'Service').toString(),
      date: (json['date'] ?? '').toString(),
      completedAt: json['completed_at']?.toString(),
      eventDate: json['event_date']?.toString(),
      review: json['review'] is Map ? Map<String, dynamic>.from(json['review'] as Map) : null,
    );
  }
}

class VendorStats {
  final int totalServices;
  final int publishedServices;
  final int pendingServices;
  final int rejectedServices;
  final int totalCards;
  final int publishedCards;
  final int pendingCards;
  final int rejectedCards;
  final int totalBookings;
  final int pendingBookings;
  final int confirmedBookings;
  final int completedBookings;
  final int canceledBookings;
  final num earnings;

  const VendorStats({
    this.totalServices = 0,
    this.publishedServices = 0,
    this.pendingServices = 0,
    this.rejectedServices = 0,
    this.totalCards = 0,
    this.publishedCards = 0,
    this.pendingCards = 0,
    this.rejectedCards = 0,
    this.totalBookings = 0,
    this.pendingBookings = 0,
    this.confirmedBookings = 0,
    this.completedBookings = 0,
    this.canceledBookings = 0,
    this.earnings = 0,
  });

  factory VendorStats.fromJson(Map<String, dynamic> json) {
    final s = json['services'] is Map ? json['services'] as Map : const {};
    final c = json['cards'] is Map ? json['cards'] as Map : const {};
    final b = json['bookings'] is Map ? json['bookings'] as Map : const {};
    return VendorStats(
      totalServices: (s['total'] as num?)?.toInt() ?? 0,
      publishedServices: (s['published'] as num?)?.toInt() ?? 0,
      pendingServices: (s['pending'] as num?)?.toInt() ?? 0,
      rejectedServices: (s['rejected'] as num?)?.toInt() ?? 0,
      totalCards: (c['total'] as num?)?.toInt() ?? 0,
      publishedCards: (c['published'] as num?)?.toInt() ?? 0,
      pendingCards: (c['pending'] as num?)?.toInt() ?? 0,
      rejectedCards: (c['rejected'] as num?)?.toInt() ?? 0,
      totalBookings: (b['total'] as num?)?.toInt() ?? 0,
      pendingBookings: (b['pending'] as num?)?.toInt() ?? 0,
      confirmedBookings: (b['confirmed'] as num?)?.toInt() ?? 0,
      completedBookings: (b['completed'] as num?)?.toInt() ?? 0,
      canceledBookings: (b['canceled'] as num?)?.toInt() ?? 0,
      earnings: (json['earnings'] as num?) ?? 0,
    );
  }
}

class AdminStats {
  final int totalServices;
  final int publishedServices;
  final int pendingServices;
  final int totalCards;
  final int publishedCards;
  final int pendingCards;
  final int totalBookings;
  final int confirmedBookings;
  final int totalUsers;
  final int totalVendors;
  final int pendingVendorRequests;
  final int totalEstimations;
  final int pendingActions;

  const AdminStats({
    this.totalServices = 0,
    this.publishedServices = 0,
    this.pendingServices = 0,
    this.totalCards = 0,
    this.publishedCards = 0,
    this.pendingCards = 0,
    this.totalBookings = 0,
    this.confirmedBookings = 0,
    this.totalUsers = 0,
    this.totalVendors = 0,
    this.pendingVendorRequests = 0,
    this.totalEstimations = 0,
    this.pendingActions = 0,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalServices: (json['totalServices'] as num?)?.toInt() ?? 0,
      publishedServices: (json['publishedServices'] as num?)?.toInt() ?? 0,
      pendingServices: (json['pendingServices'] as num?)?.toInt() ?? 0,
      totalCards: (json['totalCards'] as num?)?.toInt() ?? 0,
      publishedCards: (json['publishedCards'] as num?)?.toInt() ?? 0,
      pendingCards: (json['pendingCards'] as num?)?.toInt() ?? 0,
      totalBookings: (json['totalBookings'] as num?)?.toInt() ?? 0,
      confirmedBookings: (json['confirmedBookings'] as num?)?.toInt() ?? 0,
      totalUsers: (json['totalUsers'] as num?)?.toInt() ?? 0,
      totalVendors: (json['totalVendors'] as num?)?.toInt() ?? 0,
      pendingVendorRequests: (json['pendingVendorRequests'] as num?)?.toInt() ?? 0,
      totalEstimations: (json['totalEstimations'] as num?)?.toInt() ?? 0,
      pendingActions: (json['pendingActions'] as num?)?.toInt() ?? 0,
    );
  }
}
