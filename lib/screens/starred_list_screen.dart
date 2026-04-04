import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/repo_provider.dart';
import '../models/repo.dart';

class StarredListScreen extends StatelessWidget {
  const StarredListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final starredRepos = context.watch<RepoProvider>().starredRepos;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Starred Repositories",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0F0F0F),
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: starredRepos.isEmpty
            ? _buildEmptyState(context)
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                itemCount: starredRepos.length,
                itemBuilder: (context, index) {
                  final repo = starredRepos[index];
                  return _buildStarredCard(context, repo);
                },
              ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.star_outline_rounded, size: 80, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 20),
          Text(
            "No starred repos yet",
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 10),
          Text(
            "Swipe right on repos you like!",
            style: GoogleFonts.poppins(color: Colors.white38, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildStarredCard(BuildContext context, Repo repo) {
    return Dismissible(
      key: ValueKey(repo.url),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) {
        context.read<RepoProvider>().unstarRepo(repo);
      },
      child: Card(
        color: Colors.white.withValues(alpha: 0.05),
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: Colors.white10,
            backgroundImage: NetworkImage(repo.ownerAvatar),
            onBackgroundImageError: (exception, stackTrace) {
              // Handle error silently or log if needed
            },
            child: ClipOval(
              child: Image.network(
                repo.ownerAvatar,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: Colors.white38),
                fit: BoxFit.cover,
              ),
            ),
          ),
          title: Text(
            repo.name.split('/').last,
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "by ${repo.ownerName}",
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  const SizedBox(width: 4),
                  Text("${(repo.stars / 1000).toStringAsFixed(1)}k", style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.open_in_new_rounded, color: Colors.blueAccent),
            onPressed: () async {
              final url = Uri.parse(repo.url);
              if (await canLaunchUrl(url)) {
                await launchUrl(url);
              }
            },
          ),
        ),
      ),
    );
  }
}
