class Repo {
  final String name;
  final String description;
  final String language;
  final int stars;
  final int forks;
  final String ownerAvatar;
  final String ownerName;
  final String url;
  final List<String> topics;

  Repo({
    required this.name,
    required this.description,
    required this.language,
    required this.stars,
    required this.forks,
    required this.ownerAvatar,
    required this.ownerName,
    required this.url,
    this.topics = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'language': language,
      'stars': stars,
      'forks': forks,
      'ownerAvatar': ownerAvatar,
      'ownerName': ownerName,
      'url': url,
      'topics': topics,
    };
  }

  factory Repo.fromJson(Map<String, dynamic> json) {
    return Repo(
      name: json['name'],
      description: json['description'],
      language: json['language'],
      stars: json['stars'],
      forks: json['forks'],
      ownerAvatar: json['ownerAvatar'],
      ownerName: json['ownerName'],
      url: json['url'],
      topics: List<String>.from(json['topics']),
    );
  }
}

// Global Static Data for Demo
final List<Repo> mockRepos = [
  Repo(
    name: "flutter/flutter",
    description: "Flutter makes it easy and fast to build beautiful apps for mobile and beyond.",
    language: "Dart",
    stars: 160500,
    forks: 26100,
    ownerAvatar: "https://avatars.githubusercontent.com/u/14101776?v=4",
    ownerName: "flutter",
    url: "https://github.com/flutter/flutter",
    topics: ["framework", "dart", "mobile-sdk", "ui-kit", "cross-platform"],
  ),
  Repo(
    name: "facebook/react",
    description: "A declarative, efficient, and flexible JavaScript library for building user interfaces.",
    language: "JavaScript",
    stars: 221000,
    forks: 45000,
    ownerAvatar: "https://avatars.githubusercontent.com/u/69631?v=4",
    ownerName: "facebook",
    url: "https://github.com/facebook/react",
    topics: ["frontend", "javascript", "library", "react", "ui"],
  ),
  Repo(
    name: "tensorflow/tensorflow",
    description: "An Open Source Machine Learning Framework for Everyone",
    language: "C++",
    stars: 181000,
    forks: 89000,
    ownerAvatar: "https://avatars.githubusercontent.com/u/15658638?v=4",
    ownerName: "tensorflow",
    url: "https://github.com/tensorflow/tensorflow",
    topics: ["machine-learning", "deep-learning", "python", "neural-network"],
  ),
  Repo(
    name: "microsoft/vscode",
    description: "Visual Studio Code",
    language: "TypeScript",
    stars: 160000,
    forks: 28000,
    ownerAvatar: "https://avatars.githubusercontent.com/u/6154722?v=4",
    ownerName: "microsoft",
    url: "https://github.com/microsoft/vscode",
    topics: ["editor", "typescript", "electron", "visual-studio-code"],
  ),
  Repo(
    name: "golang/go",
    description: "The Go programming language",
    language: "Go",
    stars: 121000,
    forks: 17000,
    ownerAvatar: "https://avatars.githubusercontent.com/u/10427215?v=4",
    ownerName: "golang",
    url: "https://github.com/golang/go",
    topics: ["programming-language", "go", "google"],
  ),
];
