import 'dart:convert';
import 'package:http/http.dart' as http;

class RemoteDataService {
  static const Map<String, String> _headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
  };

  /// Fetch current stock price and metadata from Yahoo Finance.
  /// Example [symbol]: "RELIANCE.NS", "TCS.NS".
  Future<Map<String, dynamic>?> fetchStockQuote(String symbol) async {
    try {
      final url = Uri.parse('https://query1.finance.yahoo.com/v8/finance/chart/$symbol?interval=1d&range=1d');
      final response = await http.get(url, headers: _headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final result = data['chart']?['result']?[0];
        if (result != null) {
          final meta = result['meta'];
          return {
            'symbol': symbol,
            'name': meta['longName'] ?? meta['shortName'] ?? symbol,
            'price': (meta['regularMarketPrice'] as num).toDouble(),
            'high': (meta['regularMarketDayHigh'] as num?)?.toDouble() ?? 0.0,
            'low': (meta['regularMarketDayLow'] as num?)?.toDouble() ?? 0.0,
            'currency': meta['currency'] ?? 'INR',
          };
        }
      }
    } catch (e) {
      // Return null on failure
    }
    return null;
  }

  /// Fetch historical stock data.
  /// [range] can be: "1d", "5d", "1mo", "3mo", "6mo", "1y", "2y", "5y".
  Future<List<Map<String, dynamic>>> fetchStockHistory(String symbol, String range) async {
    final list = <Map<String, dynamic>>[];
    try {
      final url = Uri.parse('https://query1.finance.yahoo.com/v8/finance/chart/$symbol?range=$range&interval=1d');
      final response = await http.get(url, headers: _headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final result = data['chart']?['result']?[0];
        if (result != null) {
          final timestamps = result['timestamp'] as List<dynamic>?;
          final quotes = result['indicators']?['quote']?[0];
          final closes = quotes?['close'] as List<dynamic>?;

          if (timestamps != null && closes != null) {
            for (int i = 0; i < timestamps.length; i++) {
              if (timestamps[i] != null && closes[i] != null) {
                final date = DateTime.fromMillisecondsSinceEpoch((timestamps[i] as int) * 1000);
                list.add({
                  'date': date,
                  'price': (closes[i] as num).toDouble(),
                });
              }
            }
          }
        }
      }
    } catch (e) {
      // Return empty list on failure
    }
    return list;
  }

  /// Fetch mutual fund current NAV and historical data from mfapi.in.
  /// Example [schemeCode]: "102868".
  Future<Map<String, dynamic>?> fetchMutualFundData(String schemeCode) async {
    try {
      final url = Uri.parse('https://api.mfapi.in/mf/$schemeCode');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final meta = data['meta'];
        final historyList = data['data'] as List<dynamic>?;

        if (meta != null && historyList != null && historyList.isNotEmpty) {
          final currentNav = double.parse(historyList[0]['nav'].toString());
          return {
            'schemeCode': schemeCode,
            'name': meta['scheme_name'] ?? '',
            'fundHouse': meta['fund_house'] ?? '',
            'category': meta['scheme_category'] ?? '',
            'nav': currentNav,
            'history': historyList.map((item) {
              // Parse date "dd-MM-yyyy"
              final dateStr = item['date'] as String;
              final parts = dateStr.split('-');
              final date = DateTime(
                int.parse(parts[2]),
                int.parse(parts[1]),
                int.parse(parts[0]),
              );
              return {
                'date': date,
                'nav': double.parse(item['nav'].toString()),
              };
            }).toList(),
          };
        }
      }
    } catch (e) {
      // Return null on failure
    }
    return null;
  }

  /// Helper to search/list mutual funds matching a query.
  Future<List<Map<String, dynamic>>> searchMutualFunds(String query) async {
    final list = <Map<String, dynamic>>[];
    try {
      final url = Uri.parse('https://api.mfapi.in/mf');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final queryLower = query.toLowerCase();

        for (var item in data) {
          final name = item['schemeName'].toString();
          final code = item['schemeCode'].toString();
          if (name.toLowerCase().contains(queryLower) || code.contains(queryLower)) {
            list.add({
              'schemeCode': code,
              'name': name,
            });
            if (list.length >= 20) break; // Limit results to 20 for power-efficiency
          }
        }
      }
    } catch (e) {
      // Return empty list on failure
    }
    return list;
  }
}
