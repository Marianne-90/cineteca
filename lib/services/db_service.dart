import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/movie.dart';

class DbService {
  static final _db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> _userMoviesCol(String uid) {
    return _db.collection('users').doc(uid).collection('movies');
  }

  static Future<void> addOrUpdateMovie(String uid, Movie movie) async {
    await _userMoviesCol(
      uid,
    ).doc(movie.id).set(movie.toMap(), SetOptions(merge: true));
  }

  static Future<void> deleteMovie(String uid, String movieId) async {
    await _userMoviesCol(uid).doc(movieId).delete();
  }

  static Stream<List<Movie>> watchMovies(String uid) {
    return _userMoviesCol(uid)
        .orderBy('titulo')
        .snapshots()
        .map((snap) => snap.docs.map((d) => Movie.fromMap(d.data())).toList());
  }
}
