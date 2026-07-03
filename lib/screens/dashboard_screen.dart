import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'crud_home_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  int _selectedMenuIndex = 0;
  final ApiService _apiService = ApiService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  Widget _buildDashboardContent() {
    return FutureBuilder<List<dynamic>>(
      future: _apiService.fetchProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 60, height: 60,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700),
                  ),
                ),
                SizedBox(height: 20),
                Text("Memuat Dashboard...", style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
              ],
            ),
          );
        }

        int totalProduk = 0;
        int kondisiBarangBaru = 0;
        int kondisiBarangBekas = 0;
        int totalKategori = 0;
        Set<String> kategoriSet = {};

        if (snapshot.hasData && snapshot.data != null) {
          var products = snapshot.data!;
          totalProduk = products.length;

          for (var item in products) {
            String desc = item['description']?.toString() ?? '';
            if (desc.contains('[Baru]')) {
              kondisiBarangBaru++;
            } else if (desc.contains('[Bekas]')) {
              kondisiBarangBekas++;
            } else {
              kondisiBarangBaru++;
            }

            if (desc.startsWith('[')) {
              final parts = desc.split('] ');
              if (parts.isNotEmpty) {
                kategoriSet.add(parts[0].replaceAll('[', ''));
              }
            }
          }
          totalKategori = kategoriSet.length;
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
            await Future.delayed(Duration(seconds: 1));
          },
          color: Colors.blue.shade700,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              _buildDashboardHeader(),
              SizedBox(height: 25),
              _buildStatsGrid(totalProduk, kondisiBarangBaru, kondisiBarangBekas, totalKategori),
              SizedBox(height: 25),
              _buildProgressSection(totalProduk, kondisiBarangBaru, kondisiBarangBekas),
              SizedBox(height: 25),
              _buildQuickActions(),
              SizedBox(height: 25),
              _buildInfoBanner(),
              SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDashboardHeader() {
    return Container(
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1a237e), Color(0xFF0d47a1), Color(0xFF01579b)],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade900.withOpacity(0.5),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(Icons.warehouse, color: Colors.white, size: 35),
                    ),
                  );
                },
              ),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Selamat Datang! 👋", style: TextStyle(color: Colors.white70, fontSize: 14)),
                    SizedBox(height: 5),
                    Text("Sistem Manajemen Gudang",
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          Text("Monitor dan kelola stok barang Anda secara real-time",
              style: TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(int total, int baru, int bekas, int kategori) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard("Total Produk", "$total", "Items", Icons.inventory_2, Colors.blue, 0)),
            SizedBox(width: 15),
            Expanded(child: _buildStatCard("Barang Baru", "$baru", "Items", Icons.fiber_new, Colors.green, 200)),
          ],
        ),
        SizedBox(height: 15),
        Row(
          children: [
            Expanded(child: _buildStatCard("Barang Bekas", "$bekas", "Items", Icons.history, Colors.orange, 400)),
            SizedBox(width: 15),
            Expanded(child: _buildStatCard("Kategori", "$kategori", "Jenis", Icons.category, Colors.purple, 600)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, String subtitle, IconData icon, Color color, int delay) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 800 + delay),
      builder: (context, double val, child) {
        return Transform.scale(scale: val, child: child);
      },
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 15, offset: Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(height: 15),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
            Text("$title $subtitle", style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection(int total, int baru, int bekas) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Distribusi Barang", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
          SizedBox(height: 20),
          _buildProgressBar("Barang Baru", baru, total, Colors.green),
          SizedBox(height: 15),
          _buildProgressBar("Barang Bekas", bekas, total, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildProgressBar(String label, int value, int total, Color color) {
    double percentage = total > 0 ? (value / total) : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
            Text("${(percentage * 100).toStringAsFixed(1)}%", style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
        SizedBox(height: 8),
        TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: percentage),
          duration: Duration(milliseconds: 1500),
          builder: (context, double value, child) {
            return Container(
              height: 12,
              decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(10)),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [color.withOpacity(0.7), color]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Aksi Cepat", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
        SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildActionCard("Tambah Barang", Icons.add_circle_outline, Colors.blue, () {
                setState(() => _selectedMenuIndex = 1);
              }),
            ),
            SizedBox(width: 15),
            Expanded(
              child: _buildActionCard("Lihat Produk", Icons.visibility, Colors.green, () {
                setState(() => _selectedMenuIndex = 1);
              }),
            ),
            SizedBox(width: 15),
            Expanded(
              child: _buildActionCard("Laporan", Icons.assessment, Colors.purple, () {
                _showComingSoonDialog();
              }),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 10, offset: Offset(0, 5))],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(height: 10),
            Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue.shade50, Colors.blue.shade100]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.blue.shade700, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.lightbulb, color: Colors.white, size: 25),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Tips Penggunaan", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade900, fontSize: 16)),
                SizedBox(height: 5),
                Text("Buka menu navigasi untuk mengakses fitur Management Product (CRUD).",
                    style: TextStyle(color: Colors.blue.shade700, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a237e), Color(0xFF0d47a1)],
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.only(top: 50, bottom: 30, left: 20, right: 20),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value,
                        child: Container(
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.person, size: 40, color: Colors.blue.shade700),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 15),
                  Text("Administrator", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text("admin@gudang.com", style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 20),
                    _buildDrawerItem(Icons.dashboard_rounded, "Dashboard Utama", "Overview & Statistik", 0),
                    _buildDrawerItem(Icons.inventory_2, "Manajemen Produk", "CRUD Data Barang", 1),
                    Divider(indent: 20, endIndent: 20),
                    _buildDrawerItem(Icons.analytics, "Laporan", "Coming Soon", -1),
                    _buildDrawerItem(Icons.settings, "Pengaturan", "Konfigurasi", -1),
                    Spacer(),
                    Divider(indent: 20, endIndent: 20),
                    _buildDrawerItem(Icons.logout, "Logout", "Keluar dari aplikasi", -2),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, String subtitle, int menuIndex) {
    bool isSelected = _selectedMenuIndex == menuIndex;
    bool isLogout = menuIndex == -2;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue.shade50 : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? (isLogout ? Colors.red : Colors.blue.shade700) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon,
              color: isSelected ? Colors.white : (isLogout ? Colors.red : Colors.grey.shade600), size: 22),
        ),
        title: Text(title,
            style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isLogout ? Colors.red : Colors.grey.shade800)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        onTap: () {
          if (menuIndex == -2) {
            _showLogoutDialog();
          } else if (menuIndex == -1) {
            Navigator.pop(context);
            _showComingSoonDialog();
          } else {
            setState(() => _selectedMenuIndex = menuIndex);
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  void _showComingSoonDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Icon(Icons.construction, size: 60, color: Colors.orange),
            SizedBox(height: 10),
            Text("Fitur Coming Soon! 🚧", textAlign: TextAlign.center),
          ],
        ),
        content: Text("Fitur ini sedang dalam pengembangan. Tunggu update selanjutnya!", textAlign: TextAlign.center),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 10),
            Text("Konfirmasi Logout"),
          ],
        ),
        content: Text("Apakah Anda yakin ingin keluar dari aplikasi?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Batal")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
            child: Text("Logout"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.white, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _openDrawer,
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10)],
                        ),
                        child: Icon(Icons.menu, color: Colors.blue.shade700),
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedMenuIndex == 0 ? "Dashboard Utama" : "Management Product",
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                          ),
                          Text(
                            _selectedMenuIndex == 0 ? "Ringkasan inventaris" : "CRUD data barang",
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10)],
                      ),
                      child: Stack(
                        children: [
                          Icon(Icons.notifications_outlined, color: Colors.blue.shade700),
                          Positioned(
                            right: 0, top: 0,
                            child: Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _selectedMenuIndex == 0 ? _buildDashboardContent() : CrudHomeScreen(onMenuTap: _openDrawer),
              ),
            ],
          ),
        ),
      ),
      drawer: _buildDrawer(),
    );
  }
}