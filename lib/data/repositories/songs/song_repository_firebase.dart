import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../model/songs/song.dart';
import '../../dtos/song_dto.dart';
import 'song_repository.dart';

class SongRepositoryFirebase extends SongRepository {
  final Uri songsUri = Uri.https(
    'songdb-89a59-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/songs.json',
  );

  List<Song>? _cachedSongs;
  
  void clearCache() {
    _cachedSongs = null;
  }

  @override
  Future<List<Song>> fetchSongs({bool forceFetch = false}) async {
    if (!forceFetch && _cachedSongs != null ) {
      return _cachedSongs!;
    }
    final http.Response response = await http.get(songsUri);

    if (response.statusCode == 200) {
      // 1 - Send the retrieved list of songs
      Map<String, dynamic> songJson = json.decode(response.body);

      List<Song> result = [];
      for (final entry in songJson.entries) {
        result.add(SongDto.fromJson(entry.key, entry.value));
      }
      _cachedSongs = result; 
      return result;
    } else {
      // 2- Throw expcetion if any issue
      throw Exception('Failed to load posts');
    }
  }

  @override
  Future<Song?> fetchSongById(String id) async {
    final Uri songUri = songsUri.replace(
      path: '/songs/$id.json',
    ); // endpoint with specific song
    final http.Response response = await http.get(songUri);
    if (response.statusCode == 200) {
      final Map<String, dynamic> songjson = json.decode(response.body);

      return SongDto.fromJson(id, songjson); // create song with unique id
    } else {
      throw Exception("falied to find song with id");
    }
  }

  @override
  Future<Song> fetchLikeSong(String id, int currentLike) async {
     
    final Uri songUri = songsUri.replace(path: '/songs/$id.json');
    final http.Response response = await http.patch(
      songUri,
      body: json.encode({
        "like": currentLike + 1,
      }), // convert the dart object to json format
      headers: {
        'Content-Type': 'application/json',
      }, // tell sever the format is json
    );

    if (response.statusCode == 200) {
      final Song? updateSong = await fetchSongById(
        id,
      ); // update the song with specific like on passing id

      if (updateSong != null) {
        return updateSong;
      } else {
        throw Exception('Failed to update');
      }
    } else {
      throw Exception('falied to update like');
    }
  }
}
