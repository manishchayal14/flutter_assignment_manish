import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/sync/pending_sync_service.dart';
import '../../di/injection.dart';
import '../cubits/user_cubit.dart';
import '../cubits/user_state.dart';
import '../widgets/connectivity_banner.dart';
import 'add_user_screen.dart';
import 'bookmark_list_screen.dart';
import 'movie_list_screen.dart';

/// Displays paginated users fetched from ReqRes with infinite scroll.
class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  late final UserCubit _cubit;
  final _scrollController = ScrollController();
  StreamSubscription<int>? _syncSubscription;

  @override
  void initState() {
    super.initState();
    _cubit = sl<UserCubit>();
    _cubit.loadUsers();
    _scrollController.addListener(_onScroll);
    _syncSubscription = sl<PendingSyncService>().onSyncCompleted.listen((_) {
      if (!mounted) return;
      _cubit.loadUsers();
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
    _syncSubscription?.cancel();
    _scrollController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('Users')),
        body: ConnectivityBanner(
          child: BlocBuilder<UserCubit, UserState>(
            builder: (context, state) {
              if (state is UserLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final users = state is UserLoaded
                  ? state.users
                  : state is UserError
                  ? state.previousUsers
                  : [];

              if (users.isEmpty && state is UserError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => _cubit.loadUsers(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: _scrollController,
                itemCount:
                    users.length +
                    (state is UserLoaded && state.isLoadingMore ? 1 : 0),
                itemBuilder: (_, index) {
                  if (index == users.length) {
                    if (state is UserLoaded && state.isLoadingMore) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return const SizedBox.shrink();
                  }

                  final user = users[index];
                  final avatarLabel = user.firstName.isNotEmpty
                      ? user.firstName[0]
                      : user.fullName.isNotEmpty
                      ? user.fullName[0]
                      : 'U';
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: user.avatar.isNotEmpty
                          ? NetworkImage(user.avatar)
                          : null,
                      child: user.avatar.isEmpty ? Text(avatarLabel) : null,
                    ),
                    title: Text(user.fullName),
                    subtitle: user.job.isNotEmpty ? Text(user.job) : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!user.isSynced)
                          const Icon(
                            Icons.cloud_off,
                            size: 18,
                            color: Colors.orange,
                          ),
                        IconButton(
                          icon: const Icon(Icons.bookmark_outline),
                          tooltip: 'Bookmarks',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BookmarkListScreen(userId: user.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovieListScreen(
                          userId: user.id,
                          userName: user.fullName,
                        ),
                      ),
                    ).then((_) => _cubit.loadUsers()),
                  );
                },
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const AddUserScreen()),
            );
            _cubit.loadUsers();
          },
          child: const Icon(Icons.person_add),
        ),
      ),
    );
  }
}
