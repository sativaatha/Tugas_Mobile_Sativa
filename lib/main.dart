import 'package:flutter/material.dart';
import 'package:flutter_application_5/views/dashboard.dart';
import 'package:flutter_application_5/views/login_view.dart';
import 'package:flutter_application_5/views/Toko_view.dart';
import 'package:flutter_application_5/views/pesan_view.dart';
import 'package:flutter_application_5/views/register_user_view.dart';
import 'package:flutter_application_5/views/tambah_barang_view.dart'; 
import 'package:flutter_application_5/views/cart_screen.dart';
import 'package:flutter_application_5/views/history_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // 📥 BAGIAN INI SUDAH SAYA RAPIKAN AGAR TIDAK DOUBLE
      initialRoute: '/login',
      routes: {
        '/': (context) => const LoginView(),
        '/login': (context) => const LoginView(),
        '/register': (context) => const RegisterUserView(),
        '/dashboard': (context) => const DashboardView(),
        '/toko': (context) => const TokoView(),
        '/pesan': (context) => const PesanView(),
        '/tambah_barang': (context) => const TambahBarangView(title: 'Tambah Barang', item: null),
        '/pesan': (context) => PesanView(),
        '/cartScreen': (context) => CartScreen(),
        '/history': (context) => HistoryView(),
      },
    );
  }
}

// 👇 INI BAGIAN PANJANG YANG KAMU MAKSUD (TIDAK SAYA HAPUS) 👇

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
