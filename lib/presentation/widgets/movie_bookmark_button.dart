import 'package:flutter/material.dart';
import '../../di/injection.dart';
import '../../domain/repositories/bookmark_repository.dart';

/// Small local-state bookmark toggle for a user/movie pair.
class MovieBookmarkButton extends StatefulWidget {
  final int userId;
  final int movieId;

  const MovieBookmarkButton({
    super.key,
    required this.userId,
    required this.movieId,
  });

  @override
  State<MovieBookmarkButton> createState() => _MovieBookmarkButtonState();
}

class _MovieBookmarkButtonState extends State<MovieBookmarkButton> {
  late final BookmarkRepository _repository;
  bool _isLoading = true;
  bool _isBookmarked = false;
  bool _isToggling = false;

  @override
  void initState() {
    super.initState();
    _repository = sl<BookmarkRepository>();
    _loadStatus();
  }

  @override
  void didUpdateWidget(covariant MovieBookmarkButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.movieId != widget.movieId) {
      _loadStatus();
    }
  }

  Future<void> _loadStatus() async {
    setState(() => _isLoading = true);
    final isBookmarked = await _repository.isBookmarked(
      userId: widget.userId,
      movieId: widget.movieId,
    );
    if (!mounted) return;
    setState(() {
      _isBookmarked = isBookmarked;
      _isLoading = false;
    });
  }

  Future<void> _toggle() async {
    if (_isToggling) return;

    setState(() => _isToggling = true);
    if (!mounted) return;
    try {
      final updatedValue = await _repository.toggleBookmark(
        userId: widget.userId,
        movieId: widget.movieId,
      );
      if (!mounted) return;
      setState(() {
        _isBookmarked = updatedValue;
        _isToggling = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isToggling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: Padding(
          padding: EdgeInsets.all(4),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    return IconButton(
      onPressed: _isToggling ? null : _toggle,
      tooltip: _isBookmarked ? 'Remove bookmark' : 'Bookmark movie',
      icon: Icon(
        _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
        color: _isBookmarked ? Colors.amber.shade700 : null,
      ),
    );
  }
}
