import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  // pre-populate sample data
  ProductStore.initSample();
  OrderStore.initSample();
  runApp(const CreativeDigitalApp());
}

class CreativeDigitalApp extends StatelessWidget {
  const CreativeDigitalApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Creative Digital Printing',
      theme: ThemeData.dark().copyWith(
        colorScheme: ThemeData.dark().colorScheme.copyWith(secondary: Colors.amber),
        scaffoldBackgroundColor: const Color(0xFF121212),
        textTheme: ThemeData.dark().textTheme,
      ),
      home: const EntryPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ENTRY PAGE: pilih role (demo)
class EntryPage extends StatelessWidget {
  const EntryPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Creative Digital Printing')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // App icon (from assets)
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 8)],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/logo/app_icon.png', fit: BoxFit.cover, errorBuilder: (_, __, ___) {
                    return Container(color: Colors.amber, child: const Center(child: Text('CD', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))));
                  }),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Selamat Datang', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Creative Digital Printing — One Stop Printing', textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.person),
                label: const Text('Masuk sebagai Customer'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HomePage(role: UserRole.customer))),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.admin_panel_settings),
                label: const Text('Masuk sebagai Admin'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HomePage(role: UserRole.admin))),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum UserRole { admin, customer }

// -----------------------------
// MODELS & GLOBAL STORES
// -----------------------------
class Product {
  String id;
  String name;
  String description;
  double price;
  String? imageUrl; // optional, can be asset path or network URL

  Product({required this.id, required this.name, required this.description, required this.price, this.imageUrl});
}

class Order {
  String id;
  String customerName;
  String phone;
  String address;
  String email;
  Product product;
  int quantity;
  String notes;
  DateTime createdAt;

  Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.email,
    required this.product,
    required this.quantity,
    required this.notes,
    required this.createdAt,
  });
}

/// ProductStore: global in-memory product list (admin can modify)
class ProductStore {
  static final List<Product> products = [];

  static void initSample() {
    if (products.isNotEmpty) return;
    products.addAll([
      Product(id: 'p1', name: 'Banner', description: 'Banner ukuran custom, outdoor/indoor.', price: 50000, imageUrl: null),
      Product(id: 'p2', name: 'Brosur', description: 'Cetak brosur A4/A5, laminated.', price: 2000, imageUrl: null),
      Product(id: 'p3', name: 'Cetak A3', description: 'Cetak kertas A3 full color.', price: 5000, imageUrl: null),
    ]);
  }

  static void add(Product p) => products.insert(0, p);
  static void update(Product p) {
    final idx = products.indexWhere((x) => x.id == p.id);
    if (idx >= 0) products[idx] = p;
  }

  static void remove(String id) => products.removeWhere((p) => p.id == id);
}

/// OrderStore: global in-memory orders
class OrderStore {
  static final List<Order> orders = [];

  static void initSample() {
    if (orders.isNotEmpty) return;
    // create one sample order for demo
    if (ProductStore.products.isNotEmpty) {
      orders.add(Order(
        id: 'o1',
        customerName: 'Budi',
        phone: '081234567890',
        address: 'Jl. Contoh No.1',
        email: 'budi@mail.com',
        product: ProductStore.products.first,
        quantity: 2,
        notes: 'Cek kualitas tinta',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ));
    }
  }

  static void add(Order o) => orders.insert(0, o);
  static List<Order> all() => orders;
  static double totalRevenue() => orders.fold(0, (prev, o) => prev + o.product.price * o.quantity);
}

// -----------------------------
// HOME PAGE (role-based)
// -----------------------------
class HomePage extends StatefulWidget {
  final UserRole role;
  const HomePage({Key? key, required this.role}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // uses ProductStore & OrderStore

  void _openOrderForm(Product p) async {
    final Order? created = await Navigator.of(context).push<Order?>(
      MaterialPageRoute(builder: (_) => OrderFormPage(product: p)),
    );
    if (created != null) {
      OrderStore.add(created);
      setState(() {}); // refresh home counts
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order berhasil dibuat')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.role == UserRole.admin;
    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'Admin Dashboard' : 'Creative Digital Printing'),
      ),
      drawer: isAdmin ? AdminDrawer(onNavigate: () => setState(() {})) : null,
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const BusinessCardCompact(),
          const SizedBox(height: 12),
          _buildHeader('Layanan Kami'),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ProductStore.products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.86, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemBuilder: (context, idx) {
              final p = ProductStore.products[idx];
              return ServiceCardDark(
                service: p,
                onOrder: () => _openOrderForm(p),
                onLongPress: isAdmin
                    ? () async {
                        // admin quick edit
                        await showDialog(
                          context: context,
                          builder: (_) => ProductEditDialog(product: p),
                        );
                        setState(() {});
                      }
                    : null,
              );
            },
          ),
          const SizedBox(height: 18),
          _buildHeader('Tentang Usaha'),
          const SizedBox(height: 8),
          const Text(
            '''Creative Digital Printing adalah usaha yang bergerak di bidang percetakan digital.
Alamat: Kh Ahmad Dahlan, Kebondalem Pemalang
Telepon: 081329620262
Email: creativedigitalpemalang@gmail.com''',
          ),
          const SizedBox(height: 14),
          Center(child: Text('Total pesanan: ${OrderStore.orders.length}', style: const TextStyle(color: Colors.white54))),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () async {
                // buka admin panel tambah produk
                final created = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const AdminPanelPage()));
                if (created == true) setState(() {});
              },
              child: const Icon(Icons.admin_panel_settings),
              tooltip: 'Admin Panel',
            )
          : null,
    );
  }

  Widget _buildHeader(String title) => Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600));
}

// -----------------------------
// ADMIN DRAWER & PANEL
// -----------------------------
class AdminDrawer extends StatelessWidget {
  final VoidCallback onNavigate;
  const AdminDrawer({Key? key, required this.onNavigate}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            DrawerHeader(
              child: Row(
                children: [
                  Container(width: 56, height: 56, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.amber), child: const Center(child: Text('CD', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)))), 
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Admin — Creative Digital', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                ],
              ),
            ),
            ListTile(leading: const Icon(Icons.dashboard), title: const Text('Dashboard'), onTap: () { Navigator.of(context).pop(); onNavigate(); }),
            ListTile(leading: const Icon(Icons.inventory_2), title: const Text('Kelola Produk'), onTap: () { Navigator.of(context).pop(); Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProductManagementPage())).then((_) => onNavigate()); }),
            ListTile(leading: const Icon(Icons.receipt_long), title: const Text('Laporan Pesanan'), onTap: () { Navigator.of(context).pop(); Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrdersReportPage())).then((_) => onNavigate()); }),
            const Spacer(),
            ListTile(leading: const Icon(Icons.logout), title: const Text('Logout'), onTap: () { Navigator.of(context).popUntil((route) => route.isFirst); }),
          ],
        ),
      ),
    );
  }
}

// Admin panel page (entry)
class AdminPanelPage extends StatelessWidget {
  const AdminPanelPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            ListTile(leading: const Icon(Icons.inventory_2), title: const Text('Kelola Produk'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProductManagementPage()))),
            ListTile(leading: const Icon(Icons.receipt_long), title: const Text('Laporan Pesanan'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrdersReportPage()))),
          ],
        ),
      ),
    );
  }
}

// -----------------------------
// PRODUCT MANAGEMENT PAGES
// -----------------------------
class ProductManagementPage extends StatefulWidget {
  const ProductManagementPage({Key? key}) : super(key: key);

  @override
  State<ProductManagementPage> createState() => _ProductManagementPageState();
}

class _ProductManagementPageState extends State<ProductManagementPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Produk')),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: ProductStore.products.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, idx) {
          final p = ProductStore.products[idx];
          return Card(
            color: const Color(0xFF232323),
            child: ListTile(
              leading: Container(width: 56, height: 56, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.white10), child: p.imageUrl != null ? Image.network(p.imageUrl!, fit: BoxFit.cover) : const Center(child: Icon(Icons.image))),
              title: Text(p.name),
              subtitle: Text('Rp ${p.price.toStringAsFixed(0)}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.edit), onPressed: () async {
                  await showDialog(context: context, builder: (_) => ProductEditDialog(product: p));
                  setState(() {});
                }),
                IconButton(icon: const Icon(Icons.delete), onPressed: () {
                  showDialog(context: context, builder: (_) => AlertDialog(
                    title: const Text('Hapus Produk'),
                    content: Text('Hapus ${p.name}?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
                      TextButton(onPressed: () { ProductStore.remove(p.id); Navigator.of(context).pop(); setState(() {}); }, child: const Text('Hapus')),
                    ],
                  ));
                }),
              ]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await showDialog(context: context, builder: (_) => ProductAddDialog());
          setState(() {});
        },
      ),
    );
  }
}

class ProductAddDialog extends StatefulWidget {
  const ProductAddDialog({Key? key}) : super(key: key);
  @override
  State<ProductAddDialog> createState() => _ProductAddDialogState();
}

class _ProductAddDialogState extends State<ProductAddDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _img = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Produk'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Nama produk'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Isi nama' : null),
            const SizedBox(height: 8),
            TextFormField(controller: _desc, decoration: const InputDecoration(labelText: 'Deskripsi')),
            const SizedBox(height: 8),
            TextFormField(controller: _price, decoration: const InputDecoration(labelText: 'Harga dasar'), keyboardType: TextInputType.number, validator: (v) => (v == null || double.tryParse(v) == null) ? 'Isi angka' : null),
            const SizedBox(height: 8),
            TextFormField(controller: _img, decoration: const InputDecoration(labelText: 'Gambar (URL atau kosong)')),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                final id = 'p${math.Random().nextInt(999999)}';
                ProductStore.add(Product(id: id, name: _name.text.trim(), description: _desc.text.trim(), price: double.parse(_price.text.trim()), imageUrl: _img.text.trim().isEmpty ? null : _img.text.trim()));
                Navigator.of(context).pop();
              }, child: const Text('Simpan')),
            ])
          ]),
        ),
      ),
    );
  }
}

class ProductEditDialog extends StatefulWidget {
  final Product product;
  const ProductEditDialog({Key? key, required this.product}) : super(key: key);

  @override
  State<ProductEditDialog> createState() => _ProductEditDialogState();
}

class _ProductEditDialogState extends State<ProductEditDialog> {
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _price;
  late final TextEditingController _img;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.product.name);
    _desc = TextEditingController(text: widget.product.description);
    _price = TextEditingController(text: widget.product.price.toString());
    _img = TextEditingController(text: widget.product.imageUrl ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Produk'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Nama produk')),
          const SizedBox(height: 8),
          TextFormField(controller: _desc, decoration: const InputDecoration(labelText: 'Deskripsi')),
          const SizedBox(height: 8),
          TextFormField(controller: _price, decoration: const InputDecoration(labelText: 'Harga dasar'), keyboardType: TextInputType.number),
          const SizedBox(height: 8),
          TextFormField(controller: _img, decoration: const InputDecoration(labelText: 'Gambar (URL atau kosong)')),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: () {
              final p = Product(id: widget.product.id, name: _name.text.trim(), description: _desc.text.trim(), price: double.tryParse(_price.text.trim()) ?? widget.product.price, imageUrl: _img.text.trim().isEmpty ? null : _img.text.trim());
              ProductStore.update(p);
              Navigator.of(context).pop();
            }, child: const Text('Simpan')),
          ])
        ]),
      ),
    );
  }
}

// -----------------------------
// ORDER REPORTS PAGE
// -----------------------------
class OrdersReportPage extends StatefulWidget {
  const OrdersReportPage({Key? key}) : super(key: key);

  @override
  State<OrdersReportPage> createState() => _OrdersReportPageState();
}

class _OrdersReportPageState extends State<OrdersReportPage> {
  DateTimeRange? filterRange;

  List<Order> get filteredOrders {
    if (filterRange == null) return OrderStore.all();
    return OrderStore.all().where((o) => o.createdAt.isAfter(filterRange!.start.subtract(const Duration(seconds: 1))) && o.createdAt.isBefore(filterRange!.end.add(const Duration(days: 1)))).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = filteredOrders;
    final total = list.fold<double>(0, (p, e) => p + e.product.price * e.quantity);
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Pesanan')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            ElevatedButton.icon(onPressed: () async {
              final r = await showDateRangePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now());
              if (r != null) setState(() { filterRange = r; });
            }, icon: const Icon(Icons.date_range), label: const Text('Filter Tanggal')),
            const SizedBox(width: 12),
            TextButton(onPressed: () { setState(() { filterRange = null; }); }, child: const Text('Reset')),
            const Spacer(),
            Text('Total: Rp ${total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          Expanded(child: list.isEmpty ? const Center(child: Text('Belum ada pesanan')) : ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, idx) {
              final o = list[idx];
              return ListTile(
                leading: Container(width: 56, height: 56, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.white10), child: o.product.imageUrl != null ? Image.network(o.product.imageUrl!, fit: BoxFit.cover) : const Icon(Icons.receipt_long)),
                title: Text('${o.customerName} — ${o.product.name}'),
                subtitle: Text('Jumlah: ${o.quantity} • ${o.createdAt.toLocal().toString().split('.').first}'),
                trailing: Text('Rp ${(o.product.price * o.quantity).toStringAsFixed(0)}', style: const TextStyle(color: Colors.amber)),
              );
            },
          )),
        ]),
      ),
    );
  }
}

// -----------------------------
// SERVICE CARD (dark grid)
// -----------------------------
class ServiceCardDark extends StatelessWidget {
  final Product service;
  final VoidCallback onOrder;
  final VoidCallback? onLongPress;
  const ServiceCardDark({Key? key, required this.service, required this.onOrder, this.onLongPress}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOrder,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF232323),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(height: 90, width: double.infinity, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(8)), child: service.imageUrl != null ? Image.network(service.imageUrl!, fit: BoxFit.cover) : Center(child: Text(service.name[0], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)))),
          const SizedBox(height: 10),
          Text(service.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Expanded(child: Text(service.description, style: const TextStyle(fontSize: 12, color: Colors.white70))),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Rp ${service.price.toStringAsFixed(0)}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w600)),
            ElevatedButton(onPressed: onOrder, child: const Text('Pesan')),
          ]),
        ]),
      ),
    );
  }
}

// -----------------------------
// ORDER FORM (customer)
// -----------------------------
class OrderFormPage extends StatefulWidget {
  final Product product;
  const OrderFormPage({Key? key, required this.product}) : super(key: key);

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  int _quantity = 1;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final newOrder = Order(
      id: 'o${math.Random().nextInt(999999)}',
      customerName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      product: widget.product,
      quantity: _quantity,
      notes: _notesCtrl.text.trim(),
      createdAt: DateTime.now(),
    );
    Navigator.of(context).pop(newOrder);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pesan: ${widget.product.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
            TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nama', border: OutlineInputBorder()), validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama diperlukan' : null),
            const SizedBox(height: 10),
            TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'No. Telepon', border: OutlineInputBorder()), validator: (v) => (v == null || v.trim().isEmpty) ? 'Telepon diperlukan' : null, keyboardType: TextInputType.phone),
            const SizedBox(height: 10),
            TextFormField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'Alamat', border: OutlineInputBorder()), maxLines: 2),
            const SizedBox(height: 10),
            TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()), keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 10),
            Row(children: [const Text('Jumlah: '), IconButton(onPressed: () => setState(() => _quantity = (_quantity > 1) ? _quantity - 1 : 1), icon: const Icon(Icons.remove)), Text('$_quantity'), IconButton(onPressed: () => setState(() => _quantity++), icon: const Icon(Icons.add))]),
            const SizedBox(height: 10),
            TextFormField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Catatan/Detail', border: OutlineInputBorder()), maxLines: 4),
            const SizedBox(height: 12),
            ElevatedButton.icon(onPressed: _submit, icon: const Icon(Icons.send), label: const Text('Kirim Pesanan')),
          ]),
        ),
      ),
    );
  }
}

// -----------------------------
// BUSINESS CARD (compact)
// -----------------------------
class BusinessCardCompact extends StatelessWidget {
  const BusinessCardCompact({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Container(width: 56, height: 56, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.amber), child: const Center(child: Text('CD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [Text('Creative Digital', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), SizedBox(height: 4), Text('Percetakan digital: banner, brosur, cetak A3, undangan, sablon, stiker', style: TextStyle(fontSize: 12))])),
        ]),
      ),
    );
  }
}
