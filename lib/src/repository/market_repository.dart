import '../data/database_helper.dart';
import '../data/remote_data_service.dart';

class MarketRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final RemoteDataService _remoteService = RemoteDataService();

  // Fetch all alerts
  Future<List<Map<String, dynamic>>> getAlerts() => _dbHelper.queryAllAlerts();

  // Add a new alert
  Future<int> addAlert({
    required String name,
    required String symbol,
    required bool isMutualFund,
    required double targetPrice,
    required bool isAbove,
  }) {
    return _dbHelper.insertAlert({
      'name': name,
      'symbol': symbol,
      'is_mutual_fund': isMutualFund ? 1 : 0,
      'target_price': targetPrice,
      'is_above': isAbove ? 1 : 0,
      'is_active': 1,
    });
  }

  // Delete an alert
  Future<int> deleteAlert(int id) => _dbHelper.deleteAlert(id);

  // Toggle active/inactive status of an alert
  Future<int> toggleAlertActive(Map<String, dynamic> alert) {
    final updated = Map<String, dynamic>.from(alert);
    updated['is_active'] = (alert['is_active'] == 1) ? 0 : 1;
    return _dbHelper.updateAlert(updated);
  }

  // Get notifications/messages log
  Future<List<Map<String, dynamic>>> getMessages() => _dbHelper.queryAllMessages();

  // Clear messages log
  Future<void> clearMessages() => _dbHelper.clearAllMessages();

  // Delete single message
  Future<int> deleteMessage(int id) => _dbHelper.deleteMessage(id);

  /// Scan and evaluate all active alerts.
  /// Performs lightweight API lookups for target instruments.
  Future<void> scanAlerts() async {
    final activeAlerts = (await getAlerts())
        .where((alert) => alert['is_active'] == 1)
        .toList();

    for (var alert in activeAlerts) {
      final name = alert['name'] as String;
      final symbol = alert['symbol'] as String;
      final isMf = alert['is_mutual_fund'] == 1;
      final targetPrice = alert['target_price'] as double;
      final isAbove = alert['is_above'] == 1;

      double? currentPrice;

      if (isMf) {
        final mfData = await _remoteService.fetchMutualFundData(symbol);
        currentPrice = mfData?['nav'] as double?;
      } else {
        final stockData = await _remoteService.fetchStockQuote(symbol);
        currentPrice = stockData?['price'] as double?;
      }

      if (currentPrice != null) {
        bool triggered = false;
        if (isAbove && currentPrice >= targetPrice) {
          triggered = true;
        } else if (!isAbove && currentPrice <= targetPrice) {
          triggered = true;
        }

        if (triggered) {
          final direction = isAbove ? 'rose above' : 'dropped below';
          final message = '$name NAV/price is $currentPrice, which $direction your target of $targetPrice.';
          
          // Log trigger notification
          await _dbHelper.insertMessage(name, message);

          // Auto-disable alert to prevent duplicate triggers (user can toggle back on)
          final updatedAlert = Map<String, dynamic>.from(alert);
          updatedAlert['is_active'] = 0;
          await _dbHelper.updateAlert(updatedAlert);
        }
      }
    }
  }
}
