class RecycleCentersModel {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final String address;
  final String openStatus;
  String phoneNumber;
  String website;
  List<String> photos;

  RecycleCentersModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewCount,
    required this.address,
    required this.openStatus,
    this.phoneNumber = '',
    this.website = '',
    this.photos = const [],
  });
}

class NearByRecycleCenters {
  final String name;
  final String address;
  final String openingHours;

  NearByRecycleCenters(
      {required this.name, required this.address, required this.openingHours});

  factory NearByRecycleCenters.fromJson(Map<String, dynamic> json) {
    return NearByRecycleCenters(
      name: json['name'] ?? '',
      address: json['vicinity'] ?? '',
      openingHours: json['opening_hours'] != null &&
              json['opening_hours']['open_now'] == true
          ? 'Open now'
          : 'Closed',
    );
  }
}
