import 'package:drift/drift.dart';

/// Drift table for users (ReqRes + locally created).
class UserEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get remoteId => integer().nullable()();
  TextColumn get email => text()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text()();
  TextColumn get job => text().withDefault(const Constant(''))();
  TextColumn get avatar => text().withDefault(const Constant(''))();
  BoolColumn get isSynced => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Drift table for movies (TMDB).
class MovieEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get remoteId => integer()();
  TextColumn get title => text()();
  TextColumn get overview => text().withDefault(const Constant(''))();
  TextColumn get posterPath => text().withDefault(const Constant(''))();
  TextColumn get backdropPath => text().withDefault(const Constant(''))();
  RealColumn get voteAverage => real().withDefault(const Constant(0.0))();
  TextColumn get releaseDate => text().withDefault(const Constant(''))();
}

/// Drift table for bookmarks (user ↔ movie relationship).
class BookmarkEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(UserEntries, #id)();
  IntColumn get movieId => integer().references(MovieEntries, #id)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {userId, movieId},
  ];
}
