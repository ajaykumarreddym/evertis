import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../constants/api_key.dart';
import '../models/sustainable_cooking_model.dart';

class SustainableCookingController extends GetxController {
  var recipes = <Recipe>[].obs;
  var cookingTips = <CookingTip>[].obs;
  var educationalVideos = <EducationalVideo>[].obs;
  var isLoading = false.obs;
  var error = ''.obs;
  var searchQuery = ''.obs;
  var selectedCategory = 'Recipes'.obs;
  var hasSearched = false.obs;

  var isLoadingRecipes = false.obs;
  var isLoadingTips = false.obs;
  var isLoadingVideos = false.obs;

  var isVideoPlaying = false.obs;
  late YoutubePlayerController youtubeController;

  ScrollController recipesScrollController = ScrollController();
  ScrollController tipsScrollController = ScrollController();
  ScrollController videosScrollController = ScrollController();

  final String geminiApiUrl =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=${GeminiApi.gemini_api_key}";

  // Debounce for search query
  Worker? _debounceWorker;
  final int _debounceTime = 500; // milliseconds

  @override
  void onInit() {
    super.onInit();
    _setupSearchDebounce();
  }

  void _setupSearchDebounce() {
    _debounceWorker = debounce(
      searchQuery,
      (_) => fetchAllData(searchQuery.value),
      time: Duration(milliseconds: _debounceTime),
    );
  }

  @override
  void onClose() {
    _debounceWorker?.dispose();
    super.onClose();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (category == 'Recipes' && recipesScrollController.hasClients) {
        recipesScrollController.jumpTo(0);
      } else if (category == 'Tips' && tipsScrollController.hasClients) {
        tipsScrollController.jumpTo(0);
      } else if (category == 'Videos' && videosScrollController.hasClients) {
        videosScrollController.jumpTo(0);
      } else if (category == 'Refresh') {}
    });
  }

  Future<void> fetchAllData(String query) async {
    hasSearched.value = true;
    isLoading.value = true;
    error.value = '';

    try {
      // Fetch data concurrently
      await Future.wait([
        fetchRecipes(query),
        fetchCookingTips(query),
        fetchEducationalVideos(query),
      ]);
    } catch (e) {
      error.value = "Error: $e";
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchRecipes(String ingredients) async {
    isLoadingRecipes.value = true;
    recipes.clear();

    final requestBody = {
      "contents": [
        {
          "parts": [
            {
              "text":
                  "Generate 2 sustainable recipes using the following ingredients: $ingredients. Each recipe should be structured as a JSON object with the following fields:\n\n1. 'name': the name of the recipe (string)\n2. 'ingredients': a list of strings, each representing an ingredient with its quantity (list of strings)\n3. 'instructions': a list of strings, each representing a step in the preparation process (list of strings)\n4. 'servingSize': the number of servings (string)\n5. 'preparationTime': the total preparation time (string)\n6. 'sustainableMethods': a list of strings, each representing a sustainable method used in the recipe (list of strings)\n\nPlease provide the response as a plain JSON array, ensuring that it is strictly formatted with all necessary commas between elements and no unnecessary line breaks or additional formatting such as ```json or ```."
            }
          ]
        }
      ]
    };

    try {
      final response = await http.post(
        Uri.parse(geminiApiUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final decodedJson = json.decode(response.body);

        if (decodedJson['candidates'] != null &&
            decodedJson['candidates'].isNotEmpty) {
          final candidate = decodedJson['candidates'][0];
          if (candidate['content'] != null &&
              candidate['content']['parts'] != null) {
            var generatedContent = candidate['content']['parts'][0]['text'];
            generatedContent = preProcessJsonString(generatedContent);
            List<dynamic> recipeList = json.decode(generatedContent);
            print(recipeList);
            List<Recipe> parsedRecipes =
                recipeList.map((json) => Recipe.fromJson(json)).toList();

            recipes.value = parsedRecipes;
          }
        } else {
          throw Exception('No recipes found in the response.');
        }
      } else {
        throw Exception('Failed to load recipes: ${response.statusCode}');
      }
    } catch (e) {
      error.value = "Error fetching recipes: $e";
    } finally {
      isLoadingRecipes.value = false;
    }
  }

  Future<void> fetchCookingTips(String query) async {
    isLoadingTips.value = true;
    cookingTips.clear();

    final requestBody = {
      "contents": [
        {
          "parts": [
            {
              "text":
                  "Based on the user's query: '$query', generate 25 unique and actionable tips. The tips should cover topics including waste management, eco-friendly practices, sustainability in the kitchen, energy conservation, and other relevant aspects of sustainable cooking. Each tip should include a clear and concise title followed by a brief description. Ensure that the tips are practical, easily applicable, and directly related to the user's query."
            }
          ]
        }
      ]
    };

    try {
      final response = await http.post(
        Uri.parse(geminiApiUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final decodedJson = json.decode(response.body);

        if (decodedJson['candidates'] != null &&
            decodedJson['candidates'].isNotEmpty) {
          final candidate = decodedJson['candidates'][0];
          if (candidate['content'] != null &&
              candidate['content']['parts'] != null) {
            var generatedContent = candidate['content']['parts'][0]['text'];
            generatedContent = generatedContent.trim();

            List<String> tips = generatedContent.split('\n');
            print(tips);
            List<CookingTip> parsedTips = [];
            for (var tip in tips) {
              if (tip.contains(':')) {
                var parts = tip.split(':');
                if (parts.length >= 2) {
                  String title = parts[0].trim().replaceAll('**', '').trim();
                  String description = parts
                      .sublist(1)
                      .join(':')
                      .trim()
                      .replaceAll('**', '')
                      .trim();
                  parsedTips
                      .add(CookingTip(title: title, description: description));
                }
              }
            }
            cookingTips.value = parsedTips;
          }
        } else {
          throw Exception('No tips found in the response.');
        }
      } else {
        throw Exception('Failed to load tips: ${response.statusCode}');
      }
    } catch (e) {
      error.value = "Error fetching cooking tips: $e";
    } finally {
      isLoadingTips.value = false;
    }
  }

  Future<void> fetchEducationalVideos(String query) async {
    isLoadingVideos.value = true;
    educationalVideos.clear();

    try {
      var url = Uri.parse(
          'https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&maxResults=10&q=$query&key=${YoutubeDataV3ApiKey.youtube_data_key}');
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        List videos = data['items'];
        educationalVideos.value =
            videos.map((video) => EducationalVideo.fromJson(video)).toList();
      } else {
        error.value = 'Failed to fetch videos';
      }
    } catch (e) {
      error.value = "Error fetching educational videos: $e";
    } finally {
      isLoadingVideos.value = false;
    }
  }

  String preProcessJsonString(String jsonString) {
    jsonString = jsonString.replaceAll('\n', '');
    jsonString = jsonString.replaceAll(RegExp(r'\}\s*\{'), '},{');
    jsonString = jsonString.replaceAll(RegExp(r'\"\s+\"'), '","');
    jsonString = jsonString.trim();
    return jsonString;
  }

  void clearSearchResults() {
    recipes.clear();
    cookingTips.clear();
    educationalVideos.clear();
    hasSearched.value = false;
    error.value = '';
  }
}
