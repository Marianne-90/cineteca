import 'package:firebase_auth/firebase_auth.dart';
import 'db_service.dart';
import '../models/movie.dart';

class SeedService {
  static Future<void> seedMovies() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Debes iniciar sesión para seedear datos.');
    }

    final List<Movie> movies = [
      Movie(
        id: 'viaje_a_la_luna',
        titulo: 'Viaje a la Luna',
        anio: 1902,
        director: 'Georges Méliès',
        genero: 'Ciencia ficción',
        sinopsis:
            'Un grupo de astrónomos viaja a la Luna en una cápsula impulsada por un cañón.',
        imagenUrl:
            'https://es.web.img2.acsta.net/medias/nmedia/18/92/97/37/20228264.jpg',
      ),
      Movie(
        id: 'el_nacimiento_de_una_nacion',
        titulo: 'El nacimiento de una nación',
        anio: 1915,
        director: 'D. W. Griffith',
        genero: 'Drama histórico',
        sinopsis:
            'Una épica representación de la Guerra Civil estadounidense y sus secuelas.',
        imagenUrl:
            'https://m.media-amazon.com/images/I/71i0Rokv3kL._AC_UF894,1000_QL80_.jpg',
      ),
      Movie(
        id: 'nosferatu',
        titulo: 'Nosferatu',
        anio: 1922,
        director: 'F. W. Murnau',
        genero: 'Terror',
        sinopsis:
            'Un vampiro se traslada a una nueva ciudad, desatando el terror entre sus habitantes.',
        imagenUrl: 'https://www.ecartelera.com/carteles/6000/6032/001_m.jpg',
      ),
      Movie(
        id: 'metropolis',
        titulo: 'Metrópolis',
        anio: 1927,
        director: 'Fritz Lang',
        genero: 'Ciencia ficción',
        sinopsis:
            'Una ciudad futurista dividida entre trabajadores y élite es sacudida por una rebelión.',
        imagenUrl:
            'https://pics.filmaffinity.com/metropolis-434117468-mmed.jpg',
      ),
      Movie(
        id: 'el_gran_dictador',
        titulo: 'El gran dictador',
        anio: 1940,
        director: 'Charlie Chaplin',
        genero: 'Comedia',
        sinopsis:
            'Un barbero idéntico a un dictador se ve envuelto en una confusión que desafía al régimen.',
        imagenUrl:
            'https://historia1imagen.cl/wp-content/uploads/2008/06/chaplin-gram-dictador.jpg',
      ),
      Movie(
        id: 'ciudadano_kane',
        titulo: 'Ciudadano Kane',
        anio: 1941,
        director: 'Orson Welles',
        genero: 'Drama',
        sinopsis:
            'La vida de un magnate de la prensa es revisada tras su misteriosa última palabra: "Rosebud".',
        imagenUrl:
            'https://videomercury.com/wp-content/uploads/2024/06/3085_ciudadano-kane_cover_spa_19a17ce3-ad32-4db2-ada8-038b229527b8.jpg',
      ),
      Movie(
        id: 'psicosis',
        titulo: 'Psicosis',
        anio: 1960,
        director: 'Alfred Hitchcock',
        genero: 'Terror psicológico',
        sinopsis:
            'Una mujer en fuga se refugia en un motel dirigido por el enigmático Norman Bates.',
        imagenUrl:
            'https://m.media-amazon.com/images/M/MV5BOGMzMmMyZjQtYTI4YS00ZDIxLWIyYjgtYWVlYzk2MWE5MjJlXkEyXkFqcGc@._V1_FMjpg_UX1000_.jpg',
      ),
      Movie(
        id: '2001_una_odisea_del_espacio',
        titulo: '2001: Una odisea del espacio',
        anio: 1968,
        director: 'Stanley Kubrick',
        genero: 'Ciencia ficción',
        sinopsis:
            'La evolución humana guiada por un misterioso monolito negro y una IA rebelde.',
        imagenUrl:
            'https://m.media-amazon.com/images/S/pv-target-images/2f53aaa420d576440ebfa1015752396279ade9801e6d09f83c4a9c21e9b7067b.jpg',
      ),
      Movie(
        id: 'el_padrino',
        titulo: 'El Padrino',
        anio: 1972,
        director: 'Francis Ford Coppola',
        genero: 'Crimen / Drama',
        sinopsis:
            'La saga de la familia Corleone y la lucha por el poder en el mundo de la mafia.',
        imagenUrl:
            'https://www.cineytele.com/wp-content/uploads/2018/06/el_padrino_poster.jpg',
      ),
      Movie(
        id: 'blade_runner',
        titulo: 'Blade Runner',
        anio: 1982,
        director: 'Ridley Scott',
        genero: 'Ciencia ficción / Noir',
        sinopsis:
            'Un cazador de replicantes busca a androides rebeldes en un futuro distópico.',
        imagenUrl:
            'https://es.web.img3.acsta.net/pictures/17/10/03/08/45/4260918.jpg',
      ),
    ];

    for (final movie in movies) {
      await DbService.addOrUpdateMovie(user.uid, movie);
    }
  }
}
