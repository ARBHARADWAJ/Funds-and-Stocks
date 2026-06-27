import 'package:flutter/material.dart';
import 'src/repository/market_repository.dart';
import 'src/data/remote_data_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FinApp());
}

class FinApp extends StatelessWidget {
  const FinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinAlert - Stock & MF Monitor',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E676),
          brightness: Brightness.dark,
          surface: const Color(0xFF12181F),
          primary: const Color(0xFF00E676),
          secondary: const Color(0xFF00B0FF),
        ),
        scaffoldBackgroundColor: const Color(0xFF0B0E14),
        cardTheme: CardThemeData(
          color: const Color(0xFF1A222D),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF12181F),
          centerTitle: false,
          elevation: 0,
        ),
      ),
      home: const MainHomeScreen(),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;
  final MarketRepository _repository = MarketRepository();
  bool _isScanning = false;

  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
  }

  Future<void> _runMarketScan() async {
    setState(() => _isScanning = true);
    await _repository.scanAlerts();
    if (mounted) {
      setState(() => _isScanning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Market scan completed successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      AlertsListScreen(repository: _repository),
      NotificationsLogScreen(repository: _repository),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.show_chart_rounded, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 12),
            const Text(
              'FinAlert',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, letterSpacing: 0.5),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _isScanning ? null : _runMarketScan,
            tooltip: 'Scan Market Triggers',
            icon: _isScanning
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        backgroundColor: const Color(0xFF12181F),
        indicatorColor: Theme.of(context).colorScheme.primary.withAlpha(40),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.notifications_active_outlined),
            selectedIcon: Icon(Icons.notifications_active, color: Color(0xFF00E676)),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: Color(0xFF00E676)),
            label: 'Trigger Log',
          ),
        ],
      ),
    );
  }
}

class AlertsListScreen extends StatefulWidget {
  final MarketRepository repository;
  const AlertsListScreen({super.key, required this.repository});

  @override
  State<AlertsListScreen> createState() => _AlertsListScreenState();
}

class _AlertsListScreenState extends State<AlertsListScreen> {
  List<Map<String, dynamic>> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() => _isLoading = true);
    final data = await widget.repository.getAlerts();
    if (mounted) {
      setState(() {
        _alerts = data;
        _isLoading = false;
      });
    }
  }

  void _showAddAlertDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A222D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => AddAlertBottomSheet(
        onAlertAdded: () {
          _loadAlerts();
        },
        repository: widget.repository,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_alert_outlined, size: 64, color: Colors.grey.shade600),
                      const SizedBox(height: 16),
                      Text(
                        'No triggers configured',
                        style: TextStyle(fontSize: 18, color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap the + button to create stock or MF price alerts.',
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _alerts.length,
                  itemBuilder: (context, index) {
                    final alert = _alerts[index];
                    final isMf = alert['is_mutual_fund'] == 1;
                    final isActive = alert['is_active'] == 1;
                    final isAbove = alert['is_above'] == 1;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: (isMf ? Colors.purple : Colors.blue).withAlpha(30),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isMf ? Icons.pie_chart_outline : Icons.show_chart,
                                color: isMf ? Colors.purpleAccent : Colors.lightBlueAccent,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    alert['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${alert['symbol']} • Target: ₹${alert['target_price']}',
                                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        isAbove ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                        size: 14,
                                        color: isAbove ? Colors.greenAccent : Colors.orangeAccent,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isAbove ? 'Alert when Rises Above' : 'Alert when Drops Below',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isAbove ? Colors.greenAccent : Colors.orangeAccent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: isActive,
                              activeColor: const Color(0xFF00E676),
                              onChanged: (val) async {
                                await widget.repository.toggleAlertActive(alert);
                                _loadAlerts();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () async {
                                await widget.repository.deleteAlert(alert['id']);
                                _loadAlerts();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddAlertDialog,
        backgroundColor: const Color(0xFF00E676),
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Alert', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class AddAlertBottomSheet extends StatefulWidget {
  final VoidCallback onAlertAdded;
  final MarketRepository repository;
  const AddAlertBottomSheet({super.key, required this.onAlertAdded, required this.repository});

  @override
  State<AddAlertBottomSheet> createState() => _AddAlertBottomSheetState();
}

class _AddAlertBottomSheetState extends State<AddAlertBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  bool _isMutualFund = false;
  final _nameController = TextEditingController();
  final _symbolController = TextEditingController();
  final _targetPriceController = TextEditingController();
  bool _isAbove = true;
  bool _isSearching = false;
  List<Map<String, dynamic>> _searchResults = [];

  final RemoteDataService _remoteService = RemoteDataService();

  void _searchMf(String query) async {
    if (query.length < 3) return;
    setState(() => _isSearching = true);
    final results = await _remoteService.searchMutualFunds(query);
    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Create Trigger Alert',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Stock')),
                  ButtonSegment(value: true, label: Text('Mutual Fund')),
                ],
                selected: {_isMutualFund},
                onSelectionChanged: (set) {
                  setState(() {
                    _isMutualFund = set.first;
                    _searchResults.clear();
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _symbolController,
                decoration: InputDecoration(
                  labelText: _isMutualFund ? 'Scheme Code (e.g. 102868)' : 'Stock Symbol (e.g. RELIANCE.NS)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  suffixIcon: _isMutualFund
                      ? IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () => _searchMf(_symbolController.text),
                        )
                      : null,
                ),
                onChanged: (val) {
                  if (_isMutualFund && val.length >= 3) {
                    _searchMf(val);
                  }
                },
                validator: (val) => val == null || val.isEmpty ? 'Please enter a valid symbol/code' : null,
              ),
              if (_isSearching) const LinearProgressIndicator(),
              if (_searchResults.isNotEmpty)
                Container(
                  height: 150,
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12181F),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, i) {
                      final item = _searchResults[i];
                      return ListTile(
                        dense: true,
                        title: Text(item['name'], maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('Code: ${item['schemeCode']}'),
                        onTap: () {
                          setState(() {
                            _symbolController.text = item['schemeCode'];
                            _nameController.text = item['name'];
                            _searchResults.clear();
                          });
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Display Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Please enter a name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _targetPriceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Target Price / NAV (₹)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Please enter target price';
                  if (double.tryParse(val) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Trigger Condition:', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('Rises Above'),
                    selected: _isAbove,
                    onSelected: (sel) => setState(() => _isAbove = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Drops Below'),
                    selected: !_isAbove,
                    onSelected: (sel) => setState(() => _isAbove = false),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E676),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await widget.repository.addAlert(
                        name: _nameController.text.trim(),
                        symbol: _symbolController.text.trim(),
                        isMutualFund: _isMutualFund,
                        targetPrice: double.parse(_targetPriceController.text.trim()),
                        isAbove: _isAbove,
                      );
                      widget.onAlertAdded();
                      if (mounted) Navigator.pop(context);
                    }
                  },
                  child: const Text('Save Alert Trigger', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationsLogScreen extends StatefulWidget {
  final MarketRepository repository;
  const NotificationsLogScreen({super.key, required this.repository});

  @override
  State<NotificationsLogScreen> createState() => _NotificationsLogScreenState();
}

class _NotificationsLogScreenState extends State<NotificationsLogScreen> {
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);
    final data = await widget.repository.getMessages();
    if (mounted) {
      setState(() {
        _messages = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.mark_email_read_outlined, size: 64, color: Colors.grey.shade600),
                      const SizedBox(height: 16),
                      Text(
                        'No trigger notifications yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Trigger History (${_messages.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                          TextButton.icon(
                            onPressed: () async {
                              await widget.repository.clearMessages();
                              _loadMessages();
                            },
                            icon: const Icon(Icons.clear_all, size: 18, color: Colors.redAccent),
                            label: const Text('Clear All', style: TextStyle(color: Colors.redAccent)),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final timeStr = msg['timestamp'].toString().replaceAll('T', ' ').substring(0, 16);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0x3300E676),
                                child: Icon(Icons.notifications_active, color: Color(0xFF00E676)),
                              ),
                              title: Text(msg['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(msg['message']),
                                  const SizedBox(height: 4),
                                  Text(timeStr, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () async {
                                  await widget.repository.deleteMessage(msg['id']);
                                  _loadMessages();
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
