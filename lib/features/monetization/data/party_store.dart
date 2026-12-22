import 'package:flutter/foundation.dart';
import 'package:prove_it/features/account/data/party_account.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;

/// Facade over RevenueCat in-app purchases.
///
/// [access] is an Observer (`ValueNotifier`): widgets listen to it and rebuild
/// as soon as an entitlement changes. The getters such as [hasPlus] answer
/// which features are unlocked.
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

  /// Whether the user already has everything [productId] would unlock.
  ///
  /// Plus contains all other products, so nothing is left to buy with it.
  static bool owns(String productId) =>
      hasPlus ||
      (productId.startsWith(adFree) && removesAds) ||
      (productId.startsWith(friendsPack) && hasFriendsPack);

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
