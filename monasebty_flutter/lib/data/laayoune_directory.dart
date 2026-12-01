import '../models/listing_model.dart';

class InspirationAsset {
  final String assetPath;
  final String credit;
  final String sourceUrl;

  const InspirationAsset({
    required this.assetPath,
    required this.credit,
    required this.sourceUrl,
  });
}

class LaayouneDirectory {
  static const String betaCity = 'Laayoune';
  static const List<String> betaCategories = [
    'Wedding Venues',
    'Catering',
    'Photographers',
  ];

  static const Map<String, InspirationAsset> weddingInspiration = {
    'laayoune-taj-el-aarouss': InspirationAsset(
      assetPath: 'assets/images/moroccan-wedding-venue.jpg',
      sourceUrl: 'https://bernadetakupiec.co.uk/wedding-at-palais-namaskar/',
      credit: 'Bernadeta Kupiec Photography · Palais Namaskar, Marrakech',
    ),
    'laayoune-machawi-dajaj': InspirationAsset(
      assetPath: 'assets/images/moroccan-wedding-table.jpg',
      sourceUrl: 'https://www.victoriakait.com/blog/destination-morocco-wedding',
      credit: 'Victoria Kait Photography · Palais Namaskar, Marrakech',
    ),
    'laayoune-photo-chabab': InspirationAsset(
      assetPath: 'assets/images/moroccan-wedding.jpg',
      sourceUrl:
          'https://www.la-perle-events.com/en/portfolio/a-timeless-multicultural-wedding-at-palais-namaskar-marrakech',
      credit: 'La Perle Events · Lola & Zaid, Palais Namaskar, Marrakech',
    ),
    'laayoune-afrah': InspirationAsset(
      assetPath: 'assets/images/moroccan-wedding-buffet.jpg',
      sourceUrl: 'https://www.darjl.com/moroccan-weddings-morocco/',
      credit: 'Dar JL · Wedding brunch, Marrakech',
    ),
    'laayoune-diafa': InspirationAsset(
      assetPath: 'assets/images/moroccan-wedding-desserts.jpg',
      sourceUrl: 'https://www.maevmaroc.com/traiteurs.html',
      credit: 'Maev Maroc · Wedding catering, Marrakech',
    ),
    'laayoune-video-asila': InspirationAsset(
      assetPath: 'assets/images/moroccan-wedding-portrait.jpg',
      sourceUrl:
          'https://www.la-perle-events.com/en/portfolio/a-magical-moroccan-destination-wedding-jennifer-and-michael-at-palais',
      credit: 'La Perle Events · Jennifer & Michael, Palais Namaskar, Marrakech',
    ),
  };

  static const List<ListingItem> vendors = [
    ListingItem(
      id: 'laayoune-taj-el-aarouss',
      type: 'service',
      title: 'Salle Taj El Aarouss',
      category: 'Wedding Venues',
      city: betaCity,
      address: 'N°119, Bloc G, Madinat El Wahda, Laayoune',
      phone: null,
      sourceUrl: 'https://www.charika.ma/societe-salle-taj-el-aarouss-1238004',
      sourceName: 'Charika business directory',
      description:
          'The public business record lists wedding and celebration organisation, with and without catering.',
      confirmationNote:
          'Contact details, reception capacity, current packages and availability have not been confirmed with the business.',
      refundPolicy: 'Not published',
      checkedAt: '2026-11-05',
      isLocalBeta: true,
    ),
    ListingItem(
      id: 'laayoune-machawi-dajaj',
      type: 'service',
      title: 'Machawi Dajaj',
      category: 'Catering',
      city: betaCity,
      address: '593, lotissement El Amal 1, Laayoune 70000',
      phone: '+212699794527',
      sourceUrl: 'https://www.kerix.net/fr/annuaire-entreprise/machawi-dajaj',
      sourceName: 'Kerix business directory',
      description:
          'Publicly listed for occasion catering, event equipment rental and party-room rental.',
      confirmationNote:
          'Confirm whether the business can cater for your wedding date, guest count and menu.',
      refundPolicy: 'Not published',
      checkedAt: '2026-11-05',
      isLocalBeta: true,
    ),
    ListingItem(
      id: 'laayoune-afrah',
      type: 'service',
      title: 'Traiteur Laayoune Afrah',
      category: 'Catering',
      city: betaCity,
      address: null,
      phone: '+212528893207',
      sourceUrl: 'https://www.annuaire-gratuit.ma/traiteur/_laayoune',
      sourceName: 'Annuaire Gratuit du Maroc',
      description: 'A catering business listed in the Laayoune professional directory.',
      confirmationNote:
          'The directory does not publish a street address, menus or prices. Confirm the location and wedding services directly.',
      refundPolicy: 'Not published',
      checkedAt: '2026-11-05',
      isLocalBeta: true,
    ),
    ListingItem(
      id: 'laayoune-diafa',
      type: 'service',
      title: 'Espace Laâyoune Diafa',
      category: 'Catering',
      city: betaCity,
      address: null,
      phone: '+212528890468',
      sourceUrl: 'https://www.annuaire-gratuit.ma/traiteur/_laayoune',
      sourceName: 'Annuaire Gratuit du Maroc',
      description: 'A Laayoune business listed under catering services.',
      confirmationNote:
          'Ask about wedding catering, service area, menu options and current contact details before planning a visit.',
      refundPolicy: 'Not published',
      checkedAt: '2026-11-05',
      isLocalBeta: true,
    ),
    ListingItem(
      id: 'laayoune-photo-chabab',
      type: 'service',
      title: 'Labo Photo Chabab',
      category: 'Photographers',
      city: betaCity,
      address: '46, avenue Jamal Eddine Al Afghani, Laayoune',
      phone: '+212667721112',
      sourceUrl: 'https://www.yelo.ma/category/services_de_photographie/city:Laayoune',
      sourceName: 'Yelo Morocco photography directory',
      description: 'A photography-services business listed in Laayoune.',
      confirmationNote:
          'Wedding coverage, recent portfolio, video services and delivery timelines need to be confirmed directly.',
      refundPolicy: 'Not published',
      checkedAt: '2026-11-05',
      isLocalBeta: true,
    ),
    ListingItem(
      id: 'laayoune-video-asila',
      type: 'service',
      title: 'Club Vidéo Asila',
      category: 'Photographers',
      city: betaCity,
      address: '99, rue Berrechid, Laayoune',
      phone: '+212528892728',
      sourceUrl: 'https://www.yelo.ma/category/services_de_photographie/city:Laayoune',
      sourceName: 'Yelo Morocco photography directory',
      description: 'A local business listed in the Laayoune photography-services directory.',
      confirmationNote:
          'Ask whether wedding photography and video coverage are available. No packages or rates have been published in our sources.',
      refundPolicy: 'Not published',
      checkedAt: '2026-11-05',
      isLocalBeta: true,
    ),
  ];

  static String fallbackImageForCategory(String category) {
    switch (category) {
      case 'Wedding Venues':
        return 'assets/images/moroccan-wedding-venue.jpg';
      case 'Catering':
        return 'assets/images/moroccan-wedding-table.jpg';
      case 'Photographers':
        return 'assets/images/moroccan-wedding.jpg';
      case 'Bridal Makeup':
        return 'assets/images/moroccan-preparations.jpg';
      case 'Henna Artists':
        return 'assets/images/marrakech-celebration.jpg';
      case 'Bridal Wear':
        return 'assets/images/moroccan-caftan-wedding.jpg';
      case 'Car Rental':
        return 'assets/images/marrakech-riad.jpg';
      case 'Wedding Cards':
        return 'assets/images/garden-wedding.jpg';
      default:
        return 'assets/images/moroccan-wedding-venue.jpg';
    }
  }

  static ListingItem? findVendor(String id) {
    for (final v in vendors) {
      if (v.id == id) return v;
    }
    return null;
  }

  static ({List<ListingItem> data, PaginationMeta pagination}) queryVendors({
    String category = 'all',
    String query = '',
    String sort = '',
    int page = 1,
    int limit = 12,
  }) {
    final q = query.trim().toLowerCase();
    final filtered = vendors.where((v) {
      if (category.isNotEmpty && category != 'all' && v.category != category) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay = '${v.title} ${v.category} ${v.description ?? ''}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    if (sort == 'name') {
      filtered.sort((a, b) => a.title.compareTo(b.title));
    }

    final total = filtered.length;
    final pages = (total / limit).ceil().clamp(1, 1000);
    final safePage = page.clamp(1, pages);
    final start = (safePage - 1) * limit;
    final end = (start + limit).clamp(0, total);
    return (
      data: filtered.sublist(start, end),
      pagination: PaginationMeta(total: total, page: safePage, pages: pages),
    );
  }
}
