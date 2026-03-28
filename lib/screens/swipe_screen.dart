import 'package:flutter/material.dart';
import 'package:appinio_swiper/appinio_swiper.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../models/repo.dart';
import '../providers/repo_provider.dart';
import 'starred_list_screen.dart';

class SwipeScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const SwipeScreen({super.key, required this.onLogout});

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  final AppinioSwiperController controller = AppinioSwiperController();

  @override
  void initState() {
    super.initState();
    // Fetch repos on init
    Future.microtask(() => context.read<RepoProvider>().init());
  }

  @override
  Widget build(BuildContext context) {
    final repoProvider = context.watch<RepoProvider>();
    final repos = repoProvider.repos;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Enhanced Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.logout_rounded, color: Colors.white70),
                      onPressed: widget.onLogout,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.code_rounded, color: Colors.blueAccent, size: 28),
                        const SizedBox(width: 8),
                        Text(
                          "RepoSwipe",
                          style: GoogleFonts.firaCode(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.star_rounded, color: Colors.amber, size: 28),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const StarredListScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              
              // Content Area
              Expanded(
                child: _buildContent(repoProvider, repos),
              ),

              // Optimized Controls
              if (!repoProvider.isLoading && repos.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 30, left: 50, right: 50),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _actionButton(
                        icon: Icons.close_rounded,
                        color: const Color(0xFFFF5252),
                        onTap: () => controller.swipeLeft(),
                      ),
                      _actionButton(
                        icon: Icons.star_rounded,
                        color: const Color(0xFF448AFF),
                        isBig: true,
                        onTap: () => controller.swipeRight(),
                      ),
                      _actionButton(
                        icon: Icons.bookmark_outline_rounded,
                        color: const Color(0xFFFFAB40),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(RepoProvider provider, List<Repo> repos) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
    }

    if (provider.error != null && repos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
            const SizedBox(height: 16),
            Text("Error loading data", style: GoogleFonts.poppins(color: Colors.white)),
            TextButton(onPressed: provider.fetchRepos, child: const Text("Retry")),
          ],
        ),
      );
    }

    if (repos.isEmpty) {
      return Center(
        child: Text("No repositories found.", style: GoogleFonts.poppins(color: Colors.white70)),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 20),
      child: AppinioSwiper(
        controller: controller,
        cardCount: repos.length,
        onSwipeEnd: _onSwipeEnd,
        cardBuilder: (BuildContext context, int index) {
          return RepoCard(repo: repos[index]);
        },
      ),
    );
  }

  void _onSwipeEnd(int? previousIndex, int? currentIndex, SwiperActivity? activity) {
    if (previousIndex == null) return;
    
    final repoProvider = context.read<RepoProvider>();
    final repos = repoProvider.repos;

    if (activity is Swipe && activity.direction == AxisDirection.right) {
      final starredRepo = repos[previousIndex];
      repoProvider.starRepo(starredRepo);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Starred ${starredRepo.name}!"),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: Colors.blueAccent.withValues(alpha: 0.9),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isBig = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isBig ? 24 : 18),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 15,
              offset: const Offset(0, 5),
            )
          ],
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Icon(icon, color: color, size: isBig ? 36 : 26),
      ),
    );
  }
}

class RepoCard extends StatelessWidget {
  final Repo repo;

  const RepoCard({super.key, required this.repo});

  Future<void> _launchUrl() async {
    final Uri url = Uri.parse(repo.url);
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: const Color(0xFF1E1E1E),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 25,
            offset: const Offset(0, 15),
          ),
        ],
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image / Header
            Expanded(
              flex: 4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    repo.ownerAvatar,
                    fit: BoxFit.cover,
                  ),
                  // Overlay Gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              repo.ownerName,
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 16,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          repo.name.split('/').last,
                          style: GoogleFonts.poppins(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badges
                  Positioned(
                    top: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            "${(repo.stars / 1000).toStringAsFixed(1)}k",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Content
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Topics
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: repo.topics.map((topic) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.2)),
                            ),
                            child: Text(
                              topic,
                              style: const TextStyle(color: Colors.blueAccent, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        )).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      repo.description,
                      style: GoogleFonts.poppins(
                        color: Colors.grey[400],
                        height: 1.5,
                        fontSize: 14,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoStat(Icons.terminal_rounded, repo.language, Colors.greenAccent),
                        _infoStat(Icons.fork_right_rounded, "${(repo.forks / 1000).toStringAsFixed(1)}k", Colors.purpleAccent),
                        TextButton(
                          onPressed: _launchUrl,
                          child: const Text("View Code", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoStat(IconData icon, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color.withValues(alpha: 0.7)),
        const SizedBox(width: 6),
        Text(
          value,
          style: TextStyle(color: Colors.grey[400], fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
