import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'login_screen.dart';
import '../database/db_helper.dart';
import '../models/transaction_model.dart';
import '../utils/currency_format.dart';
import 'form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _username = "";
  int _totalIncome = 0;
  int _totalExpense = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Refresh data saat kembali ke halaman ini
  void _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<TransactionModel> list = await DbHelper().getTransactions();
    
    int inc = 0;
    int exp = 0;
    for (var item in list) {
      if (item.type == 'income') {
        inc += item.amount;
      } else {
        exp += item.amount;
      }
    }

    setState(() {
      _username = prefs.getString('username') ?? "User";
      _totalIncome = inc;
      _totalExpense = exp;
    });
  }

  // Fitur Tambahan: Logout
  void _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const LoginScreen()));
    }
  }

  // Fitur Tambahan: Redirect WA
  void _contactSupport() async {
    final Uri url = Uri.parse("https://wa.me/6281234567890");
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Halo, $_username"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout))
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CARD RINGKASAN
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text("Saldo Total", style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 5),
                    Text(
                      CurrencyFormat.convertToIdr(_totalIncome - _totalExpense, 0),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                    const Divider(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Pemasukan", style: TextStyle(color: Colors.green)),
                            Text(CurrencyFormat.convertToIdr(_totalIncome, 0), style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("Pengeluaran", style: TextStyle(color: Colors.red)),
                            Text(CurrencyFormat.convertToIdr(_totalExpense, 0), style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // MENU GRIDVIEW (Syarat GridView)
            const Text("Menu Cepat", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildMenuCard(Icons.add_circle, "Tambah Data", Colors.blue, () async {
                   await Navigator.push(context, MaterialPageRoute(builder: (context) => const FormScreen()));
                   _loadData(); // Refresh setelah tambah
                }),
                _buildMenuCard(Icons.support_agent, "Hubungi Admin", const Color.fromARGB(255, 76, 171, 79), _contactSupport),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}