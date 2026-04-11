import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../di/injection.dart';
import '../cubits/movie_cubit.dart';
import '../cubits/movie_state.dart';
import '../widgets/connectivity_banner.dart';
import '../widgets/movie_bookmark_button.dart';
import 'bookmark_list_screen.dart';
import 'movie_detail_screen.dart';

/// Displays paginated TMDB trending movie results for a specific user.
class MovieListScreen extends StatefulWidget {
  final int userId;
  final String userName;
  final String? initialMessage;

  const MovieListScreen({
    super.key,
    required this.userId,
    required this.userName,
    this.initialMessage,
  });

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  late final MovieCubit _cubit;
  final _scrollController = ScrollController();
  int _bookmarkRefreshTick = 0;

  @override
  void initState() {
    super.initState();
    _cubit = sl<MovieCubit>();
    _cubit.loadMovies();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final message = widget.initialMessage;
      if (!mounted || message == null || message.trim().isEmpty) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _cubit.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Trending Movies'),
          actions: [
            IconButton(
              icon: const Icon(Icons.bookmark),
              tooltip: 'Bookmarked movies',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookmarkListScreen(userId: widget.userId),
                ),
              ),
            ),
          ],
        ),
        body: ConnectivityBanner(
          child: BlocBuilder<MovieCubit, MovieState>(
            builder: (context, state) {
              if (state is MovieLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final movies = state is MovieLoaded
                  ? state.movies
                  : state is MovieError
                  ? state.previousMovies
                  : [];

              if (movies.isEmpty && state is MovieError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Unable to load movies for ${widget.userName}.',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(state.message),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => _cubit.loadMovies(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: _scrollController,
                itemCount:
                    movies.length +
                    (state is MovieLoaded && state.isLoadingMore ? 1 : 0),
                itemBuilder: (_, index) {
                  if (index == movies.length) {
                    if (state is MovieLoaded && state.isLoadingMore) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return const SizedBox.shrink();
                  }

                  final movie = movies[index];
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
                          ? 'Release date: ${movie.releaseDate}'
                          : 'Release date unavailable',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        MovieBookmarkButton(
                          key: ValueKey(
                            'bookmark-${movie.id}-$_bookmarkRefreshTick',
                          ),
                          userId: widget.userId,
                          movieId: movie.id,
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovieDetailScreen(
                          remoteId: movie.remoteId,
                          userId: widget.userId,
                        ),
                      ),
                    ).then((_) => setState(() => _bookmarkRefreshTick++)),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
