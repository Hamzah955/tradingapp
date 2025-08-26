enum Timeframe { m30, h1, h4, d1, w1, mo1 }

String tfToBinance(Timeframe tf) {
  switch (tf) {
    case Timeframe.m30: return '30m';
    case Timeframe.h1: return '1h';
    case Timeframe.h4: return '4h';
    case Timeframe.d1: return '1d';
    case Timeframe.w1: return '1w';
    case Timeframe.mo1: return '1M';
  }
}

String tfLabel(Timeframe tf) {
  switch (tf) {
    case Timeframe.m30: return '30m';
    case Timeframe.h1: return '1h';
    case Timeframe.h4: return '4h';
    case Timeframe.d1: return '1d';
    case Timeframe.w1: return '1w';
    case Timeframe.mo1: return '1mo';
  }
}