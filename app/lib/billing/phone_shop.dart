import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart' hide Period, Price;

import '../config.dart';
import '../sync/sync_api.dart';
import 'shop.dart';

/// The shop that fits this device.
Shop shopForDevice(AppConfig config, SyncApi api) {
  // Also on a phone, a browser cannot use the phone's store.
  if (kIsWeb) return BrowserShop(api);
  final key = switch (defaultTargetPlatform) {
    TargetPlatform.iOS => config.appleShopKey,
    TargetPlatform.android => config.googleShopKey,
    _ => null,
  };
  if (key == null) return BrowserShop(api);
  // Apple and Google do not allow a phone app to sell on a page of its own.
  return key.isEmpty ? const ClosedShop() : PhoneShop(key);
}

/// Buys through the App Store or Google Play, with RevenueCat in between.
class PhoneShop implements Shop {
  PhoneShop(this._key);
  final String _key;

  String? _userId;

  @override
  Future<void> open(String userId) async {
    _userId = userId;
    // A store that cannot be reached must not keep the app from opening. It
    // is tried again when prices are shown.
    try {
      await _signIn();
    } on PlatformException catch (_) {}
  }

  Future<void> _signIn() async {
    final user = _userId!;
    if (!await Purchases.isConfigured) {
      await Purchases.configure(PurchasesConfiguration(_key)..appUserID = user);
    } else if (await Purchases.appUserID != user) {
      await Purchases.logIn(user);
    }
  }

  Future<Map<Period, Package>?> _packages() async {
    await _signIn();
    final offer = (await Purchases.getOfferings()).current;
    final month = offer?.monthly, year = offer?.annual;
    if (month == null || year == null) return null;
    return {Period.month: month, Period.year: year};
  }

  @override
  Future<Map<Period, Price>?> prices() => _worded(
    () async => {
      for (final MapEntry(:key, :value)
          in (await _packages() ?? const <Period, Package>{}).entries)
        key: (
          label: value.storeProduct.priceString,
          amount: value.storeProduct.price,
        ),
    },
  ).then((found) => found.isEmpty ? null : found);

  @override
  Future<Purchase> buy(Period period) => _worded(() async {
    final package = (await _packages())?[period];
    if (package == null) {
      throw const ShopProblem('Subscriptions are not open yet.');
    }
    try {
      await Purchases.purchase(PurchaseParams.package(package));
      return Purchase.done;
    } on PlatformException catch (e) {
      switch (PurchasesErrorHelper.getErrorCode(e)) {
        case PurchasesErrorCode.purchaseCancelledError:
          return Purchase.cancelled;
        case PurchasesErrorCode.paymentPendingError:
          return Purchase.waiting;
        case PurchasesErrorCode.productAlreadyPurchasedError:
          // Bought before, perhaps on another account of this app.
          await Purchases.restorePurchases();
          return Purchase.done;
        default:
          rethrow;
      }
    }
  });

  @override
  Future<void> Function()? get restore =>
      () => _worded(() async {
        await _signIn();
        await Purchases.restorePurchases();
      });

  Future<T> _worded<T>(Future<T> Function() work) async {
    try {
      return await work();
    } on PlatformException catch (e) {
      throw ShopProblem(switch (PurchasesErrorHelper.getErrorCode(e)) {
        PurchasesErrorCode.networkError ||
        PurchasesErrorCode.offlineConnectionError =>
          'Connect to the internet and try again.',
        PurchasesErrorCode.purchaseNotAllowedError =>
          'Purchases are switched off on this device.',
        _ =>
          'The store did not answer. Nothing was charged. Try again shortly.',
      });
    }
  }
}
