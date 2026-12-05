import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/security/password_generator.dart';
import '../../../core/security/password_strength_analyzer.dart';
import '../domain/password_entry.dart';
import 'passwords_view_model.dart';

class PasswordsScreen extends StatefulWidget {
  final PasswordsViewModel viewModel;

  const PasswordsScreen({super.key, required this.viewModel});

  @override
  State<PasswordsScreen> createState() => _PasswordsScreenState();
}

class _PasswordsScreenState extends State<PasswordsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.viewModel.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _categoryLabel(AppLocalizations l10n, String category) {
    switch (category) {
      case PasswordCategory.social:
        return l10n.t('catSocial');
      case PasswordCategory.banking:
        return l10n.t('catBanking');
      case PasswordCategory.work:
        return l10n.t('catWork');
      case PasswordCategory.email:
        return l10n.t('catEmail');
      case PasswordCategory.shopping:
        return l10n.t('catShopping');
      default:
        return l10n.t('catOther');
    }
  }

  Future<void> _copyWithFeedback(String value) async {
    final l10n = AppLocalizations.of(context);
    await widget.viewModel.copyValue(value);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.t('copiedAutoClear'))),
    );
  }

  Future<void> _openForm([PasswordEntry? existing]) async {
    final saved = await showDialog<PasswordEntry>(
      context: context,
      builder: (_) => _PasswordFormDialog(
        existing: existing,
        categoryLabelBuilder: (cat) =>
            _categoryLabel(AppLocalizations.of(context), cat),
      ),
    );
    if (saved != null) {
      await widget.viewModel.savePassword(saved);
    }
  }

  Future<void> _confirmDelete(PasswordEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('deletePasswordTitle')),
        content: Text(l10n.t('deletePasswordConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.t('delete')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.viewModel.deletePassword(entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final entries = vm.entries;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.t('passwordsTitle')),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add),
            label: Text(l10n.t('addPassword')),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    _HealthStatCard(
                      label: l10n.t('totalAccounts'),
                      count: vm.totalCount,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    _HealthStatCard(
                      label: l10n.t('weakPasswords'),
                      count: vm.weakCount,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 8),
                    _HealthStatCard(
                      label: l10n.t('reusedPasswords'),
                      count: vm.reusedCount,
                      color: Colors.orange,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: vm.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: l10n.t('searchPasswordsHint'),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: vm.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              vm.setSearchQuery('');
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(l10n.t('allCategories')),
                        selected: vm.selectedCategory == null && !vm.favoritesOnly,
                        onSelected: (_) {
                          vm.setCategory(null);
                          if (vm.favoritesOnly) vm.toggleFavoritesOnly();
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: const Icon(Icons.star, size: 16),
                        label: Text(l10n.t('favoritesOnly')),
                        selected: vm.favoritesOnly,
                        onSelected: (_) => vm.toggleFavoritesOnly(),
                      ),
                    ),
                    ...PasswordCategory.all.map(
                      (cat) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_categoryLabel(l10n, cat)),
                          selected: vm.selectedCategory == cat,
                          onSelected: (_) => vm.setCategory(
                            vm.selectedCategory == cat ? null : cat,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: vm.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : entries.isEmpty
                        ? Center(child: Text(l10n.t('noPasswordsYet')))
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                            itemCount: entries.length,
                            itemBuilder: (context, index) {
                              final entry = entries[index];
                              final revealed = vm.isRevealed(entry.id);
                              final strength = PasswordStrengthAnalyzer.analyze(
                                entry.password,
                              );

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  entry.title,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  entry.username,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Chip(
                                            label: Text(
                                              _categoryLabel(l10n, entry.category),
                                            ),
                                            visualDensity: VisualDensity.compact,
                                          ),
                                          IconButton(
                                            icon: Icon(
                                              entry.isFavorite
                                                  ? Icons.star
                                                  : Icons.star_border,
                                              color: entry.isFavorite
                                                  ? Colors.amber
                                                  : null,
                                            ),
                                            onPressed: () =>
                                                vm.toggleFavorite(entry),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: SelectableText(
                                              revealed
                                                  ? entry.password
                                                  : '••••••••••••',
                                              style: const TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            _strengthLabel(
                                              l10n,
                                              strength.strength,
                                            ),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: _strengthColor(
                                                strength.strength,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 4,
                                        children: [
                                          TextButton.icon(
                                            icon: Icon(
                                              revealed
                                                  ? Icons.visibility_off
                                                  : Icons.visibility,
                                              size: 18,
                                            ),
                                            label: Text(
                                              revealed
                                                  ? l10n.t('hide')
                                                  : l10n.t('reveal8s'),
                                            ),
                                            onPressed: () =>
                                                vm.toggleReveal(entry.id),
                                          ),
                                          TextButton.icon(
                                            icon: const Icon(
                                              Icons.person_outline,
                                              size: 18,
                                            ),
                                            label: Text(l10n.t('copyUsername')),
                                            onPressed: () =>
                                                _copyWithFeedback(entry.username),
                                          ),
                                          TextButton.icon(
                                            icon: const Icon(
                                              Icons.copy,
                                              size: 18,
                                            ),
                                            label: Text(l10n.t('copyPassword')),
                                            onPressed: () =>
                                                _copyWithFeedback(entry.password),
                                          ),
                                          IconButton(
                                            tooltip: l10n.t('edit'),
                                            icon: const Icon(Icons.edit_outlined),
                                            onPressed: () => _openForm(entry),
                                          ),
                                          IconButton(
                                            tooltip: l10n.t('delete'),
                                            icon: const Icon(Icons.delete_outline),
                                            onPressed: () =>
                                                _confirmDelete(entry),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HealthStatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _HealthStatCard({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordFormDialog extends StatefulWidget {
  final PasswordEntry? existing;
  final String Function(String category) categoryLabelBuilder;

  const _PasswordFormDialog({
    required this.existing,
    required this.categoryLabelBuilder,
  });

  @override
  State<_PasswordFormDialog> createState() => _PasswordFormDialogState();
}

class _PasswordFormDialogState extends State<_PasswordFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late final TextEditingController _websiteController;
  late final TextEditingController _notesController;
  late String _category;
  late bool _isFavorite;
  bool _obscurePassword = true;

  int _genLength = 16;
  bool _genUpper = true;
  bool _genLower = true;
  bool _genNumbers = true;
  bool _genSymbols = true;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _usernameController = TextEditingController(text: e?.username ?? '');
    _passwordController = TextEditingController(text: e?.password ?? '');
    _websiteController = TextEditingController(text: e?.websiteUrl ?? '');
    _notesController = TextEditingController(text: e?.notes ?? '');
    _category = e?.category ?? PasswordCategory.other;
    _isFavorite = e?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _websiteController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _generatePassword() {
    if (!_genUpper && !_genLower && !_genNumbers && !_genSymbols) {
      return;
    }
    final generated = PasswordGenerator.generate(
      length: _genLength,
      includeUppercase: _genUpper,
      includeLowercase: _genLower,
      includeNumbers: _genNumbers,
      includeSymbols: _genSymbols,
    );
    setState(() {
      _passwordController.text = generated;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final existing = widget.existing;
    final entry = PasswordEntry(
      id: existing?.id ?? now.microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      username: _usernameController.text.trim(),
      password: _passwordController.text,
      websiteUrl: _websiteController.text.trim(),
      category: _category,
      notes: _notesController.text.trim(),
      isFavorite: _isFavorite,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strength = PasswordStrengthAnalyzer.analyze(_passwordController.text);

    return AlertDialog(
      title: Text(
        widget.existing == null
            ? l10n.t('addPassword')
            : l10n.t('editPassword'),
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: l10n.t('accountTitle'),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.t('requiredField')
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: l10n.t('usernameOrEmail'),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.t('requiredField')
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.t('passwordLabel'),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                    ),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? l10n.t('requiredField')
                      : null,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: strength.score,
                  color: _strengthColor(strength.strength),
                  minHeight: 6,
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.t('passwordStrength')}: ${_strengthLabel(l10n, strength.strength)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: _strengthColor(strength.strength),
                  ),
                ),
                const SizedBox(height: 12),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(l10n.t('passwordGenerator')),
                  children: [
                    Row(
                      children: [
                        Text('${l10n.t('lengthLabel')}: $_genLength'),
                        Expanded(
                          child: Slider(
                            min: 8,
                            max: 32,
                            divisions: 24,
                            value: _genLength.toDouble(),
                            onChanged: (val) =>
                                setState(() => _genLength = val.round()),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      children: [
                        FilterChip(
                          label: Text(l10n.t('uppercaseOption')),
                          selected: _genUpper,
                          onSelected: (v) => setState(() => _genUpper = v),
                        ),
                        FilterChip(
                          label: Text(l10n.t('lowercaseOption')),
                          selected: _genLower,
                          onSelected: (v) => setState(() => _genLower = v),
                        ),
                        FilterChip(
                          label: Text(l10n.t('numbersOption')),
                          selected: _genNumbers,
                          onSelected: (v) => setState(() => _genNumbers = v),
                        ),
                        FilterChip(
                          label: Text(l10n.t('symbolsOption')),
                          selected: _genSymbols,
                          onSelected: (v) => setState(() => _genSymbols = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton.tonalIcon(
                        onPressed: _generatePassword,
                        icon: const Icon(Icons.casino),
                        label: Text(l10n.t('generatePassword')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: InputDecoration(
                    labelText: l10n.t('categoryLabel'),
                  ),
                  items: PasswordCategory.all
                      .map(
                        (cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(widget.categoryLabelBuilder(cat)),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _category = val);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _websiteController,
                  decoration: InputDecoration(
                    labelText: l10n.t('websiteUrl'),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.t('notesLabel'),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.t('favoritesOnly')),
                  value: _isFavorite,
                  onChanged: (v) => setState(() => _isFavorite = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.t('cancel')),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.t('save')),
        ),
      ],
    );
  }
}

String _strengthLabel(AppLocalizations l10n, PasswordStrength strength) {
  switch (strength) {
    case PasswordStrength.weak:
      return l10n.t('strengthWeak');
    case PasswordStrength.medium:
      return l10n.t('strengthMedium');
    case PasswordStrength.strong:
      return l10n.t('strengthStrong');
    case PasswordStrength.veryStrong:
      return l10n.t('strengthVeryStrong');
  }
}

Color _strengthColor(PasswordStrength strength) {
  switch (strength) {
    case PasswordStrength.weak:
      return Colors.red;
    case PasswordStrength.medium:
      return Colors.orange;
    case PasswordStrength.strong:
      return Colors.lightGreen;
    case PasswordStrength.veryStrong:
      return Colors.green;
  }
}
