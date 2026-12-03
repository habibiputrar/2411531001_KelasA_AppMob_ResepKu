import 'dart:async';

import 'package:resepku/services/auth_service.dart';
import 'package:resepku/data/favorite_database.dart';
import 'package:resepku/models/favorite.dart';

class MemoryFavoriteStore implements FavoriteStore {
  MemoryFavoriteStore([List<Favorite> initial = const []])
    : _rows = [...initial];
  final List<Favorite> _rows;
  bool failWrites = false;

  void _checkWrite() {
    if (failWrites) throw StateError('Penyimpanan gagal');
  }

  @override
  Future<List<Favorite>> getAll() async =>
      [..._rows]..sort((a, b) => b.savedAt.compareTo(a.savedAt));

  @override
  Future<void> insert(Favorite favorite) async {
    _checkWrite();
    _rows.removeWhere((f) => f.recipe.id == favorite.recipe.id);
    _rows.add(favorite);
  }

  @override
  Future<void> updateNote(int id, String note) async {
    _checkWrite();
    final index = _rows.indexWhere((f) => f.recipe.id == id);
    if (index >= 0) _rows[index] = _rows[index].copyWith(note: note);
  }

  @override
  Future<void> incrementCooked(int id) async {
    _checkWrite();
    final index = _rows.indexWhere((f) => f.recipe.id == id);
    if (index >= 0) {
      _rows[index] = _rows[index].copyWith(
        cookedCount: _rows[index].cookedCount + 1,
      );
    }
  }

  @override
  Future<void> delete(int id) async {
    _checkWrite();
    _rows.removeWhere((f) => f.recipe.id == id);
  }

  @override
  Future<void> deleteAll() async {
    _checkWrite();
    _rows.clear();
  }
}

class FakeAuthService implements AuthService {
  FakeAuthService({String? signedInAs, this.password = 'rahasia123'})
    : _email = signedInAs;

  final String password;
  final _changes = StreamController<String?>.broadcast();
  String? _email;
  String? lastResetEmail;
  AuthException? failure;
  int streamCalls = 0;

  @override
  String? get currentEmail => _email;

  @override
  Stream<String?> authStateChanges() {
    streamCalls++;
    return (() async* {
      yield _email;
      yield* _changes.stream;
    })();
  }

  void _set(String? email) {
    _email = email;
    _changes.add(email);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (failure != null) throw failure!;
    if (password != this.password) {
      throw AuthException('Email atau password salah.');
    }
    _set(email);
  }

  @override
  Future<void> register(String email, String password) async {
    if (failure != null) throw failure!;
    _set(email);
  }

  @override
  Future<void> signOut() async {
    if (failure != null) throw failure!;
    _set(null);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    if (failure != null) throw failure!;
    lastResetEmail = email;
  }

  Future<void> dispose() => _changes.close();
}
