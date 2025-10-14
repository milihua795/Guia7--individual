import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'instancia_bd.dart';
import 'dart:async';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Beetlejuice App',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF9B30FF), // Morado neón
          secondary: Color(0xFF00FF7F), // Verde neón
          surface: Colors.black,
          onSurface: Colors.white,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
          bodyLarge: TextStyle(color: Colors.white),
          titleLarge: TextStyle(color: Colors.white),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF00FF7F), // Verde brillante
          foregroundColor: Colors.black,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF9B30FF),
          foregroundColor: Colors.white,
        ),
        dialogBackgroundColor: Colors.black87,
        inputDecorationTheme: const InputDecorationTheme(
          hintStyle: TextStyle(color: Colors.white70),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF9B30FF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF00FF7F)),
          ),
        ),
      ),
      home: const MyHomePage(title: 'Firebase Beetlejuice'),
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
  final TextEditingController _controllerDNI = TextEditingController();
  final TextEditingController _controllerNombre = TextEditingController();

  late Future<List> listaUsuarios;

  @override
  void initState() {
    super.initState();
    listaUsuarios = obtenerUsuario();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: FutureBuilder<List>(
        future: listaUsuarios,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.greenAccent));
          } else if (snapshot.hasError) {
            return const Center(child: Text("Error al cargar usuarios"));
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.separated(
              itemCount: snapshot.data!.length,
              separatorBuilder: (context, index) => const Divider(color: Color(0xFF9B30FF), thickness: 1.5),
              itemBuilder: (context, index) {
                final usuario = snapshot.data![index];
                final dni = usuario['dni'];
                final nombre = usuario['nombre'];
                final uid = usuario['uid'];
                return ListTile(
                  title: Text(nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text("DNI: $dni", style: const TextStyle(color: Colors.white70)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFF00FF7F)),
                        onPressed: () {
                          _showEditDialog(uid, dni, nombre);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          _eliminarUsuario(uid);
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          } else {
            return const Center(child: Text("No se encontraron usuarios."));
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _dialogAgregarUsuario,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _mostrarLista() {
    setState(() {
      listaUsuarios = obtenerUsuario();
    });
  }

  void _dialogAgregarUsuario() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Agregar Usuario", style: TextStyle(color: Color(0xFF00FF7F))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _controllerDNI, decoration: const InputDecoration(hintText: "DNI")),
              const SizedBox(height: 10),
              TextField(controller: _controllerNombre, decoration: const InputDecoration(hintText: "Nombre")),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9B30FF),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await agregarUsuario(
                  _controllerDNI.text,
                  _controllerNombre.text,
                ).then((_) {
                  Navigator.of(context).pop();
                  _mostrarLista();
                  _controllerDNI.clear();
                  _controllerNombre.clear();
                });
              },
              child: const Text("Guardar"),
            ),
          ],
        );
      },
    );
  }

  void _eliminarUsuario(String uid) async {
    await eliminarUsuario(uid);
    _mostrarLista();
  }

  void _actualizarUsuario(String uid, String dni, String nombre) async {
    await actualizarUsuario(uid, dni, nombre);
    _mostrarLista();
  }

  void _showEditDialog(String uid, String dni, String currentNombre) {
    TextEditingController _nombreController = TextEditingController(text: currentNombre);
    TextEditingController _dniController = TextEditingController(text: dni);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Editar Usuario", style: TextStyle(color: Color(0xFF9B30FF))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _dniController, decoration: const InputDecoration(hintText: "DNI")),
              const SizedBox(height: 10),
              TextField(controller: _nombreController, decoration: const InputDecoration(hintText: "Nuevo Nombre")),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancelar", style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00FF7F),
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                String nuevoNombre = _nombreController.text;
                String nuevoDni = _dniController.text;
                if (nuevoNombre.isNotEmpty && nuevoDni.isNotEmpty) {
                  _actualizarUsuario(uid, nuevoDni, nuevoNombre);
                }
                Navigator.of(context).pop();
              },
              child: const Text("Guardar"),
            ),
          ],
        );
      },
    );
  }
}
