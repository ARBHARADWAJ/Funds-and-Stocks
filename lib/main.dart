import 'package:flutter/material.dart';
import 'src/repository/market_repository.dart';
import 'src/data/remote_data_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FinApp());
}

class FinApp extends StatefulWidget {
  const FinApp({super.key});

  @override
  State<FinApp> createState() => _FinAppState();
}

class _FinAppState extends State<FinApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinAlert - Premium Stock & MF Platform',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00C853),
          brightness: Brightness.light,
          primary: const Color(0xFF00A844),
          secondary: const Color(0xFF0091EA),
          surface: const Color(0xFFF8FAFC),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.08),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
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
          elevation: 6,
          shadowColor: Colors.black.withOpacity(0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: RootNavigationContainer(onToggleTheme: _toggleTheme, themeMode: _themeMode),
    );
  }
}

class RootNavigationContainer extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;
  const RootNavigationContainer({super.key, required this.onToggleTheme, required this.themeMode});

  @override
  State<RootNavigationContainer> createState() => _RootNavigationContainerState();
}

class _RootNavigationContainerState extends State<RootNavigationContainer> {
  int _currentView = 0; // 0: Landing Page, 1: Application Dashboard

  void _navigateToDashboard() {
    setState(() => _currentView = 1);
  }

  void _navigateToLanding() {
    setState(() => _currentView = 0);
  }

  @override
  Widget build(BuildContext context) {
    return _currentView == 0
        ? LandingScreen(
            onLaunchApp: _navigateToDashboard,
            onToggleTheme: widget.onToggleTheme,
            themeMode: widget.themeMode,
          )
        : MainHomeScreen(
            onBackToLanding: _navigateToLanding,
            onToggleTheme: widget.onToggleTheme,
            themeMode: widget.themeMode,
          );
  }
}

class LandingScreen extends StatefulWidget {
  final VoidCallback onLaunchApp;
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;

  const LandingScreen({
    super.key,
    required this.onLaunchApp,
    required this.onToggleTheme,
    required this.themeMode,
  });

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  double _simulatedPrice = 2450.0;
  double _targetThreshold = 2500.0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeMode == ThemeMode.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            expandedHeight: 70,
            backgroundColor: isDark ? const Color(0xFF12181F).withOpacity(0.9) : Colors.white.withOpacity(0.9),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryColor, const Color(0xFF00B0FF)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.bolt_rounded, color: Colors.black, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  'FinAlert',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                    letterSpacing: 0.5,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                onPressed: widget.onToggleTheme,
                tooltip: 'Toggle Light/Dark Theme',
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: ElevatedButton.icon(
                  onPressed: widget.onLaunchApp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  icon: const Icon(Icons.rocket_launch_rounded, size: 18),
                  label: const Text('Open App', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                child: Column(
                  children: [
                    // Pill Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.15),
                        border: Border.all(color: primaryColor.withOpacity(0.4)),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome, size: 16, color: primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            'Next-Gen Financial Tracking & Alarms',
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Main Futuristic Heading
                    Text(
                      'Predict Curves.\nTrack Funds. Master Alarms.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width > 600 ? 48 : 32,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 650),
                      child: Text(
                        'Automated daily market triggers, mutual fund NAV scanner, and intelligent price threshold notifications engineered into a clean Material 3 experience.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Action Buttons
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: widget.onLaunchApp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 8,
                            shadowColor: primaryColor.withOpacity(0.5),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Launch App Dashboard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                            side: BorderSide(color: primaryColor.withOpacity(0.5), width: 2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text(
                            'View Documentation',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 60),

                    // Ticker Strip Showcase
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildTickerChip('RELIANCE.NS', '₹2,942.50', '+1.8%', true, isDark),
                          _buildTickerChip('TCS.NS', '₹3,810.20', '-0.4%', false, isDark),
                          _buildTickerChip('NIFTY 50', '23,501.10', '+0.95%', true, isDark),
                          _buildTickerChip('HDFCBANK.NS', '₹1,672.00', '+1.2%', true, isDark),
                          _buildTickerChip('INFY.NS', '₹1,540.80', '-1.1%', false, isDark),
                        ],
                      ),
                    ),

                    const SizedBox(height: 60),
                    const Text(
                      'Built for Ultimate Control',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Explore core capabilities designed for daily traders and mutual fund investors.',
                      style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                    ),
                    const SizedBox(height: 32),

                    // Features Grid
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final crossCount = constraints.maxWidth > 800 ? 3 : (constraints.maxWidth > 550 ? 2 : 1);
                        return GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: crossCount,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          childAspectRatio: 1.2,
                          children: [
                            _buildFeatureCard(
                              icon: Icons.pie_chart_outline_rounded,
                              iconColor: Colors.purpleAccent,
                              title: 'Mutual Fund Scanner',
                              description: 'Automated twice-daily NAV scanning for tracked scheme codes with instant alert logging.',
                              isDark: isDark,
                            ),
                            _buildFeatureCard(
                              icon: Icons.trending_up_rounded,
                              iconColor: const Color(0xFF00E676),
                              title: 'Stock Curve Analysis',
                              description: 'Real-time price monitoring integrated with mathematical trading formulas and curve models.',
                              isDark: isDark,
                            ),
                            _buildFeatureCard(
                              icon: Icons.alarm_on_rounded,
                              iconColor: const Color(0xFF00B0FF),
                              title: 'Custom Price Alarms',
                              description: 'Set custom upper and lower bound thresholds to get notified the second targets are hit.',
                              isDark: isDark,
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 60),

                    // Interactive Live Simulator Section
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.tune_rounded, color: primaryColor),
                                const SizedBox(width: 10),
                                const Text(
                                  'Interactive Trigger Simulator',
                                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Test how target thresholds dynamically trigger alarm notifications.',
                              style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                            ),
                            const SizedBox(height: 32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text('Current Market Price', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Text('₹${_simulatedPrice.toStringAsFixed(1)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                Icon(
                                  _simulatedPrice >= _targetThreshold ? Icons.check_circle_rounded : Icons.pending_rounded,
                                  size: 36,
                                  color: _simulatedPrice >= _targetThreshold ? const Color(0xFF00E676) : Colors.amber,
                                ),
                                Column(
                                  children: [
                                    Text('Your Target Alarm', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Text('₹${_targetThreshold.toStringAsFixed(1)}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Slider(
                              value: _simulatedPrice,
                              min: 2000.0,
                              max: 3000.0,
                              activeColor: primaryColor,
                              onChanged: (val) => setState(() => _simulatedPrice = val),
                            ),
                            const SizedBox(height: 12),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: _simulatedPrice >= _targetThreshold ? const Color(0x3300E676) : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _simulatedPrice >= _targetThreshold ? const Color(0xFF00E676) : Colors.grey.shade700,
                                ),
                              ),
                              child: Text(
                                _simulatedPrice >= _targetThreshold
                                    ? '🔔 ALARM TRIGGERED: Price crossed ₹${_targetThreshold.toStringAsFixed(0)} target!'
                                    : '⏳ Monitoring market ticks... Slide price to test alarm trigger.',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _simulatedPrice >= _targetThreshold ? const Color(0xFF00E676) : Colors.grey.shade400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),
                    Text('FinAlert Platform • Cross-Platform Mobile & Desktop', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTickerChip(String symbol, String price, String change, bool isPos, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A222D) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
      ),
      child: Row(
        children: [
          Text(symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(width: 12),
          Text(price, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: (isPos ? Colors.green : Colors.red).withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              change,
              style: TextStyle(color: isPos ? Colors.greenAccent : Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required bool isDark,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  final VoidCallback onBackToLanding;
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;
  const MainHomeScreen({
    super.key,
    required this.onBackToLanding,
    required this.onToggleTheme,
    required this.themeMode,
  });

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;
  final MarketRepository _repository = MarketRepository();
  bool _isScanning = false;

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
    final isDark = widget.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.home_rounded),
          onPressed: widget.onBackToLanding,
          tooltip: 'Back to Landing Page',
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.show_chart_rounded, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 10),
            const Text(
              'FinAlert Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: widget.onToggleTheme,
            tooltip: 'Toggle Theme',
          ),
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
        indicatorColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.notifications_active_outlined),
            selectedIcon: Icon(Icons.notifications_active),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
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
                                color: (isMf ? Colors.purple : Colors.blue).withOpacity(0.15),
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
                                child: Icon(Icons.notifications_active),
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
