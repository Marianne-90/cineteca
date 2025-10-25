import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
// ¡Importante! Necesitas este import para Cloud Firestore
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cineteca Test',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Cineteca Test - Agregar Película'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // 1. Controladores para los campos de texto
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();

  // 2. Referencia a la base de datos de Firestore
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 3. Función para agregar la película a Firestore
  Future<void> _agregarPelicula() async {
    final nombre = _nombreController.text.trim();
    final descripcion = _descripcionController.text.trim();

    if (nombre.isEmpty || descripcion.isEmpty) {
      // Opcional: Mostrar un Snackbar si los campos están vacíos
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, ingresa nombre y descripción'),
        ),
      );
      return;
    }

    try {
      // 4. Agregar un nuevo documento a la colección 'peliculas'
      await _db.collection('peliculas').add({
        'nombre': nombre,
        'descripcion': descripcion,
        'fecha_creacion': FieldValue.serverTimestamp(), // Añade un timestamp
      });

      // Limpiar los campos y mostrar un mensaje de éxito
      _nombreController.clear();
      _descripcionController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Película agregada con éxito a Firestore.'),
          backgroundColor: Colors.green,
        ),
      );
      print('Documento agregado a Firestore.');
    } catch (e) {
      // Mostrar mensaje de error si falla
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al agregar película: $e'),
          backgroundColor: Colors.red,
        ),
      );
      print('Error al agregar documento: $e');
    }
  }

  @override
  void dispose() {
    // Liberar los controladores cuando el widget se destruye
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Prueba de Conexión a Cloud Firestore',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Campo para el Nombre de la Película
            TextField(
              controller: _nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre de la Película',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Campo para la Descripción
            TextField(
              controller: _descripcionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Botón para Guardar
            ElevatedButton.icon(
              onPressed: _agregarPelicula,
              icon: const Icon(Icons.save),
              label: const Text('Guardar en Firestore'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
