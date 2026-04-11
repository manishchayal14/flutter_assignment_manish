import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../di/injection.dart';
import '../cubits/movie_cubit.dart';
import '../cubits/movie_state.dart';
import '../widgets/movie_bookmark_button.dart';

/// Detail screen for a single movie with bookmark toggle.
class MovieDetailScreen extends StatefulWidget {
  final int remoteId;

  final int? userId;

  const MovieDetailScreen({super.key, required this.remoteId, this.userId});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late final MovieCubit _movieCubit;

  @override
  void initState() {
    super.initState();
    _movieCubit = sl<MovieCubit>();
    _movieCubit.loadMovieDetail(widget.remoteId);
  }

  @override
  void dispose() {
    _movieCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _movieCubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('Movie Detail')),
        body: BlocBuilder<MovieCubit, MovieState>(
          builder: (context, state) {
            if (state is MovieLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is MovieError) {
              return Center(child: Text(state.message));
            }
            if (state is! MovieDetailLoaded) {
              return const Center(child: Text('Loading...'));
            }

            final movie = state.movie;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (movie.posterPath.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CachedNetworkImage(
                      imageUrl: movie.posterPath,
                      height: 320,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 320,
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 320,
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const Icon(Icons.broken_image, size: 56),
                      ),
                    ),
                  )
                else
                  Container(
                    height: 320,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.movie, size: 56),
                  ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            movie.title,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            movie.releaseDate.isNotEmpty
                                ? 'Release date: ${movie.releaseDate}'
                                : 'Release date unavailable',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    if (widget.userId != null)
                      MovieBookmarkButton(
                        userId: widget.userId!,
                        movieId: movie.id,
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  movie.overview.isNotEmpty
                      ? movie.overview
                      : 'No description available.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
