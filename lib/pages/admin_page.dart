import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/db_service.dart';
import '../models/movie.dart';

class AdminPage extends StatefulWidget {
  final Movie? initialMovie; // si viene, estamos editando
  const AdminPage({super.key, this.initialMovie});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _anio = TextEditingController();
  final _director = TextEditingController();
  final _genero = TextEditingController();
  final _sinopsis = TextEditingController();
  final _imagenUrl = TextEditingController();

  // guardamos el id original cuando editamos para no crear duplicados
  String? _originalId;

  @override
  void initState() {
    super.initState();
    final m = widget.initialMovie;
    if (m != null) {
      _originalId = m.id;
      _titulo.text = m.titulo;
      _anio.text = '${m.anio}';
      _director.text = m.director;
      _genero.text = m.genero;
      _sinopsis.text = m.sinopsis;
      _imagenUrl.text = m.imagenUrl;
    }
  }

  @override
  void dispose() {
    _titulo.dispose();
    _anio.dispose();
    _director.dispose();
    _genero.dispose();
    _sinopsis.dispose();
    _imagenUrl.dispose();
    super.dispose();
  }

  String _deriveIdFromTitle(String title) =>
      title.trim().toLowerCase().replaceAll(' ', '_');

  Future<void> _guardar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Debes iniciar sesión.')));
      return;
    }

    // Si estamos editando, conservamos el id original para actualizar el mismo doc
    final id = _originalId ?? _deriveIdFromTitle(_titulo.text);

    final movie = Movie(
      id: id,
      titulo: _titulo.text.trim(),
      anio: int.parse(_anio.text.trim()),
      director: _director.text.trim(),
      genero: _genero.text.trim(),
      sinopsis: _sinopsis.text.trim(),
      imagenUrl: _imagenUrl.text.trim(),
    );

    await DbService.addOrUpdateMovie(user.uid, movie);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.initialMovie == null
              ? 'Película guardada.'
              : 'Película actualizada.',
        ),
      ),
    );

    // Si venimos desde detalle y guardamos, podemos volver atrás
    Navigator.of(context).maybePop();

    // (Si quieres limpiar el formulario solo cuando es "alta", descomenta)
    // if (widget.initialMovie == null) {
    //   _formKey.currentState?.reset();
    //   _titulo.clear();
    //   _anio.clear();
    //   _director.clear();
    //   _genero.clear();
    //   _sinopsis.clear();
    //   _imagenUrl.clear();
    // }
  }

  Future<void> _borrar() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Debes iniciar sesión.')));
      return;
    }

    // Determina el id a borrar (si edito, uso el original)
    final id = _originalId ?? _deriveIdFromTitle(_titulo.text);
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Proporciona el Título para identificar la película.'),
        ),
      );
      return;
    }

    // Confirmación
    final ok =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Eliminar película'),
            content: Text('¿Seguro que quieres eliminar "${_titulo.text}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Eliminar'),
              ),
            ],
          ),
        ) ??
        false;

    if (!ok) return;

    await DbService.deleteMovie(user.uid, id);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Película eliminada.')));

    // Si venimos desde detalle, volvemos atrás
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialMovie != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar película' : 'Nueva Película'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titulo,
                decoration: const InputDecoration(labelText: 'Título'),
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              TextFormField(
                controller: _anio,
                decoration: const InputDecoration(labelText: 'Año'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  final n = int.tryParse(v);
                  if (n == null || n < 1888) return 'Año inválido';
                  return null;
                },
              ),
              TextFormField(
                controller: _director,
                decoration: const InputDecoration(labelText: 'Director'),
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              TextFormField(
                controller: _genero,
                decoration: const InputDecoration(labelText: 'Género'),
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              TextFormField(
                controller: _sinopsis,
                decoration: const InputDecoration(labelText: 'Sinopsis'),
                maxLines: 3,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              TextFormField(
                controller: _imagenUrl,
                decoration: const InputDecoration(labelText: 'URL de imagen'),
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _guardar,
                      icon: const Icon(Icons.save),
                      label: Text(isEditing ? 'Actualizar' : 'Guardar'),
                    ),
                  ),
                  if (isEditing) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _borrar,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Dar de baja'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
