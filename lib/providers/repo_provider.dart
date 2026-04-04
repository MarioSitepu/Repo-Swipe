import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/repo.dart';
import '../services/github_service.dart';

class RepoProvider extends ChangeNotifier {
  final GitHubService _service = GitHubService();
  
  List<Repo> _repos = [];
  List<Repo> _starredRepos = [];
  bool _isLoading = false;
  bool _isPaginating = false;
  String? _error;
  int _currentPage = 1;
  String _selectedLanguage = 'All';

  List<Repo> get repos => _repos;
  List<Repo> get starredRepos => _starredRepos;
  bool get isLoading => _isLoading;
  bool get isPaginating => _isPaginating;
  String? get error => _error;
  String get selectedLanguage => _selectedLanguage;

  static const String _storageKey = 'starred_repos';

  // Initialize and Fetch
  Future<void> init() async {
    await _loadFromPrefs();
    if (_repos.isEmpty) {
      await fetchRepos();
    }
  }

  Future<void> fetchRepos() async {
    _isLoading = true;
    _error = null;
    _currentPage = 1;
    notifyListeners();

    try {
      _repos = await _service.fetchPopularRepos(page: _currentPage, language: _selectedLanguage);
    } catch (e) {
      _error = e.toString();
      _repos = mockRepos;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNextPage() async {
    if (_isPaginating || _isLoading) return;
    
    _isPaginating = true;
    notifyListeners();

    try {
      _currentPage++;
      final nextRepos = await _service.fetchPopularRepos(page: _currentPage, language: _selectedLanguage);
      if (nextRepos.isNotEmpty) {
        _repos.addAll(nextRepos);
      }
    } catch (e) {
      _currentPage--; // Reset page on error
      _error = "Failed to load more: $e";
    } finally {
      _isPaginating = false;
      notifyListeners();
    }
  }

  Future<void> setLanguage(String lang) async {
    if (_selectedLanguage == lang) return;
    _selectedLanguage = lang;
    _repos = [];
    await fetchRepos();
  }

  void starRepo(Repo repo) {
    if (!_starredRepos.any((element) => element.url == repo.url)) {
      _starredRepos.insert(0, repo); // Newest first
      _saveToPrefs();
      notifyListeners();
    }
  }

  void unstarRepo(Repo repo) {
    _starredRepos.removeWhere((element) => element.url == repo.url);
    _saveToPrefs();
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      _starredRepos.map((r) => r.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encodedData);
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(_storageKey);
    
    if (encodedData != null) {
      final List<dynamic> decodedData = jsonDecode(encodedData);
      _starredRepos = decodedData.map((item) => Repo.fromJson(item)).toList();
      notifyListeners();
    }
  }
}
