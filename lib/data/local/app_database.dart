import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [UserEntries, MovieEntries, BookmarkEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase._() : super(_openConnection());

  static AppDatabase? _instance;
  static AppDatabase get instance => _instance ??= AppDatabase._();

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(userEntries, userEntries.job);
      }
      if (from < 3) {
        await migrator.deleteTable('bookmark_entries');
        await migrator.deleteTable('movie_entries');
        await migrator.createTable(movieEntries);
        await migrator.createTable(bookmarkEntries);
      }
      if (from < 4) {
        await migrator.deleteTable('bookmark_entries');
        await migrator.deleteTable('movie_entries');
        await migrator.createTable(movieEntries);
        await migrator.createTable(bookmarkEntries);
      }
    },
  );

  // ──────── User Queries ────────

  Future<List<UserEntry>> getAllUsers() => (select(
    userEntries,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();

  Future<UserEntry?> getUserById(int id) =>
      (select(userEntries)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<UserEntry?> getUserByRemoteId(int remoteId) => (select(
    userEntries,
  )..where((t) => t.remoteId.equals(remoteId))).getSingleOrNull();

  Future<List<UserEntry>> getAppCreatedUsers() =>
      (select(userEntries)
            ..where((t) => t.job.equals('').not())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<int> insertUser(UserEntriesCompanion entry) =>
      into(userEntries).insert(entry);

  Future<int> upsertRemoteUser(UserEntriesCompanion entry) async {
    final remoteId = entry.remoteId.value;
    if (remoteId == null) return insertUser(entry);

    final existing = await getUserByRemoteId(remoteId);
    if (existing == null) {
      return into(userEntries).insert(entry);
    }

    await (update(userEntries)..where((t) => t.id.equals(existing.id))).write(
      UserEntriesCompanion(
        remoteId: Value(remoteId),
        email: entry.email,
        firstName: entry.firstName,
        lastName: entry.lastName,
        job: entry.job,
        avatar: entry.avatar,
        isSynced: entry.isSynced,
      ),
    );
    return existing.id;
  }

  Future<List<UserEntry>> getUnsyncedUsers() =>
      (select(userEntries)..where((t) => t.isSynced.equals(false))).get();

  Future<void> markUserSynced(int id, int remoteId) =>
      (update(userEntries)..where((t) => t.id.equals(id))).write(
        UserEntriesCompanion(
          isSynced: const Value(true),
          remoteId: Value(remoteId),
        ),
      );

  // ──────── Movie Queries ────────

  Future<List<MovieEntry>> getAllMovies() =>
      (select(movieEntries)..orderBy([(t) => OrderingTerm.desc(t.id)])).get();

  Future<MovieEntry?> getMovieById(int id) =>
      (select(movieEntries)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<MovieEntry?> getMovieByRemoteId(int remoteId) => (select(
    movieEntries,
  )..where((t) => t.remoteId.equals(remoteId))).getSingleOrNull();

  Future<int> upsertRemoteMovie(MovieEntriesCompanion entry) async {
    final remoteId = entry.remoteId.value;
    final existing = await getMovieByRemoteId(remoteId);
    if (existing == null) {
      return into(movieEntries).insert(entry);
    }

    await (update(movieEntries)..where((t) => t.id.equals(existing.id))).write(
      MovieEntriesCompanion(
        remoteId: Value(remoteId),
        title: entry.title,
        overview: entry.overview,
        posterPath: entry.posterPath,
        backdropPath: entry.backdropPath,
        voteAverage: entry.voteAverage,
        releaseDate: entry.releaseDate,
      ),
    );
    return existing.id;
  }

  // ──────── Bookmark Queries ────────

  Future<List<BookmarkEntry>> getBookmarksForUser(int userId) =>
      (select(bookmarkEntries)..where((t) => t.userId.equals(userId))).get();

  Future<bool> isBookmarked(int userId, int movieId) async {
    final query = select(bookmarkEntries)
      ..where((t) => t.userId.equals(userId) & t.movieId.equals(movieId));
    final result = await query.getSingleOrNull();
    return result != null;
  }

  Future<int> addBookmark(BookmarkEntriesCompanion entry) =>
      into(bookmarkEntries).insert(entry);

  Future<void> removeBookmark(int userId, int movieId) => (delete(
    bookmarkEntries,
  )..where((t) => t.userId.equals(userId) & t.movieId.equals(movieId))).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'flutter_assignment.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
