import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../di/injection.dart';
import '../cubits/bookmark_cubit.dart';
import '../cubits/bookmark_state.dart';
import 'movie_detail_screen.dart';

/// Shows all bookmarked movies for a specific user.
class BookmarkListScreen extends StatefulWidget {
  final int userId;
  const BookmarkListScreen({super.key, required this.userId});

  @override
  State<BookmarkListScreen> createState() => _BookmarkListScreenState();
}

class _BookmarkListScreenState extends State<BookmarkListScreen> {
  late final BookmarkCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<BookmarkCubit>();
    _cubit.loadBookmarks(widget.userId);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('Bookmarked Movies')),
        body: BlocBuilder<BookmarkCubit, BookmarkState>(
          builder: (context, state) {
            if (state is BookmarkLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is BookmarkError) {
              return Center(child: Text(state.message));
            }
            if (state is BookmarkLoaded) {
              if (state.bookmarkedMovies.isEmpty) {
                return const Center(
                  child: Text(
                    'No bookmarks yet.\nBookmark movies from the detail screen!',
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return ListView.builder(
                itemCount: state.bookmarkedMovies.length,
                itemBuilder: (_, index) {
                  final movie = state.bookmarkedMovies[index];
                  return ListTile(
                    leading: SizedBox(
                      width: 50,
                      child: movie.posterPath.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: movie.posterPath,
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                                  const Icon(Icons.movie),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.broken_image),
                            )
                          : const Icon(Icons.movie, size: 40),
                    ),
                    title: Text(
                      movie.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      movie.releaseDate.isNotEmpty
                          ? movie.releaseDate
                          : 'Release date unavailable',
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovieDetailScreen(
                          remoteId: movie.remoteId,
                          userId: widget.userId,
                        ),
                      ),
                    ).then((_) => _cubit.loadBookmarks(widget.userId)),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
