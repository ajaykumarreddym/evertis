class NgoModel {
  String name;
  String avatar;
  List<String> collectedWasteType;
  String? websiteUrl;
  String email;
  String mobile;
  String briefInfo;
  String location;
  double? latitude;
  double? longitude;

  NgoModel({
    required this.name,
    required this.avatar,
    required this.collectedWasteType,
    this.websiteUrl,
    required this.email,
    required this.mobile,
    required this.briefInfo,
    required this.location,
    this.latitude,
    this.longitude,
  });

  factory NgoModel.fromMap(Map<String, dynamic> map) {
    return NgoModel(
      name: map['name'],
      avatar: map['avatar'],
      collectedWasteType: List<String>.from(map['collectedWasteType']),
      websiteUrl: map['websiteUrl'],
      email: map['email'],
      mobile: map['mobile'],
      briefInfo: map['briefInfo'],
      location: map['location'],
      latitude: map['latitude'],
      longitude: map['longitude'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'avatar': avatar,
      'collectedWasteType': collectedWasteType,
      'websiteUrl': websiteUrl,
      'email': email,
      'mobile': mobile,
      'briefInfo': briefInfo,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
