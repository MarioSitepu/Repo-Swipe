import 'package:flutter/material.dart';
import '../models/repo.dart';
import '../services/github_service.dart';

class RepoProvider extends ChangeNotifier {
  final GitHubService _service = GitHubService();
  
  List<Repo> _repos = [];
  final List<Repo> _starredRepos = [];
  bool _isLoading = false;
  String? _error;

  List<Repo> get repos => _repos;
  List<Repo> get starredRepos => _starredRepos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize and Fetch
  Future<void> init() async {
    if (_repos.isNotEmpty) return;
    await fetchRepos();
  }

  Future<void> fetchRepos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _repos = await _service.fetchPopularRepos();
    } catch (e) {
      _error = e.toString();
      // Use mock data as fallback
      _repos = mockRepos;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void starRepo(Repo repo) {
    if (!_starredRepos.contains(repo)) {
      _starredRepos.add(repo);
      notifyListeners();
    }
  }

  void unstarRepo(Repo repo) {
    _starredRepos.remove(repo);
    notifyListeners();
  }
}
