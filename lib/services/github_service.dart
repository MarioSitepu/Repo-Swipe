import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/repo.dart';

class GitHubService {
  static const String _baseUrl = 'https://api.github.com';

  Future<List<Repo>> fetchPopularRepos() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/search/repositories?q=stars:>10000&sort=stars&order=desc&per_page=50'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> items = data['items'];

      return items.map((item) {
        return Repo(
          name: item['full_name'],
          description: item['description'] ?? "No description provided.",
          language: item['language'] ?? "Other",
          stars: item['stargazers_count'],
          forks: item['forks_count'],
          ownerAvatar: item['owner']['avatar_url'],
          ownerName: item['owner']['login'],
          url: item['html_url'],
          topics: (item['topics'] as List<dynamic>?)?.map((t) => t.toString()).toList() ?? [],
        );
      }).toList();
    } else {
      throw Exception('Failed to fetch repositories from GitHub');
    }
  }
}
