import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;

import 'party_account.dart';

class PartyStore {
  PartyStore._();

  static final access = ValueNotifier<Set<String>>({});
  static const plus = 'plus';
  static const adFree = 'ad_free';
  static const friendsPack = 'friends_pack';

  static bool get hasPlus => access.value.contains(plus);
  static bool get savesGroups => PartyAccount.client == null || hasPlus;
  static bool get removesAds => hasPlus || access.value.contains(adFree);
  static bool get hasFriendsPack =>
      hasPlus || access.value.contains(friendsPack);

  static String get _key => kIsWeb
      ? ''
      : switch (defaultTargetPlatform) {
          TargetPlatform.android => const String.fromEnvironment(
            'REVENUECAT_ANDROID_KEY',
          ),
          TargetPlatform.iOS => const String.fromEnvironment(
            'REVENUECAT_IOS_KEY',
          ),
          _ => '',
        };
  static bool get available => _key.isNotEmpty && PartyAccount.userId != null;
  static String? _connectedUser;
  static bool _listening = false;
  static Future<void> _connection = Future.value();

  static Future<void> connect(String userId) {
    if (!available) return Future.value();
    final connection = _connection.then((_) async {
      if (PartyAccount.userId != userId) return;
      if (_connectedUser != userId) {
        access.value = {};
        if (await rc.Purchases.isConfigured) {
          await rc.Purchases.logIn(userId);
        } else {
          await rc.Purchases.configure(
            rc.PurchasesConfiguration(_key)..appUserID = userId,
          );
        }
        _connectedUser = userId;
        if (!_listening) {
          rc.Purchases.addCustomerInfoUpdateListener(_update);
          _listening = true;
        }
      }
      _update(await rc.Purchases.getCustomerInfo());
    });
    _connection = connection.then<void>(
      (_) {},
      onError: (Object error, StackTrace _) {
        debugPrint('Store connection failed: $error');
      },
    );
    return _connection;
  }

  static void _update(rc.CustomerInfo info) {
    if (_connectedUser != PartyAccount.userId) return;
    access.value = info.entitlements.active.keys.toSet();
  }

  static void clear() => access.value = {};

  static Future<List<rc.Package>> packages() async {
    final id = PartyAccount.userId;
    if (!available || id == null) return [];
    await connect(id);
    if (_connectedUser != id) throw StateError('Store not connected');
    return (await rc.Purchases.getOfferings()).current?.availablePackages ?? [];
  }

  static Future<void> buy(rc.Package package) async {
    if (_connectedUser != PartyAccount.userId) {
      throw StateError('Store not connected');
    }
    final result = await rc.Purchases.purchase(
      rc.PurchaseParams.package(package),
    );
    _update(result.customerInfo);
  }

  static Future<void> restore() async {
    if (_connectedUser != PartyAccount.userId) {
      throw StateError('Store not connected');
    }
    _update(await rc.Purchases.restorePurchases());
  }
}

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
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final offer in packages)
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () => _purchase(() => PartyStore.buy(offer)),
                    child: Text(
                      '${offer.storeProduct.title} · ${_price(offer)}',
                    ),
                  ),
              ],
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
