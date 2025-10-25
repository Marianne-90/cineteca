class Movie {
  final String id;
  final String titulo;
  final int anio;
  final String director;
  final String genero;
  final String sinopsis;
  final String imagenUrl;

  Movie({
    required this.id,
    required this.titulo,
    required this.anio,
    required this.director,
    required this.genero,
    required this.sinopsis,
    required this.imagenUrl,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'titulo': titulo,
    'anio': anio,
    'director': director,
    'genero': genero,
    'sinopsis': sinopsis,
    'imagenUrl': imagenUrl,
  };

  factory Movie.fromMap(Map<String, dynamic> map) => Movie(
    id: map['id'] as String,
    titulo: map['titulo'] as String,
    anio: (map['anio'] as num).toInt(),
    director: map['director'] as String,
    genero: map['genero'] as String,
    sinopsis: map['sinopsis'] as String,
    imagenUrl: map['imagenUrl'] as String,
  );
}
