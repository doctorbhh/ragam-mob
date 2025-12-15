import 'spotify_gql_client.dart';

class PlaylistEndpoint {
  final SpotifyGqlClient client;

  PlaylistEndpoint(this.client);

  /// ===============================
  /// GET PLAYLIST METADATA
  /// ===============================
  Future<Map<String, dynamic>> getPlaylist(String id) async {
    const query = r'''
    query getPlaylist($uri: String!) {
      playlist(uri: $uri) {
        id
        name
        description
        images {
          url
        }
        owner {
          name
        }
        followers {
          totalCount
        }
        tracks {
          totalCount
        }
      }
    }
    ''';

    final res = await client.query(
      query,
      variables: {'uri': 'spotify:playlist:$id'},
    );

    return res['data']['playlist'];
  }

  /// ===============================
  /// GET PLAYLIST TRACKS (PAGINATED)
  /// ===============================
  Future<Map<String, dynamic>> tracks(
    String id, {
    int offset = 0,
    int limit = 50,
  }) async {
    const query = r'''
    query getPlaylistTracks(
      $uri: String!,
      $offset: Int!,
      $limit: Int!
    ) {
      playlist(uri: $uri) {
        tracks(offset: $offset, limit: $limit) {
          totalCount
          items {
            track {
              id
              name
              duration {
                totalMilliseconds
              }
              album {
                name
                images {
                  url
                }
              }
              artists {
                name
              }
            }
          }
        }
      }
    }
    ''';

    final res = await client.query(
      query,
      variables: {
        'uri': 'spotify:playlist:$id',
        'offset': offset,
        'limit': limit,
      },
    );

    final data = res['data']['playlist']['tracks'];

    /// Filter out local / invalid tracks (Spotube logic)
    final items = (data['items'] as List)
        .map((e) => e['track'])
        .where((t) => t != null && t['id'] != null)
        .toList();

    return {
      'total': data['totalCount'],
      'offset': offset,
      'limit': limit,
      'items': items,
    };
  }

  /// ===============================
  /// CREATE PLAYLIST
  /// ===============================
  Future<Map<String, dynamic>> create(
    String userId, {
    required String name,
    String? description,
    bool public = false,
    bool collaborative = false,
  }) async {
    const mutation = r'''
    mutation createPlaylist(
      $userId: String!,
      $name: String!,
      $description: String,
      $public: Boolean!,
      $collaborative: Boolean!
    ) {
      createPlaylist(
        userId: $userId,
        name: $name,
        description: $description,
        public: $public,
        collaborative: $collaborative
      ) {
        id
        name
      }
    }
    ''';

    final res = await client.query(
      mutation,
      variables: {
        'userId': userId,
        'name': name,
        'description': description,
        'public': public,
        'collaborative': collaborative,
      },
    );

    return res['data']['createPlaylist'];
  }

  /// ===============================
  /// FOLLOW / UNFOLLOW
  /// ===============================
  Future<void> save(String playlistId) async {
    const mutation = r'''
    mutation follow($id: String!) {
      followPlaylist(playlistId: $id)
    }
    ''';

    await client.query(mutation, variables: {'id': playlistId});
  }

  Future<void> unsave(String playlistId) async {
    const mutation = r'''
    mutation unfollow($id: String!) {
      unfollowPlaylist(playlistId: $id)
    }
    ''';

    await client.query(mutation, variables: {'id': playlistId});
  }
}
