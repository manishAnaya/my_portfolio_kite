import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/app_constants.dart';
import '../../../core/models/holding_model.dart';
import '../../../core/providers/portfolio_providers.dart';

// ── Analysis types ────────────────────────────────────────────────────────────

enum AnalysisType {
  portfolioHealth,
  diversification,
  riskAssessment,
  rebalanceSuggestions,
}

extension AnalysisTypeX on AnalysisType {
  String get title => switch (this) {
    AnalysisType.portfolioHealth      => '📊  Portfolio Health Report',
    AnalysisType.diversification      => '🥧  Diversification Review',
    AnalysisType.riskAssessment       => '🛡️  Risk Assessment',
    AnalysisType.rebalanceSuggestions => '⚖️  Rebalancing Suggestions',
  };

  String get subtitle => switch (this) {
    AnalysisType.portfolioHealth      => 'Winners, losers & overall verdict',
    AnalysisType.diversification      => 'Sector spread & concentration risks',
    AnalysisType.riskAssessment       => 'Volatility, loss positions & risk rating',
    AnalysisType.rebalanceSuggestions => 'What to book, average, exit or resize',
  };

  String get loadingMessage => switch (this) {
    AnalysisType.portfolioHealth      => 'Checking portfolio health…',
    AnalysisType.diversification      => 'Mapping sector distribution…',
    AnalysisType.riskAssessment       => 'Assessing risk exposure…',
    AnalysisType.rebalanceSuggestions => 'Crafting rebalancing plan…',
  };
}

// ── State ─────────────────────────────────────────────────────────────────────

class AiAnalysisState {
  final bool          isLoading;
  final AnalysisType? type;
  final String?       result;
  final String?       error;

  const AiAnalysisState({
    this.isLoading = false,
    this.type,
    this.result,
    this.error,
  });

  AiAnalysisState copyWith({
    bool?          isLoading,
    AnalysisType?  type,
    String?        result,
    String?        error,
  }) => AiAnalysisState(
    isLoading: isLoading ?? this.isLoading,
    type:      type      ?? this.type,
    result:    result    ?? this.result,
    error:     error     ?? this.error,
  );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class AiAnalysisNotifier extends StateNotifier<AiAnalysisState> {
  AiAnalysisNotifier() : super(const AiAnalysisState());

  Future<void> analyse({
    required AnalysisType    type,
    required List<Holding>   holdings,
    required PortfolioSummary summary,
  }) async {
    state = AiAnalysisState(isLoading: true, type: type);
    try {
      final prompt = _buildPrompt(type, holdings, summary);
      final result = await _callClaude(prompt);
      state = AiAnalysisState(type: type, result: result);
    } catch (e) {
      state = AiAnalysisState(type: type, error: e.toString());
    }
  }

  void reset() => state = const AiAnalysisState();

  // ── Prompt builders ────────────────────────────────────────────────────────

  String _buildPrompt(
    AnalysisType type,
    List<Holding> holdings,
    PortfolioSummary summary,
  ) {
    final holdingsJson = jsonEncode(holdings.map((h) => {
      'symbol':           h.tradingsymbol,
      'exchange':         h.exchange,
      'quantity':         h.quantity,
      'avg_price':        h.averagePrice,
      'current_price':    h.lastPrice,
      'invested':         h.investedValue,
      'current_value':    h.currentValue,
      'pnl':              h.pnl,
      'pnl_percent':      h.pnlPercent,
      'day_change_pct':   h.dayChangePercent,
    }).toList());

    final context = '''
Portfolio Summary:
- Total Invested  : ₹${summary.totalInvested.toStringAsFixed(0)}
- Current Value   : ₹${summary.totalCurrent.toStringAsFixed(0)}
- Total P&L       : ₹${summary.totalPnl.toStringAsFixed(0)} (${summary.totalPnlPercent.toStringAsFixed(2)}%)
- Today P&L       : ₹${summary.todaysPnl.toStringAsFixed(0)}
- Holdings Count  : ${summary.holdingsCount}

Holdings (JSON):
$holdingsJson
''';

    return switch (type) {
      AnalysisType.portfolioHealth => '''
$context
You are a seasoned Indian stock market analyst. Give a concise portfolio health report covering:
1. Overall performance assessment
2. Top 3 winners and top 3 losers
3. Concentration risk (any single stock > 20% of portfolio?)
4. Today's performance summary
5. Verdict: Healthy / Needs Attention / At Risk — with one-line reason

Keep it crisp and actionable. Format in clean numbered sections. Use ₹ for amounts.''',

      AnalysisType.diversification => '''
$context
You are a portfolio strategist specialising in Indian equities. Analyse diversification:
1. Identify likely sectors based on NSE/BSE stock names
2. Highlight any over-concentration (sector > 30% of portfolio)
3. Note any missing major sectors for a balanced Indian equity portfolio
4. Suggest 2–3 specific sectors or stock types to consider
5. Comment on large-cap vs mid-cap vs small-cap balance if inferrable

Be specific to Indian markets. Keep it practical and concise.''',

      AnalysisType.riskAssessment => '''
$context
You are a risk analyst for Indian retail equity investors. Assess the risk profile:
1. Identify the 3 highest-risk positions (volatile, in deep loss, or oversized)
2. Flag any positions with unrealised loss > 15%
3. Estimate overall portfolio risk level: Low / Medium / High / Very High
4. Liquidity risk assessment (any illiquid mid/small-caps?)
5. One key risk mitigation action to consider

Tailor to SEBI guidelines and Indian market context.''',

      AnalysisType.rebalanceSuggestions => '''
$context
You are a portfolio rebalancing advisor for Indian markets. Give actionable suggestions:
1. Stocks to consider booking profits on (up > 30% AND large position weight)
2. Fundamentally sound stocks that are in loss — averaging opportunity?
3. Any stocks to consider exiting (consistently underperforming sector)
4. Position sizing: any single stock taking too large a share?
5. One specific action to take this week

End with: "⚠️ These are educational suggestions only and not SEBI-registered investment advice. Always consult a registered advisor before acting."''',
    };
  }

  // ── Claude API call ────────────────────────────────────────────────────────

  Future<String> _callClaude(String prompt) async {
    final response = await http.post(
      Uri.parse('https://api.anthropic.com/v1/messages'),
      headers: {
        'Content-Type':      'application/json',
        'x-api-key':         kClaudeApiKey,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode({
        'model':      kClaudeModel,
        'max_tokens': kClaudeMaxTokens,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final content = data['content'] as List<dynamic>;
      return content
          .whereType<Map<String, dynamic>>()
          .where((b) => b['type'] == 'text')
          .map((b) => b['text'] as String)
          .join('\n');
    }

    throw Exception('Claude API error ${response.statusCode}: ${response.body}');
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final aiAnalysisProvider =
    StateNotifierProvider<AiAnalysisNotifier, AiAnalysisState>(
  (_) => AiAnalysisNotifier(),
);
