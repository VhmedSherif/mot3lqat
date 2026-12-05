import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/security/masking_utils.dart';
import '../../../core/validators/bin_detector.dart';
import '../../../core/validators/expiry_radar.dart';
import '../../../core/validators/luhn_validator.dart';
import '../data/ocr_scanner_service.dart';
import '../domain/payment_card.dart';
import 'cards_view_model.dart';

class CardsScreen extends StatelessWidget {
  final CardsViewModel viewModel;
  final OcrScannerService ocrService;

  const CardsScreen({
    super.key,
    required this.viewModel,
    required this.ocrService,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final cards = viewModel.cards;

    return Scaffold(
      body: cards.isEmpty
          ? Center(child: Text(loc.t('noCards')))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cards.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (ctx, i) => _buildCardTile(ctx, loc, cards[i]),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCardSheet(context, loc),
        icon: const Icon(Icons.add_card),
        label: Text(loc.t('addCard')),
      ),
    );
  }

  Widget _buildCardTile(BuildContext context, AppLocalizations loc, PaymentCard card) {
    final revealed = viewModel.isRevealed(card.id);
    final network = BinDetector.detectNetwork(card.cardNumber);
    final networkName = BinDetector.networkLabel(network, arabic: loc.isArabic);
    final expiryStatus = ExpiryRadar.evaluateMonthYear(card.expiryDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FlipCard(
          direction: FlipDirection.HORIZONTAL,
          front: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF1C242B), Color(0xFF2B3B47)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      card.bankName.isEmpty ? networkName : '${card.bankName} • $networkName',
                      style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                    ),
                    _expiryBadge(loc, expiryStatus),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  revealed
                      ? MaskingUtils.formatCardNumber(card.cardNumber)
                      : MaskingUtils.maskCardNumber(card.cardNumber),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(card.holderName, style: const TextStyle(color: Colors.white)),
                    Text(card.expiryDate, style: const TextStyle(color: Color(0xFFE68A1E))),
                  ],
                ),
              ],
            ),
          ),
          back: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: const Color(0xFF242E37),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 36, color: Colors.black54),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CVV: ${revealed ? (card.cvv ?? "---") : "•••"}',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Text(loc.t('tapToFlip'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: () => viewModel.toggleReveal8Seconds(card.id),
              icon: Icon(revealed ? Icons.visibility_off : Icons.visibility),
              label: Text(revealed ? loc.t('hide') : loc.t('reveal8s')),
            ),
            TextButton.icon(
              onPressed: () async {
                await viewModel.copySensitive(card.cardNumber);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(loc.t('copiedAutoClear'))),
                  );
                }
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy'),
            ),
            IconButton(
              onPressed: () => viewModel.deleteCard(card.id),
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            ),
          ],
        ),
      ],
    );
  }

  Widget _expiryBadge(AppLocalizations loc, ExpiryStatus status) {
    Color color = const Color(0xFF5B9AA0);
    String label = loc.t('valid');
    if (status == ExpiryStatus.expiringSoon) {
      color = const Color(0xFFE68A1E);
      label = loc.t('expiringSoon');
    } else if (status == ExpiryStatus.expired) {
      color = Colors.redAccent;
      label = loc.t('expired');
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withAlpha(50), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Future<void> _showAddCardSheet(BuildContext context, AppLocalizations loc) async {
    final holderCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    final cvvCtrl = TextEditingController();
    final bankCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final network = BinDetector.detectNetwork(numberCtrl.text);
          final luhnOk = numberCtrl.text.replaceAll(RegExp(r'\D'), '').length >= 12
              ? LuhnValidator.isValid(numberCtrl.text)
              : null;

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(loc.t('addCard'), style: Theme.of(ctx).textTheme.titleLarge),
                      TextButton.icon(
                        onPressed: () async {
                          final raw = await ocrService.scanTextFromCamera();
                          if (raw == null) return;
                          final cardMatch = RegExp(r'(?:\d[ -]*?){13,19}').firstMatch(raw);
                          final expMatch = RegExp(r'\b(0[1-9]|1[0-2])/\d{2}\b').firstMatch(raw);
                          if (cardMatch != null) {
                            numberCtrl.text = cardMatch.group(0)!.replaceAll(RegExp(r'\D'), '');
                          }
                          if (expMatch != null) {
                            expiryCtrl.text = expMatch.group(0)!;
                          }
                          setState(() {});
                        },
                        icon: const Icon(Icons.document_scanner_outlined),
                        label: Text(loc.t('scanWithOcr')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: bankCtrl,
                    decoration: InputDecoration(labelText: loc.t('bankName')),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: holderCtrl,
                    decoration: InputDecoration(labelText: loc.t('cardHolder')),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: numberCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: loc.t('cardNumber'),
                      helperText: '${BinDetector.networkLabel(network, arabic: loc.isArabic)}'
                          '${luhnOk == null ? "" : (luhnOk ? " • ${loc.t('luhnValid')}" : " • ${loc.t('luhnInvalid')}")}',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: expiryCtrl,
                          decoration: InputDecoration(labelText: loc.t('expiryDate')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: cvvCtrl,
                          obscureText: true,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: loc.t('cvvOptional')),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        if (numberCtrl.text.trim().isEmpty) return;
                        await viewModel.addCard(
                          holderName: holderCtrl.text.trim(),
                          cardNumber: numberCtrl.text.trim(),
                          expiryDate: expiryCtrl.text.trim(),
                          cvv: cvvCtrl.text.trim(),
                          bankName: bankCtrl.text.trim(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Text(loc.t('save')),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
