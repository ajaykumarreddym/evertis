import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../controllers/sustainable_cooking_controller.dart';
import '../models/sustainable_cooking_model.dart';

class SustainableCookingPage extends StatefulWidget {
  const SustainableCookingPage({super.key});

  @override
  SustainableCookingPageState createState() => SustainableCookingPageState();
}

class SustainableCookingPageState extends State<SustainableCookingPage> {
  final SustainableCookingController controller =
      Get.put(SustainableCookingController());
  final FocusNode _focusNode = FocusNode();
  // bool _isFocused = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text;
    if (query.isNotEmpty) {
      controller.updateSearchQuery(query);
      controller.selectedCategory("Recipes");
      controller.fetchAllData(query);
    }
  }

  void _clearSearch() {
    _searchController.clear();
    controller.clearSearchResults(); // Clear all sections' data
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        primaryColor: Colors.green,
        primarySwatch: Colors.green,
        fontFamily: GoogleFonts.poppins().fontFamily,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Sustainable Cooking',
            style: GoogleFonts.poppins(
              color: Colors.green.shade900,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.green.shade100,
          elevation: 1,
        ),
        backgroundColor: Colors.green.shade50,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.green.shade50, Colors.white],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
            child: Column(
              children: [
                _buildSearchBar(),
                const SizedBox(height: 20),
                _buildCategoryButtons(context),
                const SizedBox(height: 20),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return _buildLoadingIndicator(
                          controller.selectedCategory.string);
                    }

                    if (controller.error.value.isNotEmpty) {
                      return _buildErrorMessage(controller.error.value);
                    }

                    return _buildDataDisplay();
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            focusNode: _focusNode,
            decoration: InputDecoration(
              hintText: 'Search with ingredients...',
              hintStyle: TextStyle(color: Colors.green[500]),
              prefixIcon: Icon(Icons.eco, color: Colors.green[700]),
              suffixIcon:
                  _searchController.text.isNotEmpty && _focusNode.hasFocus
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: _clearSearch,
                        )
                      : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30.0),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30.0),
                borderSide: BorderSide(color: Colors.green[700]!, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 15.0,
                horizontal: 20.0,
              ),
            ),
            onSubmitted: (query) {
              _performSearch();
              _focusNode.unfocus();
            },
            style: TextStyle(color: Colors.green[900]),
            onChanged: (text) {
              setState(() {});
            },
          ),
        ),
        const SizedBox(width: 8),
        Container(
          margin: const EdgeInsets.only(right: 8),
          child: ElevatedButton(
            onPressed: _searchController.text.isNotEmpty
                ? () {
                    _performSearch();
                    _focusNode.unfocus();
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _searchController.text.isNotEmpty
                  ? Colors.green[700]
                  : Colors.grey[400],
              padding: const EdgeInsets.all(15.0),
              shape: const CircleBorder(),
              elevation: 0,
            ),
            child: const Icon(Icons.search, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryButtons(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isMediumScreen = screenWidth >= 360 && screenWidth < 600;

    // Adjust sizes based on screen width
    final double iconSize = isSmallScreen ? 18 : (isMediumScreen ? 24 : 30);
    final double fontSize = isSmallScreen ? 12 : (isMediumScreen ? 14 : 16);
    final double buttonHeight = isSmallScreen ? 36 : (isMediumScreen ? 48 : 56);
    final double refreshButtonSize =
        isSmallScreen ? 36 : (isMediumScreen ? 48 : 56);

    return Obx(() => Padding(
          padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4.0 : 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _buildRefreshButton(refreshButtonSize),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCategoryButton(
                          'Recipes',
                          Icons.restaurant_menu,
                          () => controller.selectCategory('Recipes'),
                          iconSize,
                          fontSize,
                          buttonHeight),
                      _buildCategoryButton(
                          'Tips',
                          Icons.lightbulb_outline,
                          () => controller.selectCategory('Tips'),
                          iconSize,
                          fontSize,
                          buttonHeight),
                      _buildCategoryButton(
                          'Videos',
                          Icons.play_circle_outline,
                          () => controller.selectCategory('Videos'),
                          iconSize,
                          fontSize,
                          buttonHeight),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ));
  }

  Widget _buildRefreshButton(double size) {
    return SizedBox(
      width: size,
      height: size,
      child: ElevatedButton(
        onPressed: _performSearch,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green[700],
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
          minimumSize: Size(size, size),
        ),
        child: Icon(Icons.refresh, size: size * 0.6),
      ),
    );
  }

  Widget _buildCategoryButton(String title, IconData icon,
      VoidCallback onPressed, double iconSize, double fontSize, double height) {
    final isSelected = controller.selectedCategory.value == title;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: iconSize),
        label: Text(title, style: TextStyle(fontSize: fontSize)),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.green[900] : Colors.green[500],
          elevation: isSelected ? 8 : 4,
          side: isSelected
              ? const BorderSide(color: Colors.black, width: 2.0)
              : BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(height / 2), // More rounded corners
          ),
          minimumSize: Size(0, height), // Set minimum height
        ),
      ),
    );
  }

  // Widget _buildLoadingIndicator() {
  //   return Center(
  //     child: Column(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       children: [
  //         const CircularProgressIndicator(color: Colors.green),
  //         const SizedBox(height: 20),
  //         Text('Preparing dishes...',
  //             style: TextStyle(color: Colors.green[700], fontSize: 18)),
  //       ],
  //     ),
  //   );
  // }
  Widget _buildLoadingIndicator(String sectionName) {
    String loadingMessage;
    switch (sectionName) {
      case 'Recipes':
        loadingMessage = 'Preparing dishes...';
        break;
      case 'Videos':
        loadingMessage = 'Preparing videos...';
        break;
      case 'Tips':
        loadingMessage = 'Preparing tips...';
        break;
      default:
        loadingMessage = 'Loading...';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.green),
          const SizedBox(height: 20),
          Text(
            loadingMessage,
            style: TextStyle(color: Colors.green[700], fontSize: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red[600], size: 40),
          const SizedBox(height: 10),
          Text(
            "Failed to fetch the data please try again!",
            style: TextStyle(color: Colors.red[600], fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _performSearch,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[700],
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildDataDisplay() {
    if (!controller.hasSearched.value) {
      return _buildInitialState(controller.selectedCategory.value);
    }

    final category = controller.selectedCategory.value;
    return Obx(() {
      if (category == 'Recipes') {
        return _buildSectionDisplay(
          controller.isLoadingRecipes,
          controller.recipes,
          (recipe) => RecipeWidget(recipe: recipe),
          'Recipes',
          controller.recipesScrollController,
        );
      } else if (category == 'Tips') {
        return _buildSectionDisplay(
          controller.isLoadingTips,
          controller.cookingTips,
          (tip) => CookingTipWidget(tip: tip),
          'Cooking Tips',
          controller.tipsScrollController,
        );
      } else if (category == 'Videos') {
        return _buildSectionDisplay(
          controller.isLoadingVideos,
          controller.educationalVideos,
          (video) => EducationalVideoWidget(
            video: video,
            onPauseAllVideos: _pauseAllVideos, // Implement pausing logic
          ),
          'Educational Videos',
          controller.videosScrollController,
        );
      }
      return Container();
    });
  }

  void _pauseAllVideos() {
    // Logic to pause all videos if necessary
  }

  Widget _buildSectionDisplay<T>(
    RxBool isLoading,
    RxList<T> items,
    Widget Function(T) itemBuilder,
    String sectionName,
    ScrollController scrollController,
  ) {
    if (isLoading.value) {
      return _buildLoadingIndicator(sectionName);
    }
    if (items.isEmpty) {
      return _buildNoDataMessage(sectionName);
    }
    return ListView.builder(
      controller: scrollController,
      itemCount: items.length,
      itemBuilder: (context, index) => itemBuilder(items[index]),
    );
  }

  Widget _buildInitialState(String sectionName) {
    return Center(
      child: Text(
        'Enter a search query to fetch sustainable $sectionName information.',
        style: GoogleFonts.poppins(
          color: Colors.green.shade900,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildNoDataMessage(String sectionName) {
    return Center(
      child: Text(
        'No data available for "$sectionName".\nTry searching for a $sectionName!',
        style: TextStyle(color: Colors.grey[600], fontSize: 16),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class RecipeWidget extends StatelessWidget {
  final Recipe recipe;

  const RecipeWidget({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoSection('Ingredients', recipe.ingredients),
                const SizedBox(height: 20),
                _buildInfoSection('Instructions', recipe.instructions),
                const SizedBox(height: 20),
                _buildMetaInfo(),
                const SizedBox(height: 20),
                _buildSustainableMethods(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    String cleanedName = recipe.name.replaceAll(RegExp(r'\*'), '');

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.green.shade300, Colors.green.shade700],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Center(
        child: Text(
          cleanedName,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.green[800],
          ),
        ),
        const SizedBox(height: 10),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.eco, color: Colors.green, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildMetaInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildMetaItem(Icons.people_outline, 'Serving', recipe.servingSize),
        _buildMetaItem(
            Icons.timer_outlined, 'Prep Time', recipe.preparationTime),
      ],
    );
  }

  Widget _buildMetaItem(IconData icon, String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.green[600], size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.green[800],
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
            softWrap: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSustainableMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sustainable Methods',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.green[800],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: recipe.sustainableMethods
              .map((method) => Chip(
                    label: Text(method),
                    backgroundColor: Colors.green.withOpacity(0.1),
                    labelStyle: TextStyle(color: Colors.green[800]),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class CookingTipWidget extends StatelessWidget {
  final CookingTip tip;

  const CookingTipWidget({super.key, required this.tip});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(Icons.lightbulb_outline, color: Colors.white),
        ),
        title: Text(
          tip.title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.green[800],
          ),
        ),
        subtitle: tip.description.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  tip.description,
                  style: const TextStyle(fontSize: 16),
                ),
              )
            : null,
      ),
    );
  }
}

// class EducationalVideoWidget extends StatefulWidget {
//   final EducationalVideo video;
//   final VoidCallback onPauseAllVideos; // A callback to pause all other videos

//   const EducationalVideoWidget(
//       {super.key, required this.video, required this.onPauseAllVideos});

//   @override
//   EducationalVideoWidgetState createState() => EducationalVideoWidgetState();
// }

// class EducationalVideoWidgetState extends State<EducationalVideoWidget> {
//   late YoutubePlayerController _controller;
//   bool _isVideoPlaying = false;

//   @override
//   void initState() {
//     super.initState();
//     _controller = YoutubePlayerController(
//       initialVideoId: _getYouTubeId(widget.video.videoUrl),
//       flags: const YoutubePlayerFlags(
//         autoPlay: false,
//         mute: false,
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   String _getYouTubeId(String videoUrl) {
//     return YoutubePlayer.convertUrlToId(videoUrl) ?? '';
//   }

//   void playVideo() {
//     widget.onPauseAllVideos(); // Pause all other videos
//     setState(() {
//       _isVideoPlaying = true;
//       _controller.play();
//     });
//   }

//   void pauseVideo() {
//     setState(() {
//       _isVideoPlaying = false;
//       _controller.pause();
//     });
//   }

//   void stopVideo() {
//     _controller.pause();
//     _controller.seekTo(const Duration(seconds: 0));
//     setState(() {
//       _isVideoPlaying = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 3,
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Video or thumbnail display
//           _isVideoPlaying
//               ? YoutubePlayer(
//                   controller: _controller,
//                   showVideoProgressIndicator: true,
//                   progressColors: const ProgressBarColors(
//                     playedColor: Colors.green,
//                     handleColor: Colors.greenAccent,
//                   ),
//                   onReady: () {
//                     _controller.play();
//                   },
//                 )
//               : GestureDetector(
//                   onTap: playVideo,
//                   child: ClipRRect(
//                     borderRadius:
//                         const BorderRadius.vertical(top: Radius.circular(15)),
//                     child: Image.network(
//                       'https://img.youtube.com/vi/${_getYouTubeId(widget.video.videoUrl)}/0.jpg',
//                       height: 200,
//                       width: double.infinity,
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Video title and description
//                 Text(
//                   widget.video.title,
//                   style: GoogleFonts.poppins(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: Colors.green[800],
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   widget.video.description,
//                   style: const TextStyle(fontSize: 16),
//                 ),
//                 const SizedBox(height: 16),

//                 // Controls for play/pause, forward, backward, displayed below the video
//                 if (_isVideoPlaying)
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       IconButton(
//                         iconSize: 40.0,
//                         icon: const Icon(
//                           Icons.replay_10,
//                           color: Colors.black,
//                           weight: 30.0,
//                         ),
//                         onPressed: () {
//                           _controller.seekTo(_controller.value.position -
//                               const Duration(seconds: 10));
//                         },
//                       ),
//                       // IconButton(
//                       //   iconSize: 40.0,
//                       //   icon: Icon(
//                       //     _controller.value.isPlaying
//                       //         ? Icons.play_arrow
//                       //         : Icons.pause,
//                       //     weight: 30.0,
//                       //   ),
//                       //   onPressed: () {
//                       //     if (_controller.value.isPlaying) {
//                       //     } else {
//                       //       playVideo();
//                       //     }
//                       //   },
//                       // ),
//                       const SizedBox(width: 40),
//                       IconButton(
//                         iconSize: 40.0,
//                         icon: const Icon(
//                           Icons.forward_10,
//                           color: Color.fromARGB(255, 0, 0, 0),
//                           weight: 30.0,
//                         ),
//                         onPressed: () {
//                           _controller.seekTo(_controller.value.position +
//                               const Duration(seconds: 10));
//                         },
//                       ),
//                       const SizedBox(width: 40),
//                       IconButton(
//                         iconSize: 40.0,
//                         icon: const Icon(
//                           Icons.stop,
//                           color: Colors.black,
//                         ),
//                         onPressed: stopVideo,
//                       ),
//                     ],
//                   )
//                 else
//                   ElevatedButton.icon(
//                     onPressed: playVideo,
//                     icon: const Icon(Icons.play_arrow),
//                     label: const Text('Watch Video'),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class EducationalVideoWidget extends StatefulWidget {
  final EducationalVideo video;
  final VoidCallback onPauseAllVideos;

  const EducationalVideoWidget({
    super.key,
    required this.video,
    required this.onPauseAllVideos,
  });

  @override
  EducationalVideoWidgetState createState() => EducationalVideoWidgetState();
}

class EducationalVideoWidgetState extends State<EducationalVideoWidget> {
  late YoutubePlayerController _controller;
  bool _isVideoPlaying = false;
  bool _isFullScreen = false;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: _getYouTubeId(widget.video.videoUrl),
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        controlsVisibleAtStart: true,
      ),
    );
    _controller.addListener(_onPlayerStateChange);
  }

  @override
  void dispose() {
    _controller.removeListener(_onPlayerStateChange);
    _controller.dispose();
    super.dispose();
  }

  void _onPlayerStateChange() {
    if (_controller.value.isFullScreen != _isFullScreen) {
      setState(() {
        _isFullScreen = _controller.value.isFullScreen;
      });
    }
  }

  String _getYouTubeId(String videoUrl) {
    return YoutubePlayer.convertUrlToId(videoUrl) ?? '';
  }

  void playVideo() {
    widget.onPauseAllVideos();
    setState(() {
      _isVideoPlaying = true;
      _controller.play();
    });
  }

  void pauseVideo() {
    setState(() {
      _isVideoPlaying = false;
      _controller.pause();
    });
  }

  void stopVideo() {
    _controller.pause();
    _controller.seekTo(const Duration(seconds: 0));
    setState(() {
      _isVideoPlaying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _isVideoPlaying || _isFullScreen
                  ? YoutubePlayerBuilder(
                      player: YoutubePlayer(
                        controller: _controller,
                        showVideoProgressIndicator: true,
                        progressColors: const ProgressBarColors(
                          playedColor: Colors.green,
                          handleColor: Colors.greenAccent,
                        ),
                        onReady: () {
                          _controller.play();
                        },
                      ),
                      builder: (context, player) {
                        return player;
                      },
                    )
                  : GestureDetector(
                      onTap: playVideo,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(15)),
                        child: Image.network(
                          'https://img.youtube.com/vi/${_getYouTubeId(widget.video.videoUrl)}/0.jpg',
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
              if (!_isFullScreen)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.video.title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.green[800],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.video.description,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      if (_isVideoPlaying)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              iconSize: 40.0,
                              icon: const Icon(Icons.replay_10,
                                  color: Colors.black),
                              onPressed: () {
                                _controller.seekTo(_controller.value.position -
                                    const Duration(seconds: 10));
                              },
                            ),
                            const SizedBox(width: 40),
                            IconButton(
                              iconSize: 40.0,
                              icon: const Icon(Icons.forward_10,
                                  color: Colors.black),
                              onPressed: () {
                                _controller.seekTo(_controller.value.position +
                                    const Duration(seconds: 10));
                              },
                            ),
                            const SizedBox(width: 40),
                            IconButton(
                              iconSize: 40.0,
                              icon: const Icon(Icons.stop, color: Colors.black),
                              onPressed: stopVideo,
                            ),
                          ],
                        )
                      else
                        ElevatedButton.icon(
                          onPressed: playVideo,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Watch Video'),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
