import 'package:flutter/material.dart';
import 'package:prove_it/features/monetization/data/party_store.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;

/// Shop for Prove It Plus, ad-free and the "Friends & Inside Jokes" pack.
class PlusScreen extends StatefulWidget {
  const PlusScreen({super.key, required this.isGerman});
  final bool isGerman;
  @override
  State<PlusScreen> createState() => _PlusScreenState();
}

class _PlusScreenState extends State<PlusScreen> {
  late Future<List<rc.Package>> _packages = PartyStore.packages();
  bool _busy = false;
  String _t(String de, String en) => widget.isGerman ? de : en;

  Future<void> _purchase(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                'Kauf wurde nicht abgeschlossen.',
                'Purchase was not completed.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _price(rc.Package offer) {
    final period = switch (offer.packageType) {
      rc.PackageType.monthly => _t('pro Monat', 'per month'),
      rc.PackageType.annual => _t('pro Jahr', 'per year'),
      rc.PackageType.lifetime => _t('einmalig', 'one time'),
      _ => '',
    };
    return '${offer.storeProduct.priceString} $period'.trim();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Prove It Plus')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          _t(
            'Werbefrei spielen, Gruppen speichern, Statistiken und Themenpakete freischalten.',
            'Play ad-free, save groups, and unlock statistics and themed packs.',
          ),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: PartyStore.access,
          builder: (_, access, _) => Text(
            access.isEmpty
                ? _t('Gratisversion', 'Free version')
                : [
                    if (access.contains(PartyStore.plus)) 'Prove It Plus',
                    if (access.contains(PartyStore.adFree))
                      _t('Werbefrei', 'Ad-free'),
                    if (access.contains(PartyStore.friendsPack))
                      _t('Freunde & Insider', 'Friends & Inside Jokes'),
                  ].join(' · '),
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<rc.Package>>(
          future: _packages,
          builder: (_, result) {
            if (result.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (result.hasError) {
              return OutlinedButton(
                onPressed: () =>
                    setState(() => _packages = PartyStore.packages()),
                child: Text(_t('Shop erneut laden', 'Reload shop')),
              );
            }
            final packages = result.data ?? [];
            if (packages.isEmpty) {
              return Text(
                _t(
                  'Der Store ist gerade nicht verfügbar.',
                  'The store is currently unavailable.',
                ),
              );
            }
            return ValueListenableBuilder(
              valueListenable: PartyStore.access,
              builder: (_, _, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final offer in packages)
                    if (!PartyStore.owns(offer.storeProduct.identifier))
                      FilledButton(
                        onPressed: _busy
                            ? null
                            : () => _purchase(() => PartyStore.buy(offer)),
                        child: Text(
                          '${offer.storeProduct.title} · ${_price(offer)}',
                        ),
                      ),
                ],
              ),
            );
          },
        ),
        if (PartyStore.available)
          TextButton(
            onPressed: _busy ? null : () => _purchase(PartyStore.restore),
            child: Text(_t('Käufe wiederherstellen', 'Restore purchases')),
          ),
      ],
    ),
  );
}
