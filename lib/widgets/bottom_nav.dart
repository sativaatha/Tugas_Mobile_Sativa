import 'package:flutter/material.dart';
import 'package:flutter_application_5/models/user_login.dart';

class BottomNav extends StatefulWidget {
  final int activePage;
  const BottomNav(this.activePage, {super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  final UserLogin userLogin = UserLogin();
  String? role;

  Future<void> getDataLogin() async {
    final user = await userLogin.getUserLogin();
    if (user.status != false) {
      setState(() => role = user.role);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  void initState() {
    super.initState();
    getDataLogin();
  }

  void getLink(int index) {
    if (role == "admin") {
      Navigator.pushReplacementNamed(
        context,
        index == 0 ? '/dashboard' : '/toko',
      );
    } else if (role == "kasir") {
      Navigator.pushReplacementNamed(
        context,
        index == 0 ? '/dashboard' : '/pesan',
      );
    } else if (role == "pelanggan") {
      if (index == 0) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else if (index == 1) {
        Navigator.pushReplacementNamed(context, '/pesan');
      } else if (index == 2) {
        Navigator.pushReplacementNamed(context, '/cartScreen');
      } else if (index == 3) {
        Navigator.pushReplacementNamed(context, '/history');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Jika data role belum siap, tampilkan widget kosong
    if (role == null) return const SizedBox.shrink();

    // TENTUKAN LIST ITEMS DI SINI (BERDASARKAN ROLE)
    List<BottomNavigationBarItem> menuItems = [];

    if (role == "admin") {
      menuItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inventory_2_rounded),
          label: 'Data Produk',
        ),
      ];
    } else if (role == "kasir") {
      menuItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_rounded),
          label: 'Transaksi',
        ),
      ];
    } else if (role == "pelanggan") {
      menuItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.card_giftcard),
          label: 'Pesan',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart), // Index 2: Cart
          label: 'Keranjang',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history), // Index 3: History
          label: 'History',
        ),
      ];
    }

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.only(top: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFE4F0),
              Color(0xFFE9E2FF),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withOpacity(0.18),
              blurRadius: 18,
              offset: const Offset(0, -6),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white.withOpacity(0.92),
            elevation: 0,
            currentIndex: widget.activePage,
            onTap: getLink,
            selectedItemColor: const Color(0xFF7B2CBF),
            unselectedItemColor: Colors.grey.shade500,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(fontSize: 11),
            // GUNAKAN menuItems YANG SUDAH DIBUAT DI ATAS
            items: menuItems,
          ),
        ),
      ),
    );
  }
}