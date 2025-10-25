import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    // Cacheo el user una sola vez por build
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo
          Image.asset('assets/images/cineteca_bg.jpg', fit: BoxFit.cover),
          // Capa oscura para legibilidad
          Container(color: Colors.black.withValues(alpha: 0.4)),

          // Contenido centrado
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nombre de la app
                Text(
                  'CINETeca App',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '¡Bienvenida/o! Disfruta del mejor catálogo de cine',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 40),

                // Tarjetita de acciones
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).dividerColor.withValues(alpha: 0.20),
                    ),
                    color: Colors.black.withValues(alpha: 0.15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Empieza aquí',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user == null
                            ? 'Regístrate o ingresa para gestionar tu catálogo personal.'
                            : 'Sesión iniciada como: ${user.email}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // if/else dentro de children usando listas con spread (...)
                      ...(user == null)
                          ? [
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: () async {
                                        // Guardar messenger ANTES de los await
                                        final messenger = ScaffoldMessenger.of(
                                          context,
                                        );

                                        final email = await _ask(
                                          context,
                                          'Correo',
                                          isEmail: true, // <-- ¡Importante!
                                        );
                                        final pass = await _ask(
                                          context,
                                          'Contraseña',
                                          obscure: true,
                                        );

                                        if (email != null && pass != null) {
                                          try {
                                            // Intentar registrar al usuario
                                            await AuthService.signUpWithEmail(
                                              email,
                                              pass,
                                            );

                                            if (!mounted) return;

                                            messenger.showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  '✅ Cuenta creada exitosamente.',
                                                ),
                                                backgroundColor: Colors
                                                    .green, // Añadimos color para éxito
                                              ),
                                            );
                                            // Opcional: refrescar UI
                                            setState(() {});
                                          } on FirebaseAuthException catch (e) {
                                            // Manejo específico de errores de Firebase Auth
                                            if (!mounted) return;

                                            String message;
                                            if (e.code ==
                                                'email-already-in-use') {
                                              message =
                                                  'Ese correo ya está registrado.';
                                            } else if (e.code ==
                                                'weak-password') {
                                              message =
                                                  'La contraseña es demasiado débil (mínimo 6 caracteres).';
                                            } else {
                                              message =
                                                  'Error al registrar: ${e.message}';
                                            }

                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '❌ Error: $message',
                                                ),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          } catch (e) {
                                            if (!mounted) return;
                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '❌ Error desconocido: $e',
                                                ),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        }
                                      },
                                      child: const Text('Registrarse'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () async {
                                        final messenger = ScaffoldMessenger.of(
                                          context,
                                        );

                                        final email = await _ask(
                                          context,
                                          'Correo',
                                          isEmail: true, // <-- ¡Importante!
                                        );
                                        final pass = await _ask(
                                          context,
                                          'Contraseña',
                                          obscure: true,
                                        );

                                        if (email != null && pass != null) {
                                          try {
                                            await AuthService.signInWithEmail(
                                              email,
                                              pass,
                                            );

                                            if (!mounted) return;

                                            messenger.showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  '✅ Sesión iniciada.',
                                                ),
                                                backgroundColor: Colors.blue,
                                              ),
                                            );

                                            setState(() {});
                                          } on FirebaseAuthException catch (e) {
                                            if (!mounted) return;

                                            String message;
                                            if (e.code == 'user-not-found' ||
                                                e.code == 'wrong-password') {
                                              message =
                                                  'Credenciales inválidas. Verifica tu correo y contraseña.';
                                            } else {
                                              message =
                                                  'Error al ingresar: ${e.message}';
                                            }

                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '❌ Error: $message',
                                                ),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          } catch (e) {
                                            if (!mounted) return;
                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '❌ Error desconocido: $e',
                                                ),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        }
                                      },
                                      child: const Text('Ingresar'),
                                    ),
                                  ),
                                ],
                              ),
                            ]
                          : [
                              FilledButton.tonalIcon(
                                onPressed: () async {
                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  await AuthService.signOut();

                                  if (!mounted) return;

                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text('Sesión cerrada'),
                                    ),
                                  );

                                  setState(() {});
                                },
                                icon: const Icon(Icons.logout),
                                label: const Text('Cerrar sesión'),
                              ),
                            ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Dialogito para pedir email/contraseña
Future<String?> _ask(
  BuildContext context,
  String label, {
  bool obscure = false,
  bool isEmail = false, // Nuevo parámetro para saber si es email
}) async {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>(); // Clave para el formulario

  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(label),
      content: Form(
        // Usamos un Form
        key: formKey,
        child: TextFormField(
          // Usamos TextFormField en lugar de TextField
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(hintText: label),
          keyboardType: isEmail
              ? TextInputType.emailAddress
              : TextInputType.text,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Este campo no puede estar vacío.';
            }
            // Validación de formato de email (simple)
            if (isEmail && !value.contains('@') ||
                (isEmail && !value.contains('.'))) {
              return 'Ingresa un formato de correo válido.';
            }
            // Validación de longitud de contraseña
            if (label.contains('Contraseña') && value.length < 6) {
              return 'La contraseña debe tener al menos 6 caracteres.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            // Solo cerramos y devolvemos el valor si el formulario es válido
            if (formKey.currentState!.validate()) {
              Navigator.pop(ctx, controller.text.trim());
            }
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
