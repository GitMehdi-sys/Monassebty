class PaginationMeta {
  final int total;
  final int page;
  final int pages;

  const PaginationMeta({
    this.total = 0,
    this.page = 1,
    this.pages = 1,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PaginationMeta();
    return PaginationMeta(
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pages: ((json['pages'] as num?)?.toInt() ?? 1).clamp(1, 100000),
    );
  }
}

class ListingItem {
  final String id;
  final String type; // 'service' or 'card'
  final String title;
  final String category;
  final String city;
  final num? price;
  final String? discount;
  final String? image;
  final double? rating;
  final int? reviewCount;
  final String refundPolicy;
  final String? address;
  final String? phone;
  final String? sourceUrl;
  final String? sourceName;
  final String? description;
  final String? confirmationNote;
  final String? checkedAt;
  final bool isLocalBeta;

  const ListingItem({
    required this.id,
    required this.type,
    required this.title,
    required this.category,
    required this.city,
    this.price,
    this.discount,
    this.image,
    this.rating,
    this.reviewCount,
    this.refundPolicy = 'Not specified',
    this.address,
    this.phone,
    this.sourceUrl,
    this.sourceName,
    this.description,
    this.confirmationNote,
    this.checkedAt,
    this.isLocalBeta = false,
  });

  bool get isCard => type == 'card' || category == 'Wedding Cards';

  factory ListingItem.fromJson(Map<String, dynamic> json) {
    return ListingItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      type: (json['type'] ?? 'service').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      price: json['price'] is num ? json['price'] as num : num.tryParse('${json['price']}'),
      discount: json['discount']?.toString(),
      image: json['image']?.toString(),
      rating: json['rating'] is num ? (json['rating'] as num).toDouble() : double.tryParse('${json['rating']}'),
      reviewCount: (json['reviewCount'] as num?)?.toInt(),
      refundPolicy: (json['refundPolicy'] ?? 'Not specified').toString(),
      address: json['address']?.toString(),
      phone: json['phone']?.toString(),
      sourceUrl: json['sourceUrl']?.toString(),
      sourceName: json['sourceName']?.toString(),
      description: json['description']?.toString(),
      confirmationNote: json['confirmationNote']?.toString(),
      checkedAt: json['checkedAt']?.toString(),
      isLocalBeta: json['isLocalBeta'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'category': category,
        'city': city,
        'price': price,
        'discount': discount,
        'image': image,
        'rating': rating,
        'reviewCount': reviewCount,
        'refundPolicy': refundPolicy,
        'address': address,
        'phone': phone,
        'sourceUrl': sourceUrl,
        'sourceName': sourceName,
        'description': description,
        'confirmationNote': confirmationNote,
        'checkedAt': checkedAt,
        'isLocalBeta': isLocalBeta,
      };
}

class PricingPackage {
  final String id;
  final String name;
  final num price;
  final String inclusions;

  const PricingPackage({
    required this.id,
    required this.name,
    required this.price,
    this.inclusions = '',
  });

  factory PricingPackage.fromJson(Map<String, dynamic> json) {
    return PricingPackage(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      price: (json['price'] as num?) ?? num.tryParse('${json['price']}') ?? 0,
      inclusions: (json['inclusions'] ?? '').toString(),
    );
  }
}

class ReviewItem {
  final String id;
  final String user;
  final int stars;
  final String comment;
  final String createdAt;

  const ReviewItem({
    required this.id,
    required this.user,
    required this.stars,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewItem.fromJson(Map<String, dynamic> json) {
    return ReviewItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      user: (json['user'] ?? 'Anonymous').toString(),
      stars: (json['stars'] as num?)?.toInt() ?? 5,
      comment: (json['comment'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class ServiceDetail {
  final String id;
  final String name;
  final String category;
  final String vendorName;
  final String vendorId;
  final String vendorPhone;
  final String priceRange;
  final String description;
  final List<String> additionalInfo;
  final List<String> photos;
  final num discount;
  final String? discountExpiry;
  final String workingHours;
  final List<String> workingDays;
  final List<PricingPackage> pricingPackages;
  final Map<String, dynamic> details;
  final String city;
  final double avgRating;
  final int reviewCount;
  final List<ReviewItem> reviews;
  final bool isRental;
  final String locationMap;

  const ServiceDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.vendorName,
    required this.vendorId,
    required this.vendorPhone,
    required this.priceRange,
    required this.description,
    required this.additionalInfo,
    required this.photos,
    required this.discount,
    this.discountExpiry,
    required this.workingHours,
    required this.workingDays,
    required this.pricingPackages,
    required this.details,
    required this.city,
    required this.avgRating,
    required this.reviewCount,
    required this.reviews,
    required this.isRental,
    required this.locationMap,
  });

  factory ServiceDetail.fromJson(Map<String, dynamic> json) {
    final rawInfo = json['additionalInfo'];
    final infoList = <String>[];
    if (rawInfo is List) {
      infoList.addAll(rawInfo.map((e) => e.toString()));
    } else if (rawInfo is String && rawInfo.trim().isNotEmpty) {
      infoList.add(rawInfo);
    }

    final availability = json['availability'] is Map
        ? Map<String, dynamic>.from(json['availability'] as Map)
        : <String, dynamic>{};

    return ServiceDetail(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      vendorName: (json['vendorName'] ?? 'Vendor').toString(),
      vendorId: (json['vendorId'] ?? '').toString(),
      vendorPhone: (json['vendorPhone'] ?? '').toString(),
      priceRange: (json['priceRange'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      additionalInfo: infoList,
      photos: (json['photos'] as List?)?.map((e) => e.toString()).toList() ?? [],
      discount: (json['discount'] as num?) ?? 0,
      discountExpiry: json['discountExpiry']?.toString(),
      workingHours: (availability['working_hours'] ?? '').toString(),
      workingDays: (availability['working_days'] as List?)?.map((e) => e.toString()).toList() ?? [],
      pricingPackages: (json['pricingPackages'] as List?)
              ?.map((e) => PricingPackage.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      details: json['details'] is Map
          ? Map<String, dynamic>.from(json['details'] as Map)
          : {},
      city: (json['city'] ?? '').toString(),
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      reviews: (json['reviews'] as List?)
              ?.map((e) => ReviewItem.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      isRental: json['isRental'] == true,
      locationMap: (json['location_map'] ?? '').toString(),
    );
  }
}

class CardDetail {
  final String id;
  final String name;
  final String vendorName;
  final String vendorId;
  final String vendorPhone;
  final num pricePerCard;
  final int quantityAvailable;
  final String frontImage;
  final String description;
  final String type;
  final List<String> format;
  final String designTime;
  final Map<String, dynamic> settings;
  final List<String> gallery;
  final String dimensions;
  final String city;
  final double avgRating;
  final int reviewCount;
  final List<ReviewItem> reviews;

  const CardDetail({
    required this.id,
    required this.name,
    required this.vendorName,
    required this.vendorId,
    required this.vendorPhone,
    required this.pricePerCard,
    required this.quantityAvailable,
    required this.frontImage,
    required this.description,
    required this.type,
    required this.format,
    required this.designTime,
    required this.settings,
    required this.gallery,
    required this.dimensions,
    required this.city,
    required this.avgRating,
    required this.reviewCount,
    required this.reviews,
  });

  bool get isEditable => type == 'editable' || type == 'simple';

  factory CardDetail.fromJson(Map<String, dynamic> json) {
    return CardDetail(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? 'Wedding Card').toString(),
      vendorName: (json['vendorName'] ?? 'Vendor').toString(),
      vendorId: (json['vendorId'] ?? '').toString(),
      vendorPhone: (json['vendorPhone'] ?? '').toString(),
      pricePerCard: (json['pricePerCard'] as num?) ?? 0,
      quantityAvailable: (json['quantityAvailable'] as num?)?.toInt() ?? 0,
      frontImage: (json['frontImage'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      type: (json['type'] ?? 'static').toString(),
      format: (json['format'] as List?)?.map((e) => e.toString()).toList() ?? [],
      designTime: (json['designTime'] ?? '').toString(),
      settings: json['settings'] is Map
          ? Map<String, dynamic>.from(json['settings'] as Map)
          : {},
      gallery: (json['gallery'] as List?)?.map((e) => e.toString()).toList() ?? [],
      dimensions: (json['dimensions'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      reviews: (json['reviews'] as List?)
              ?.map((e) => ReviewItem.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
    );
  }
}

class FilterOptions {
  final List<String> cities;
  final List<String> categories;
  final List<String> refundPolicies;

  const FilterOptions({
    this.cities = const [],
    this.categories = const [],
    this.refundPolicies = const [],
  });

  factory FilterOptions.fromJson(Map<String, dynamic> json) {
    return FilterOptions(
      cities: (json['cities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      categories: (json['categories'] as List?)?.map((e) => e.toString()).toList() ?? [],
      refundPolicies: (json['refundPolicies'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class TrendingItem {
  final String id;
  final String name;
  final String category;
  final String type;

  const TrendingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.type,
  });

  factory TrendingItem.fromJson(Map<String, dynamic> json) {
    return TrendingItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['title'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      type: (json['type'] ?? 'service').toString(),
    );
  }
}
