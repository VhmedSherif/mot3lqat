import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/security/masking_utils.dart';
import '../../../core/validators/egyptian_id_parser.dart';
import '../../../core/validators/expiry_radar.dart';
import '../../cards/data/ocr_scanner_service.dart';
import '../domain/identity_document.dart';
import 'identities_view_model.dart';

class IdentitiesScreen extends StatelessWidget {
  final IdentitiesViewModel viewModel;
  final OcrScannerService ocrService;

  const IdentitiesScreen({
    super.key,
    required this.viewModel,
    required this.ocrService,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final items = viewModel.items;

    return Scaffold(
      body: items.isEmpty
          ? Center(child: Text(loc.t('noIds')))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) => _buildIdentityCard(ctx, loc, items[i]),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddIdentitySheet(context, loc),
        icon: const Icon(Icons.badge_outlined),
        label: Text(loc.t('addId')),
      ),
    );
  }

  Widget _buildIdentityCard(BuildContext context, AppLocalizations loc, IdentityDocument doc) {
    final revealed = viewModel.isRevealed(doc.id);
    final egyptInfo = EgyptianIdParser.parse(doc.documentNumber);
    final expiryStatus = doc.expiryDate != null && doc.expiryDate!.isNotEmpty
        ? ExpiryRadar.evaluateMonthYear(doc.expiryDate!)
        : ExpiryStatus.valid;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${doc.documentType} • ${doc.countryName}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (doc.expiryDate != null && doc.expiryDate!.isNotEmpty)
                  Text(
                    expiryStatus == ExpiryStatus.expired
                        ? loc.t('expired')
                        : (expiryStatus == ExpiryStatus.expiringSoon
                            ? loc.t('expiringSoon')
                            : doc.expiryDate!),
                    style: TextStyle(
                      color: expiryStatus == ExpiryStatus.expired
                          ? Colors.redAccent
                          : const Color(0xFFE68A1E),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(doc.fullName, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              revealed ? doc.documentNumber : MaskingUtils.maskIdNumber(doc.documentNumber),
              style: const TextStyle(fontSize: 18, letterSpacing: 1.2, fontWeight: FontWeight.bold),
            ),
            if (egyptInfo != null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Chip(
                    label: Text(
                      '${loc.t('birthDate')}: ${DateFormat('yyyy-MM-dd').format(egyptInfo.birthDate)}',
                    ),
                  ),
                  Chip(
                    label: Text(
                      '${loc.t('governorate')}: ${loc.isArabic ? egyptInfo.governorateAr : egyptInfo.governorateEn}',
                    ),
                  ),
                  Chip(
                    label: Text(
                      '${loc.t('gender')}: ${egyptInfo.genderLabel(arabic: loc.isArabic)}',
                    ),
                  ),
                ],
              ),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => viewModel.toggleReveal8Seconds(doc.id),
                  icon: Icon(revealed ? Icons.visibility_off : Icons.visibility),
                  label: Text(revealed ? loc.t('hide') : loc.t('reveal8s')),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await viewModel.copySensitive(doc.documentNumber);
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
                  onPressed: () => viewModel.deleteIdentity(doc.id),
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddIdentitySheet(BuildContext context, AppLocalizations loc) async {
    final nameCtrl = TextEditingController();
    final numCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    String selectedType = loc.t('nationalId');
    String selectedCountry = 'Egypt';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final parsed = EgyptianIdParser.parse(numCtrl.text);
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
                      Text(loc.t('addId'), style: Theme.of(ctx).textTheme.titleLarge),
                      TextButton.icon(
                        onPressed: () async {
                          final raw = await ocrService.scanTextFromCamera();
                          if (raw == null) return;
                          final idMatch = RegExp(r'\b\d{14}\b').firstMatch(raw);
                          if (idMatch != null) {
                            numCtrl.text = idMatch.group(0)!;
                            setState(() {});
                          }
                        },
                        icon: const Icon(Icons.document_scanner_outlined),
                        label: Text(loc.t('scanWithOcr')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: InputDecoration(labelText: loc.t('documentType')),
                    items: [
                      DropdownMenuItem(value: loc.t('nationalId'), child: Text(loc.t('nationalId'))),
                      DropdownMenuItem(value: loc.t('passport'), child: Text(loc.t('passport'))),
                      DropdownMenuItem(value: loc.t('driverLicense'), child: Text(loc.t('driverLicense'))),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => selectedType = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${loc.t('country')}: $selectedCountry'),
                    trailing: TextButton(
                      onPressed: () => showCountryPicker(
                        context: ctx,
                        onSelect: (Country c) => setState(() => selectedCountry = c.name),
                      ),
                      child: Text(loc.t('selectCountry')),
                    ),
                  ),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(labelText: loc.t('fullName')),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: numCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: loc.t('idNumber'),
                      helperText: parsed == null
                          ? null
                          : '${loc.isArabic ? parsed.governorateAr : parsed.governorateEn} • '
                              '${DateFormat('yyyy-MM-dd').format(parsed.birthDate)} • '
                              '${parsed.genderLabel(arabic: loc.isArabic)}',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: expiryCtrl,
                    decoration: InputDecoration(labelText: loc.t('expiryDate')),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        if (numCtrl.text.trim().isEmpty) return;
                        await viewModel.addIdentity(
                          fullName: nameCtrl.text.trim(),
                          documentNumber: numCtrl.text.trim(),
                          documentType: selectedType,
                          countryName: selectedCountry,
                          expiryDate: expiryCtrl.text.trim(),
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
