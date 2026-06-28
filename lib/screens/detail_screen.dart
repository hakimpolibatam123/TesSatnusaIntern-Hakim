// lib/screens/detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import '../constants/app_colors.dart';
import '../widgets/profile_header.dart';
import '../widgets/post_card.dart';
import '../widgets/delete_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import 'create_post_screen.dart';
import 'edit_post_screen.dart';

class DetailScreen extends StatefulWidget {
  final User user;
  const DetailScreen({super.key, required this.user});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _apiService = ApiService();
  List<Post> _posts = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final posts = await _apiService.fetchPostsByUser(widget.user.id);
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat postingan';
        _isLoading = false;
      });
    }
  }

  Future<void> _createPost(String title, String body) async {
    final tempPost = Post(
      id: DateTime.now().millisecondsSinceEpoch,
      userId: widget.user.id,
      title: title,
      body: body,
    );

    setState(() {
      _posts.insert(0, tempPost);
    });

    try {
      final created = await _apiService.createPost(tempPost);
      setState(() {
        final index = _posts.indexWhere((p) => p.id == tempPost.id);
        if (index != -1) _posts[index] = created;
      });
      if (!mounted) return;
      _showSuccessSnackbar('Postingan berhasil ditambahkan!');
      // Confetti animation dihapus
    } catch (e) {
      setState(() {
        _posts.removeWhere((p) => p.id == tempPost.id);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(' Gagal: $e'),
          backgroundColor: kError,
        ),
      );
    }
  }

  Future<void> _updatePost(Post post, String newTitle, String newBody) async {
    final updated = Post(
      id: post.id,
      userId: post.userId,
      title: newTitle,
      body: newBody,
    );
    final oldIndex = _posts.indexWhere((p) => p.id == post.id);
    final oldPost = _posts[oldIndex];
    setState(() {
      _posts[oldIndex] = updated;
    });

    try {
      final result = await _apiService.updatePost(post.id, updated);
      setState(() {
        _posts[oldIndex] = result;
      });
      if (!mounted) return;
      _showSuccessSnackbar('Postingan berhasil diperbarui!');
    } catch (e) {
      setState(() {
        _posts[oldIndex] = oldPost;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(' Gagal: $e'),
          backgroundColor: kError,
        ),
      );
    }
  }

  Future<void> _deletePost(Post post) async {
    final confirm = await showDeleteDialog(context);
    if (confirm != true) return;

    setState(() {
      _posts.removeWhere((p) => p.id == post.id);
    });

    try {
      await _apiService.deletePost(post.id);
      if (!mounted) return;
      _showSuccessSnackbar('Postingan berhasil dihapus!');
      // Confetti animation dihapus
    } catch (e) {
      setState(() {
        _posts.insert(0, post);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(' Gagal: $e'),
          backgroundColor: kError,
        ),
      );
    }
  }


//fab
  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: 32, 
        ),
        backgroundColor: kSuccess,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
        // Hilangkan animasi jeda dengan durasi yang sangat cepat
        animation: CurvedAnimation(
          parent: const AlwaysStoppedAnimation(1.0),
          curve: Curves.linear,
        ),
      ),
    );
  }

  void _navigateToCreatePost() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreatePostScreen(userId: widget.user.id),
      ),
    );
    if (result != null && result is Map<String, String>) {
      _createPost(result['title']!, result['body']!);
    }
  }

  void _navigateToEditPost(Post post) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditPostScreen(post: post),
      ),
    );
    if (result != null && result is Map<String, String>) {
      _updatePost(post, result['title']!, result['body']!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgPage,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Header dengan overlap card
                ProfileHeader(
                  user: widget.user,
                  onBack: () => Navigator.pop(context),
                ),
                // 4. LIST POSTINGAN
                const SizedBox(height: 20),
                _buildPostsHeader(),
                _isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(color: kPrimaryColor),
                      )
                    : _errorMessage.isNotEmpty
                        ? ErrorState(
                            message: _errorMessage,
                            onRetry: _loadPosts,
                          )
                        : _posts.isEmpty
                            ? const EmptyPostState()
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: EdgeInsets.zero,
                                itemCount: _posts.length,
                                itemBuilder: (context, index) {
                                  final post = _posts[index];
                                  return PostCard(
                                    post: post,
                                    onMenuTap: () => _showPostMenu(post),
                                  );
                                },
                              ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kPrimaryColor,
        shape: const CircleBorder(),
        onPressed: _navigateToCreatePost,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildPostsHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.article_outlined, color: kPrimaryColor, size: 18),
          const SizedBox(width: 8),
          Text(
            'Postingan (${_posts.length})',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: kTextPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showPostMenu(Post post) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded, color: kPrimaryColor),
              title: Text(
                'Edit',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
              ),
              onTap: () {
                Navigator.pop(context);
                _navigateToEditPost(post);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_rounded, color: kError),
              title: Text(
                'Hapus',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w500,
                  color: kError,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _deletePost(post);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
