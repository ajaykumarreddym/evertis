class RecyclingWasteInfoModel {
  final String slogan;
  final List<String> benefits;
  final List<String> negatives;
  final List<String> methods;
  final List<String> uses;
  // final Map<String, String> statistics;

  RecyclingWasteInfoModel({
    required this.slogan,
    required this.benefits,
    required this.negatives,
    required this.methods,
    required this.uses,
    // required this.statistics,
  });

  factory RecyclingWasteInfoModel.fromJson(Map<String, dynamic> json) {
    return RecyclingWasteInfoModel(
      slogan: json['slogan'] ?? '',
      benefits: List<String>.from(json['benefits'] ?? []),
      negatives: List<String>.from(json['negatives'] ?? []),
      methods: List<String>.from(json['methods'] ?? []),
      uses: List<String>.from(json['uses'] ?? []),
      // statistics: _parseStatistics(json['statistics']),
    );
  }

  // static Map<String, String> _parseStatistics(dynamic statisticsData) {
  //   if (statisticsData is Map<String, dynamic>) {
  //     return statisticsData
  //         .map((key, value) => MapEntry(key, value.toString()));
  //   } else if (statisticsData is String) {
  //     // If statistics is a single string, create a map with a generic key
  //     return {'General': statisticsData};
  //   }
  //   return {}; // Return an empty map if statistics data is invalid
  // }
}
