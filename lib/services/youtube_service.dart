import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class YouTubeService {
  final YoutubeExplode _yt = YoutubeExplode();

  // Replicates 'smartSearch'
  Future<Video?> searchBestMatch(String trackName, String artistName) async {
    try {
      final query = "$trackName $artistName audio";
      final searchList = await _yt.search.search(query);

      if (searchList.isEmpty) return null;
      return searchList.first;
    } catch (e) {
      print("Search Error: $e");
      return null;
    }
  }

  // Replicates 'getStream' logic
  Future<String?> getStreamUrl(String videoId) async {
    try {
      final manifest = await _yt.videos.streamsClient.getManifest(videoId);
      final audioOnly = manifest.audioOnly.withHighestBitrate();
      return audioOnly.url.toString();
    } catch (e) {
      print("Stream Error: $e");
      return null;
    }
  }

  void dispose() {
    _yt.close();
  }
}
