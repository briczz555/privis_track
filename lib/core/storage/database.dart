import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Import table tiap fitur di sini seiring bertambahnya fitur, contoh:
// import 'tables/product_list_table.dart';
import 'tables/cache_snapshots.dart';
import 'tables/calendar_event_links.dart';

part 'database.g.dart';

@DriftDatabase(tables: [CacheSnapshots, CalendarEventLinks])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Naikkan angka ini setiap kali ada perubahan schema (table baru, kolom
  /// baru, dsb), lalu tambahkan step migrasinya di [migration] dan
  /// dokumentasikan di core/storage/migrations/.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.createTable(cacheSnapshots);
        }
        if (from < 3) {
          await m.createTable(calendarEventLinks);
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await _databaseDirectory();
    await dbFolder.create(recursive: true);
    final file = File(p.join(dbFolder.path, _databaseFileName));

    await _migrateLegacyDatabase(file);

    return NativeDatabase.createInBackground(file);
  });
}

const _databaseFileName = 'app_database.sqlite';

/// Menyiapkan lokasi database saat startup: membuat folder data aplikasi dan
/// memindahkan database lama dari Documents (sekali saja).
///
/// Dipanggil dari `main()` agar migrasi tidak bergantung pada query pertama.
Future<void> prepareDatabaseLocation() async {
  if (!(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) return;

  final directory = await _databaseDirectory();
  await directory.create(recursive: true);
  await _migrateLegacyDatabase(
    File(p.join(directory.path, _databaseFileName)),
  );
}

/// Desktop menyimpan database di folder data aplikasi (AppData), bukan
/// Documents pengguna. Mobile tetap di documents agar data lama tidak pindah.
Future<Directory> _databaseDirectory() async {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    return getApplicationSupportDirectory();
  }
  return getApplicationDocumentsDirectory();
}

/// Memindahkan database lama dari Documents ke lokasi baru (sekali saja).
///
/// File `-wal`/`-shm` ikut disalin agar data yang belum ter-checkpoint tidak
/// hilang. Setelah salinan lengkap, file lama dihapus.
Future<void> _migrateLegacyDatabase(File target) async {
  if (!(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) return;
  if (await target.exists()) return;

  final legacyDirectory = await getApplicationDocumentsDirectory();
  final legacyPath = p.join(legacyDirectory.path, _databaseFileName);
  if (!File(legacyPath).existsSync()) return;

  const suffixes = ['', '-wal', '-shm'];
  var copied = false;

  for (final suffix in suffixes) {
    final source = File('$legacyPath$suffix');
    if (!source.existsSync()) continue;
    await source.copy('${target.path}$suffix');
    copied = true;
  }

  if (!copied) return;

  for (final suffix in suffixes) {
    final source = File('$legacyPath$suffix');
    if (source.existsSync()) await source.delete();
  }
}

/// Instance AppDatabase tunggal untuk seluruh aplikasi.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}
