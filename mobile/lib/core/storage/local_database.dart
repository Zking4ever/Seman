import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/emergency_contact.dart';
import '../models/safety_report.dart';
import '../models/seman_state_models.dart';

/// Local SQLite database storing emergency contacts, custom SOS message
/// template, offline safety reports, and received server alerts.
class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();

  static const _dbName = 'seman_local.db';
  static const _dbVersion = 1;
  static const _seededContactsKey = 'seeded_default_contacts';
  static const _sosTemplateKey = 'sos_template';
  static const _backendUrlKey = 'backend_base_url';

  Database? _db;
  bool _unavailable = false;

  Future<Database?> _getDb() async {
    if (_unavailable) return null;
    if (_db != null) return _db;

    try {
      final dbDir = await getDatabasesPath();
      final dbPath = p.join(dbDir, _dbName);
      _db = await openDatabase(
        dbPath,
        version: _dbVersion,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE emergency_contacts (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              phone TEXT NOT NULL,
              priority_rank INTEGER NOT NULL,
              role_label TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE app_settings (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE local_reports (
              id TEXT PRIMARY KEY,
              client_report_id TEXT NOT NULL,
              area_label TEXT NOT NULL,
              latitude REAL NOT NULL,
              longitude REAL NOT NULL,
              status TEXT NOT NULL,
              hazard_tags TEXT NOT NULL,
              note TEXT NOT NULL,
              created_at TEXT NOT NULL,
              synced INTEGER NOT NULL DEFAULT 0
            )
          ''');

          await db.execute('''
            CREATE TABLE server_alerts (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              body TEXT NOT NULL,
              severity TEXT NOT NULL,
              latitude REAL,
              longitude REAL,
              area_label TEXT,
              received_at TEXT NOT NULL,
              status TEXT NOT NULL
            )
          ''');
        },
      );
      return _db;
    } on MissingPluginException {
      _unavailable = true;
      return null;
    } catch (_) {
      _unavailable = true;
      return null;
    }
  }

  Future<List<EmergencyContact>> loadContacts({
    required List<EmergencyContact> defaultSeed,
  }) async {
    final db = await _getDb();
    if (db == null) return defaultSeed;

    final seededRows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_seededContactsKey],
    );

    if (seededRows.isEmpty) {
      final batch = db.batch();
      final now = DateTime.now().toUtc().toIso8601String();
      for (final c in defaultSeed) {
        batch.insert('emergency_contacts', {
          'id': c.id,
          'name': c.name,
          'phone': c.phone,
          'priority_rank': c.priorityRank,
          'role_label': c.roleLabel,
          'created_at': now,
        });
      }
      batch.insert('app_settings', {
        'key': _seededContactsKey,
        'value': '1',
      });
      await batch.commit(noResult: true);
      return defaultSeed;
    }

    final rows = await db.query(
      'emergency_contacts',
      orderBy: 'priority_rank ASC',
    );
    return rows.map(EmergencyContact.fromJson).toList();
  }

  Future<void> replaceAllContacts(List<EmergencyContact> contacts) async {
    final db = await _getDb();
    if (db == null) return;

    await db.transaction((txn) async {
      await txn.delete('emergency_contacts');
      final now = DateTime.now().toUtc().toIso8601String();
      for (final c in contacts) {
        await txn.insert('emergency_contacts', {
          'id': c.id,
          'name': c.name,
          'phone': c.phone,
          'priority_rank': c.priorityRank,
          'role_label': c.roleLabel,
          'created_at': now,
        });
      }
      await txn.insert(
        'app_settings',
        {'key': _seededContactsKey, 'value': '1'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<String> loadSosTemplate() async {
    final db = await _getDb();
    if (db == null) return ConfigState.defaultSosTemplate;

    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_sosTemplateKey],
    );
    if (rows.isEmpty) return ConfigState.defaultSosTemplate;
    return rows.first['value'] as String;
  }

  Future<void> saveSosTemplate(String template) async {
    final db = await _getDb();
    if (db == null) return;

    await db.insert(
      'app_settings',
      {'key': _sosTemplateKey, 'value': template},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String> loadBackendUrl({
    String defaultUrl = 'https://api.seman.app/api/v1',
  }) async {
    final db = await _getDb();
    if (db == null) return defaultUrl;

    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_backendUrlKey],
    );
    if (rows.isEmpty) return defaultUrl;
    return rows.first['value'] as String;
  }

  Future<void> saveBackendUrl(String url) async {
    final db = await _getDb();
    if (db == null) return;

    await db.insert(
      'app_settings',
      {'key': _backendUrlKey, 'value': url},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveLocalReport(SafetyReport report) async {
    final db = await _getDb();
    if (db == null) return;

    await db.insert(
      'local_reports',
      {
        'id': report.id,
        'client_report_id': report.clientReportId,
        'area_label': report.areaLabel,
        'latitude': report.latitude,
        'longitude': report.longitude,
        'status': report.status.apiValue,
        'hazard_tags': jsonEncode(
          report.hazardTags.map((t) => t.apiValue).toList(),
        ),
        'note': report.note,
        'created_at': report.createdAt.toUtc().toIso8601String(),
        'synced': report.synced ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<SafetyReport>> loadLocalReports() async {
    final db = await _getDb();
    if (db == null) return const [];

    final rows = await db.query(
      'local_reports',
      orderBy: 'created_at DESC',
    );
    return rows.map((row) {
      final rawTags = jsonDecode(row['hazard_tags'] as String) as List<dynamic>;
      final tags = rawTags
          .map(
            (v) => HazardTag.values.firstWhere(
              (t) => t.apiValue == v,
              orElse: () => HazardTag.poorLighting,
            ),
          )
          .toList();
      final statusStr = row['status'] as String;
      final status = SafetyStatus.values.firstWhere(
        (s) => s.apiValue == statusStr,
        orElse: () => SafetyStatus.caution,
      );
      return SafetyReport(
        id: row['id'] as String,
        clientReportId: row['client_report_id'] as String,
        areaLabel: row['area_label'] as String,
        latitude: (row['latitude'] as num).toDouble(),
        longitude: (row['longitude'] as num).toDouble(),
        status: status,
        hazardTags: tags,
        note: row['note'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
        synced: (row['synced'] as int) == 1,
      );
    }).toList();
  }
}
