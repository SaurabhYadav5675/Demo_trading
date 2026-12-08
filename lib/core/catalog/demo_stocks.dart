class DemoStock {
  const DemoStock({
    required this.symbol,
    required this.name,
    required this.ltpPaise,
  });

  final String symbol;
  final String name;
  final int ltpPaise;
}

/// The ten symbols used everywhere, with assignment opening prices.
abstract final class DemoStocks {
  static const all = <DemoStock>[
    DemoStock(
      symbol: 'RELIANCE',
      name: 'Reliance Industries Ltd',
      ltpPaise: 128550,
    ),
    DemoStock(
      symbol: 'TCS',
      name: 'Tata Consultancy Services Ltd',
      ltpPaise: 412000,
    ),
    DemoStock(symbol: 'INFY', name: 'Infosys Ltd', ltpPaise: 185625),
    DemoStock(symbol: 'HDFCBANK', name: 'HDFC Bank Ltd', ltpPaise: 174280),
    DemoStock(symbol: 'ICICIBANK', name: 'ICICI Bank Ltd', ltpPaise: 128840),
    DemoStock(symbol: 'SBIN', name: 'State Bank of India', ltpPaise: 82560),
    DemoStock(symbol: 'ITC', name: 'ITC Ltd', ltpPaise: 46815),
    DemoStock(symbol: 'LT', name: 'Larsen and Toubro Ltd', ltpPaise: 362500),
    DemoStock(
      symbol: 'BHARTIARTL',
      name: 'Bharti Airtel Ltd',
      ltpPaise: 164890,
    ),
    DemoStock(symbol: 'AXISBANK', name: 'Axis Bank Ltd', ltpPaise: 112435),
  ];

  static final Set<String> symbols = {for (final stock in all) stock.symbol};

  static DemoStock? find(String symbol) {
    for (final stock in all) {
      if (stock.symbol == symbol) {
        return stock;
      }
    }
    return null;
  }
}
