Crypto Analyzer (Flutter • Android)

Quick Start:
1) Ensure Flutter SDK is installed.
2) In this folder, run:
   flutter pub get
   flutter run -d android

Notes:
- Uses Syncfusion Charts. For full features, optionally register a license key (Community/Trial) in main.dart (commented line).
- Live chart via Binance WebSocket (kline). REST fallback via KuCoin/AlphaV for history & depth.
- Local cache with Hive (candles saved by symbol/timeframe).
- Two screens: Portfolio (mock data), Analysis (real-time chart + indicators + signals + SR/Fib + depth).
- Extend account integration by replacing MockAccountRepository with real exchange-auth code using API keys.

Signals rely on RSI(14) momentum + Support/Resistance + Fibonacci (0.5/0.618), with R:R ~1.8 and confidence from level proximity and RSI slope.