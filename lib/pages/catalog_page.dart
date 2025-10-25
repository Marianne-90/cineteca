import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/db_service.dart';
import '../models/movie.dart';
import '../widgets/movie_card.dart';
import 'movie_detail_page.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Si no hay sesión, mostramos un aviso y nada de catálogo.
    if (user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 12),
              const Text(
                'Inicia sesión para ver tu catálogo personal.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Cada usuario tiene su propia colección de películas en la nube.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Con usuario autenticado, escuchamos su colección en tiempo real.
    return StreamBuilder<List<Movie>>(
      stream: DbService.watchMovies(user.uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final movies = snap.data ?? const <Movie>[];

        if (movies.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.video_library_outlined, size: 48),
                  const SizedBox(height: 12),
                  const Text('Tu catálogo está vacío.'),
                  const SizedBox(height: 8),
                  Text(
                    'Ve a la pestaña “Admin” para dar de alta una película.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Lista de películas del usuario (título + imagen). Toca para ver detalle.
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: movies.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final m = movies[i];
            return MovieCard(
              movie: m,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => MovieDetailPage(movie: m)),
                );
              },
            );
          },
        );
      },
    );
  }
}
