class Retailer {
  const Retailer({
    required this.id,
    required this.name,
    required this.storeListUrl,
    required this.baseUrl,
    required this.padStoreId,
  });

  final String id;
  final String name;
  final String storeListUrl;
  final String baseUrl;
  final bool padStoreId;

  static const supported = <Retailer>[
    Retailer(
      id: 'canadiantire',
      name: 'Canadian Tire',
      storeListUrl: 'https://clearancecheck.ca/storelist.json',
      baseUrl: 'https://www.canadiantire.ca',
      padStoreId: true,
    ),
    Retailer(
      id: 'staples',
      name: 'Staples',
      storeListUrl: 'https://clearancecheck.ca/storelist_staples.json',
      baseUrl: 'https://www.staples.ca',
      padStoreId: false,
    ),
    Retailer(
      id: 'canadacomputers',
      name: 'Canada Computers',
      storeListUrl: 'https://clearancecheck.ca/storelist_canadacomputers.json',
      baseUrl: 'https://www.canadacomputers.com',
      padStoreId: false,
    ),
    Retailer(
      id: 'sephora',
      name: 'Sephora',
      storeListUrl: 'https://clearancecheck.ca/storelist_sephora.json',
      baseUrl: 'https://www.sephora.com',
      padStoreId: false,
    ),
    Retailer(
      id: 'homedepot',
      name: 'Home Depot',
      storeListUrl: 'https://clearancecheck.ca/storelist_homedepot.json',
      baseUrl: 'https://www.homedepot.ca',
      padStoreId: true,
    ),
    Retailer(
      id: 'sportchek',
      name: 'Sport Chek',
      storeListUrl: 'https://clearancecheck.ca/storelist_sportchek.json',
      baseUrl: 'https://www.sportchek.ca',
      padStoreId: true,
    ),
    Retailer(
      id: 'marks',
      name: "Mark's",
      storeListUrl: 'https://clearancecheck.ca/storelist_marks.json',
      baseUrl: 'https://www.marks.com',
      padStoreId: true,
    ),
    Retailer(
      id: 'princessauto',
      name: 'Princess Auto',
      storeListUrl: 'https://clearancecheck.ca/storelist_princessauto.json',
      baseUrl: 'https://www.princessauto.com',
      padStoreId: true,
    ),
  ];

  static Retailer byId(String id) {
    return supported.firstWhere(
      (retailer) => retailer.id == id,
      orElse: () => supported.first,
    );
  }
}
