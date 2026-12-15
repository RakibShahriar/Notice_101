import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notice.dart';

Future<bool> connected() async => !(await Connectivity().checkConnectivity())
    .contains(ConnectivityResult.none);

class Local implements Repository {
  static const key = 'notice101.read.v1';
  final SharedPreferences prefs;
  final Future<bool> Function() online;
  final Future<void> Function(Duration) wait;
  final DateTime Function() clock;
  final Future<bool> Function(String, List<String>) write;
  final _client = Dio();
  @override
  final switches = <Fault>{};
  List<Notice>? records;
  late Future<bool> tail = Future.value(true);
  Local(
    SharedPreferences preferences, {
    Future<bool> Function(String, List<String>)? write,
    this.online = connected,
    this.wait = Future<void>.delayed,
    this.clock = DateTime.now,
  }) : prefs = preferences,
       write = write ?? preferences.setStringList {
    _client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final data = await request(
              options.method,
              options.path,
              unread: options.queryParameters['filter'] == 'unread',
            );
            handler.resolve(
              Response(requestOptions: options, statusCode: 200, data: data),
            );
          } catch (e) {
            handler.reject(DioException(requestOptions: options, error: e));
          }
        },
      ),
    );
  }
  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    bool unread = false,
  }) async {
    final get = method == 'GET';
    final fail = switches.remove(get ? Fault.load : Fault.save);
    final offline = switches.contains(Fault.offline) || !await online();
    await wait(Duration(milliseconds: get ? 5000 : 500));
    if (fail || offline) throw StateError('Unavailable');
    if (get && path == '/notices') {
      final json = jsonDecode(
        await rootBundle.loadString('assets/data/notices.json'),
      );
      final saved = prefs.get(key);
      records ??= [
        for (final row in json['notices'])
          Notice.fromJson(row).copyWith(
            isRead:
                row['is_read'] == true ||
                saved is List && saved.contains(row['id']),
          ),
      ];
      return {
        'server_time': clock().toIso8601String(),
        'notices': [
          if (!switches.contains(Fault.empty))
            for (final n in records!)
              if (!unread || !n.isRead) n.toJson(),
        ],
      };
    }
    if (method != 'POST') throw ArgumentError(path);
    final all = path == '/notices/read-all';
    final matches = records!
        .where((n) => all || path == '/notices/${n.id}/read')
        .toList();
    if (!all && matches.isEmpty) throw ArgumentError(path);
    records = [
      for (final n in records!)
        matches.contains(n) ? n.copyWith(isRead: true) : n,
    ];
    return all
        ? {'updated': matches.where((n) => !n.isRead).length}
        : {'id': matches.single.id, 'is_read': true};
  }

  @override
  Future<List<Notice>> fetch({bool unread = false}) async {
    final response = await _client.get(
      '/notices',
      queryParameters: unread ? {'filter': 'unread'} : null,
    );
    return [for (final row in response.data['notices']) Notice.fromJson(row)];
  }

  @override
  Future<bool> read(String? id) async {
    await _client.post(id == null ? '/notices/read-all' : '/notices/$id/read');
    return persist();
  }

  @override
  Future<bool> persist() => tail = tail.then((_) async {
    try {
      return await write(key, [
        for (final n in records!)
          if (n.isRead) n.id,
      ]);
    } catch (_) {
      return false;
    }
  });
  @override
  Future<void> reset() async {
    await tail;
    if (!await prefs.remove(key)) throw StateError('Storage');
    records = null;
    switches.clear();
  }
}
