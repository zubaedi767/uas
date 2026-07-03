import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CrudHomeScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;

  CrudHomeScreen({this.onMenuTap});

  @override
  _CrudHomeScreenState createState() => _CrudHomeScreenState();
}

class _CrudHomeScreenState extends State<CrudHomeScreen> {
  final ApiService _apiService = ApiService();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _brandController = TextEditingController();

  String _kondisiBarang = 'Baru';
  String _kategoriBarang = 'Elektronik';
  bool _isDataValid = false;
  bool _isTermsAgreed = false;
  String _statusBarang = 'Tersedia';
  String _prioritasBarang = 'Normal';
  String _selectedBrand = '';

  final List<String> _brandList = [
    'Samsung', 'Apple', 'Sony', 'LG', 'Panasonic', 'Toshiba', 'Sharp',
    'Asus', 'Acer', 'Dell', 'HP', 'Lenovo', 'Nike', 'Adidas', 'Puma',
    'Gucci', 'Uniqlo', 'Zara', 'Indomie', 'Sari Roti', 'Aqua', 'Coca Cola',
    'Nescafe', 'Milo', 'Pilot', 'Faber Castell', 'Snowman', 'Kenko'
  ];

  final List<String> _lokasiList = [
    'Gudang A - Jakarta', 'Gudang B - Surabaya', 'Gudang C - Bandung',
    'Rak Display 1', 'Rak Display 2', 'Etalase Depan', 'Storage Room',
    'Warehouse Utara', 'Warehouse Selatan', 'Showroom Lantai 1'
  ];

  final List<Map<String, dynamic>> _kategoriOptions = [
    {'label': '📱 Elektronik', 'value': 'Elektronik', 'icon': Icons.devices},
    {'label': '👕 Pakaian', 'value': 'Pakaian', 'icon': Icons.checkroom},
    {'label': '🍔 Makanan', 'value': 'Makanan', 'icon': Icons.fastfood},
    {'label': '🥤 Minuman', 'value': 'Minuman', 'icon': Icons.local_drink},
    {'label': '✏️ ATK', 'value': 'ATK', 'icon': Icons.edit},
    {'label': '🏠 Perabotan', 'value': 'Perabotan', 'icon': Icons.chair},
    {'label': '💊 Kesehatan', 'value': 'Kesehatan', 'icon': Icons.medical_services},
    {'label': '📚 Buku', 'value': 'Buku', 'icon': Icons.book},
    {'label': '🧹 Kebersihan', 'value': 'Kebersihan', 'icon': Icons.cleaning_services},
    {'label': '🔧 Tools', 'value': 'Tools', 'icon': Icons.build},
    {'label': '🎮 Gaming', 'value': 'Gaming', 'icon': Icons.sports_esports},
    {'label': '📦 Lainnya', 'value': 'Lainnya', 'icon': Icons.more_horiz},
  ];

  final List<String> _satuanOptions = [
    'Pcs', 'Box', 'Pack', 'Lusin', 'Kg', 'Liter', 'Meter', 'Set', 'Unit', 'Botol'
  ];

  String _selectedSatuan = 'Pcs';
  String _selectedLokasi = 'Gudang A - Jakarta';
  String _selectedKualitas = 'Standar';

  bool _isSaving = false;
  bool _isDeleting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _brandController.dispose();
    super.dispose();
  }

  void _refreshData() {
    setState(() {});
  }

  void _showFormDialog({int? id, String? currentName, String? currentDesc}) {
    if (id != null) {
      _nameController.text = currentName!;
      _descController.text = currentDesc!;
      _brandController.text = '';
      _kondisiBarang = 'Baru';
      _kategoriBarang = 'Elektronik';
      _isDataValid = false;
      _isTermsAgreed = false;
      _statusBarang = 'Tersedia';
      _prioritasBarang = 'Normal';
      _selectedBrand = '';
      _selectedSatuan = 'Pcs';
      _selectedLokasi = 'Gudang A - Jakarta';
      _selectedKualitas = 'Standar';

      if (currentDesc!.startsWith('[')) {
        final parts = currentDesc.split('] ');
        if (parts.length >= 2) {
          _kategoriBarang = parts[0].replaceAll('[', '');
          _kondisiBarang = parts[1].replaceAll('[', '');
          _descController.text = parts.length > 2 ? parts[2] : '';
        }
      }
    } else {
      _nameController.clear();
      _descController.clear();
      _brandController.clear();
      _kondisiBarang = 'Baru';
      _kategoriBarang = 'Elektronik';
      _isDataValid = false;
      _isTermsAgreed = false;
      _statusBarang = 'Tersedia';
      _prioritasBarang = 'Normal';
      _selectedBrand = '';
      _selectedSatuan = 'Pcs';
      _selectedLokasi = 'Gudang A - Jakarta';
      _selectedKualitas = 'Standar';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.blue.shade700, Colors.blue.shade900]),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Icon(id == null ? Icons.add_shopping_cart : Icons.edit_note,
                    color: Colors.white, size: 30),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    id == null ? "TAMBAH BARANG" : "EDIT BARANG",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                if (_isSaving)
                  SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                  ),
              ],
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle("📦 Nama Barang"),
                SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: "Masukkan nama barang",
                    prefixIcon: Icon(Icons.inventory_2, color: Colors.blue.shade700),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.blue.shade700, width: 2)),
                    filled: true, fillColor: Colors.grey.shade50,
                  ),
                ),
                SizedBox(height: 15),
                _buildSectionTitle("🏷️ Merek Barang (Autocomplete)"),
                SizedBox(height: 8),
                Autocomplete<String>(
                  optionsBuilder: (textEditingValue) {
                    if (textEditingValue.text == '') return const Iterable<String>.empty();
                    return _brandList.where((option) =>
                        option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
                  },
                  onSelected: (selection) {
                    setDialogState(() {
                      _selectedBrand = selection;
                      _brandController.text = selection;
                    });
                  },
                  fieldViewBuilder:
                      (context, fieldController, fieldFocusNode, onFieldSubmitted) {
                    return TextField(
                      controller: fieldController,
                      focusNode: fieldFocusNode,
                      decoration: InputDecoration(
                        hintText: "Ketik merek barang...",
                        prefixIcon: Icon(Icons.branding_watermark, color: Colors.blue.shade700),
                        suffixIcon: _selectedBrand.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear, color: Colors.red),
                                onPressed: () {
                                  setDialogState(() {
                                    _selectedBrand = '';
                                    _brandController.clear();
                                    fieldController.clear();
                                  });
                                })
                            : null,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.blue.shade700, width: 2)),
                        filled: true,
                        fillColor: _selectedBrand.isNotEmpty
                            ? Colors.blue.shade50
                            : Colors.grey.shade50,
                      ),
                    );
                  },
                ),
                if (_selectedBrand.isNotEmpty)
                  Container(
                    margin: EdgeInsets.only(top: 8),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 16),
                        SizedBox(width: 5),
                        Text("Merek: $_selectedBrand",
                            style: TextStyle(
                                color: Colors.blue.shade700, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                SizedBox(height: 15),
                _buildSectionTitle("📂 KATEGORI (Spinner)"),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade50,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _kategoriBarang,
                      isExpanded: true,
                      icon: Icon(Icons.arrow_drop_down_circle, color: Colors.blue.shade700),
                      items: _kategoriOptions.map((option) {
                        return DropdownMenuItem<String>(
                          value: option['value'],
                          child: Row(children: [
                            Icon(option['icon'], color: Colors.blue.shade700, size: 20),
                            SizedBox(width: 10),
                            Text(option['label'], style: TextStyle(fontSize: 15)),
                          ]),
                        );
                      }).toList(),
                      onChanged: (newValue) =>
                          setDialogState(() => _kategoriBarang = newValue!),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                _buildSectionTitle("📏 SATUAN (Spinner)"),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade50,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSatuan,
                      isExpanded: true,
                      icon: Icon(Icons.straighten, color: Colors.blue.shade700),
                      items: _satuanOptions
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (newValue) =>
                          setDialogState(() => _selectedSatuan = newValue!),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                _buildSectionTitle("📍 Lokasi (Autocomplete)"),
                SizedBox(height: 8),
                Autocomplete<String>(
                  initialValue: TextEditingValue(text: _selectedLokasi),
                  optionsBuilder: (textEditingValue) {
                    if (textEditingValue.text == '') return _lokasiList;
                    return _lokasiList.where((option) =>
                        option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
                  },
                  onSelected: (selection) =>
                      setDialogState(() => _selectedLokasi = selection),
                  fieldViewBuilder:
                      (context, fieldController, fieldFocusNode, onFieldSubmitted) {
                    return TextField(
                      controller: fieldController,
                      focusNode: fieldFocusNode,
                      decoration: InputDecoration(
                        hintText: "Cari lokasi...",
                        prefixIcon: Icon(Icons.location_on, color: Colors.blue.shade700),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.blue.shade700, width: 2)),
                        filled: true, fillColor: Colors.grey.shade50,
                      ),
                    );
                  },
                ),
                SizedBox(height: 15),
                _buildSectionTitle("⭐ KUALITAS (Spinner)"),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade50,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedKualitas,
                      isExpanded: true,
                      icon: Icon(Icons.star_half, color: Colors.amber),
                      items: ['Premium', 'Standar', 'Ekonomi', 'Export Quality', 'Lokal']
                          .map((k) {
                        return DropdownMenuItem(
                          value: k,
                          child: Row(children: [
                            Icon(
                              k == 'Premium'
                                  ? Icons.diamond
                                  : k == 'Export Quality'
                                      ? Icons.flight
                                      : Icons.star_border,
                              color: k == 'Premium'
                                  ? Colors.purple
                                  : k == 'Export Quality'
                                      ? Colors.blue
                                      : Colors.orange,
                              size: 18,
                            ),
                            SizedBox(width: 10),
                            Text(k),
                          ]),
                        );
                      }).toList(),
                      onChanged: (newValue) =>
                          setDialogState(() => _selectedKualitas = newValue!),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                _buildSectionTitle("📝 Deskripsi"),
                SizedBox(height: 8),
                TextField(
                  controller: _descController, maxLines: 2,
                  decoration: InputDecoration(
                    hintText: "Tambahkan deskripsi",
                    prefixIcon: Icon(Icons.description, color: Colors.blue.shade700),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.blue.shade700, width: 2)),
                    filled: true, fillColor: Colors.grey.shade50,
                  ),
                ),
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle("🔍 KONDISI BARANG (Radio Button)"),
                      RadioListTile<String>(
                        title: Text("Baru", style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Belum pernah dipakai"),
                        value: 'Baru', groupValue: _kondisiBarang,
                        onChanged: (v) => setDialogState(() => _kondisiBarang = v!),
                        activeColor: Colors.blue.shade700,
                        tileColor: _kondisiBarang == 'Baru' ? Colors.blue.shade100 : null,
                      ),
                      RadioListTile<String>(
                        title: Text("Bekas", style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Sudah pernah dipakai"),
                        value: 'Bekas', groupValue: _kondisiBarang,
                        onChanged: (v) => setDialogState(() => _kondisiBarang = v!),
                        activeColor: Colors.blue.shade700,
                        tileColor: _kondisiBarang == 'Bekas' ? Colors.blue.shade100 : null,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 15),
                Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle("📊 STATUS BARANG (Radio Button)"),
                      ...['Tersedia', 'Dipinjam', 'Maintenance'].map((status) {
                        return RadioListTile<String>(
                          title: Row(children: [
                            Icon(
                              status == 'Tersedia'
                                  ? Icons.check_circle
                                  : status == 'Dipinjam'
                                      ? Icons.arrow_circle_right
                                      : Icons.build,
                              color: status == 'Tersedia'
                                  ? Colors.green
                                  : status == 'Dipinjam'
                                      ? Colors.orange
                                      : Colors.red,
                            ),
                            SizedBox(width: 10),
                            Text(status, style: TextStyle(fontWeight: FontWeight.bold)),
                          ]),
                          value: status, groupValue: _statusBarang,
                          onChanged: (v) => setDialogState(() => _statusBarang = v!),
                          activeColor: Colors.green.shade700,
                          tileColor: _statusBarang == status ? Colors.green.shade100 : null,
                        );
                      }).toList(),
                    ],
                  ),
                ),
                SizedBox(height: 15),
                Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle("⚡ PRIORITAS (Radio Button)"),
                      SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        children: ['Tinggi', 'Normal', 'Rendah'].map((p) {
                          return ChoiceChip(
                            label: Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(
                                p == 'Tinggi'
                                    ? Icons.arrow_upward
                                    : p == 'Normal'
                                        ? Icons.remove
                                        : Icons.arrow_downward,
                                size: 16,
                                color: _prioritasBarang == p
                                    ? Colors.white
                                    : Colors.grey.shade700,
                              ),
                              SizedBox(width: 5), Text(p),
                            ]),
                            selected: _prioritasBarang == p,
                            onSelected: (s) => setDialogState(() => _prioritasBarang = p),
                            selectedColor: Colors.orange.shade700,
                            backgroundColor: Colors.white,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isDataValid
                          ? [Colors.green.shade50, Colors.green.shade100]
                          : [Colors.red.shade50, Colors.red.shade100],
                    ),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                        color: _isDataValid ? Colors.green : Colors.red, width: 2),
                  ),
                  child: CheckboxListTile(
                    title: Text("Saya menyatakan data barang sudah benar",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _isDataValid
                                ? Colors.green.shade700
                                : Colors.red.shade700)),
                    subtitle: Text(
                        _isDataValid ? "Data tervalidasi ✓" : "Harap centang untuk konfirmasi",
                        style: TextStyle(
                            color: _isDataValid
                                ? Colors.green.shade600
                                : Colors.red.shade600,
                            fontSize: 12)),
                    value: _isDataValid,
                    onChanged: (v) => setDialogState(() => _isDataValid = v!),
                    activeColor: Colors.green, checkColor: Colors.white,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ),
                SizedBox(height: 15),
                Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.purple.shade200),
                  ),
                  child: CheckboxListTile(
                    title: Text("Saya setuju dengan syarat dan ketentuan",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.purple.shade700)),
                    subtitle: Text("Dengan mencentang, Anda menyetujui kebijakan kami",
                        style: TextStyle(fontSize: 11, color: Colors.purple.shade500)),
                    value: _isTermsAgreed,
                    onChanged: (v) => setDialogState(() => _isTermsAgreed = v!),
                    activeColor: Colors.purple, checkColor: Colors.white,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: _isSaving ? null : () => Navigator.pop(context),
              icon: Icon(Icons.close, color: Colors.red),
              label: Text("BATAL", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton.icon(
              onPressed: (_isDataValid && _isTermsAgreed && !_isSaving)
                  ? () async {
                      setDialogState(() => _isSaving = true);
                      String fullDescription = "[$_kategoriBarang] [$_kondisiBarang] "
                          "[Status: $_statusBarang] [Prioritas: $_prioritasBarang] "
                          "[Merek: $_selectedBrand] [Satuan: $_selectedSatuan] "
                          "[Lokasi: $_selectedLokasi] [Kualitas: $_selectedKualitas] "
                          "${_descController.text}";
                      await Future.delayed(Duration(seconds: 1));
                      bool success = id == null
                          ? await _apiService.addProduct(_nameController.text, fullDescription)
                          : await _apiService.updateProduct(id, _nameController.text, fullDescription);
                      setDialogState(() => _isSaving = false);
                      if (success) {
                        _refreshData();
                        Navigator.pop(context);
                        _showSuccessDialog(id == null
                            ? "Barang berhasil ditambahkan! 🎉"
                            : "Barang berhasil diupdate! ✨");
                      }
                    }
                  : null,
              icon: _isSaving
                  ? SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                  : Icon(Icons.save),
              label: Text(_isSaving ? "MENYIMPAN..." : "SIMPAN",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(int itemId, String itemName) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: Column(children: [
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.red.shade50),
              child: Icon(Icons.warning_amber_rounded, color: Colors.red, size: 50),
            ),
            SizedBox(height: 15),
            Text("KONFIRMASI HAPUS",
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.red.shade700, fontSize: 20)),
          ]),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text("Apakah Anda yakin ingin menghapus?", textAlign: TextAlign.center),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
              child: Text("\"$itemName\"",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.red.shade700)),
            ),
            if (_isDeleting) ...[
              SizedBox(height: 15),
              Center(
                  child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.red))),
              Text("Menghapus...", style: TextStyle(color: Colors.red.shade700)),
            ],
          ]),
          actions: [
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isDeleting ? null : () => Navigator.pop(context),
                  icon: Icon(Icons.close), label: Text("BATAL"),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isDeleting
                      ? null
                      : () async {
                          setDialogState(() => _isDeleting = true);
                          await Future.delayed(Duration(seconds: 1));
                          bool success = await _apiService.deleteProduct(itemId);
                          setDialogState(() => _isDeleting = false);
                          if (success) {
                            Navigator.pop(context);
                            _refreshData();
                            _showSuccessDialog("Barang berhasil dihapus! 🗑️");
                          }
                        },
                  icon: _isDeleting
                      ? SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                      : Icon(Icons.delete),
                  label: Text(_isDeleting ? "MENGHAPUS..." : "HAPUS"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red, foregroundColor: Colors.white),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(children: [
          Icon(Icons.check_circle, color: Colors.green, size: 60),
          SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold)),
        ]),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, foregroundColor: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(children: [
      Container(
        width: 4, height: 20,
        decoration: BoxDecoration(
            color: Colors.blue.shade700, borderRadius: BorderRadius.circular(2)),
      ),
      SizedBox(width: 8),
      Text(title,
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FutureBuilder<List<dynamic>>(
          future: _apiService.fetchProducts(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                SizedBox(
                    width: 60, height: 60,
                    child: CircularProgressIndicator(
                        strokeWidth: 4,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700))),
                SizedBox(height: 20),
                Text("Memuat data...", style: TextStyle(color: Colors.grey.shade600)),
              ]));
            }
            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.inbox_outlined, size: 100, color: Colors.grey.shade400),
                SizedBox(height: 20),
                Text("Belum ada data",
                    style: TextStyle(fontSize: 20, color: Colors.grey.shade600)),
                Text("Tekan tombol + untuk menambah barang"),
              ]));
            }
            var products = snapshot.data!;
            return ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, index) {
                var item = products[index];
                final int itemId =
                    item['id'] is String ? int.parse(item['id']) : item['id'];
                String category = 'Lainnya', condition = '',
                    desc = item['description'] ?? '';
                if (desc.startsWith('[')) {
                  final parts = desc.split('] ');
                  if (parts.length >= 2) {
                    category = parts[0].replaceAll('[', '');
                    condition = parts[1].replaceAll('[', '');
                    desc = parts.length > 2 ? parts[2] : '';
                  }
                }
                return Card(
                  margin: EdgeInsets.only(bottom: 12), elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(15),
                    leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: Icon(Icons.inventory, color: Colors.blue.shade700)),
                    title: Text(item['name'] ?? '',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(desc, maxLines: 1, overflow: TextOverflow.ellipsis),
                      SizedBox(height: 5),
                      Row(children: [
                        Chip(
                            label: Text(category, style: TextStyle(fontSize: 10)),
                            backgroundColor: Colors.blue.shade50),
                        if (condition.isNotEmpty) ...[
                          SizedBox(width: 5),
                          Chip(
                              label: Text(condition, style: TextStyle(fontSize: 10)),
                              backgroundColor: condition == 'Baru'
                                  ? Colors.green.shade50
                                  : Colors.orange.shade50),
                        ],
                      ]),
                    ]),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showFormDialog(
                              id: itemId,
                              currentName: item['name'],
                              currentDesc: item['description'])),
                      IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _showDeleteDialog(itemId, item['name'])),
                    ]),
                  ),
                );
              },
            );
          },
        ),
        Positioned(
          bottom: 20, right: 20,
          child: FloatingActionButton.extended(
            onPressed: () => _showFormDialog(),
            icon: Icon(Icons.add), label: Text("Tambah Barang"),
            backgroundColor: Colors.blue.shade700,
          ),
        ),
      ],
    );
  }
}