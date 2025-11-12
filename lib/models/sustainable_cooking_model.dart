class Recipe {
  final String name;
  final List<String> ingredients;
  final List<String> instructions;
  final String servingSize;
  final String preparationTime;
  final List<String> sustainableMethods;

  Recipe({
    required this.name,
    required this.ingredients,
    required this.instructions,
    required this.servingSize,
    required this.preparationTime,
    required this.sustainableMethods,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      name: json['name'] as String? ?? 'Unknown Recipe',
      ingredients: List<String>.from(json['ingredients'] ?? []),
      instructions: List<String>.from(json['instructions'] ?? []),
      servingSize: json['servingSize'] as String? ?? 'N/A',
      preparationTime: json['preparationTime'] as String? ?? 'N/A',
      sustainableMethods: List<String>.from(json['sustainableMethods'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'ingredients': ingredients,
      'instructions': instructions,
      'servingSize': servingSize,
      'preparationTime': preparationTime,
      'sustainableMethods': sustainableMethods,
    };
  }
}

class CookingTip {
  final String title;
  final String description;

  CookingTip({
    required this.title,
    required this.description,
  });

  // Add the fromJson method
  factory CookingTip.fromJson(Map<String, dynamic> json) {
    return CookingTip(
      title: json['title'] as String,
      description: json['description'] as String,
    );
  }
}

class EducationalVideo {
  final String title;
  final String description;
  final String videoUrl;

  EducationalVideo({
    required this.title,
    required this.description,
    required this.videoUrl,
  });

  factory EducationalVideo.fromJson(Map<String, dynamic> json) {
    return EducationalVideo(
      title: json['snippet']['title'] as String,
      description: json['snippet']['description'] as String,
      videoUrl: 'https://www.youtube.com/watch?v=${json['id']['videoId']}',
    );
  }
}
