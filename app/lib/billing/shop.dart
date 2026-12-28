import 'package:url_launcher/url_launcher.dart';

import '../sync/sync_api.dart';

/// How often a subscription is paid. The names are what the server expects.
enum Period { month, year }

/// A price as shown, and as a number to compare.
typedef Price = ({String label, double amount});

/// What [Shop.buy] led to.
enum Purchase {
  /// Paid. The account opens as soon as the server knows.
  done,

  /// The person changed their mind.
  cancelled,

  /// Someone else has to approve it, or the payment takes time.
  waiting,

  /// Paying goes on in the browser.
  inBrowser,
}

/// A problem while buying, worded for the person.
class ShopProblem implements Exception {
  const ShopProblem(this.message);
  final String message;
}

/// Where this device buys a subscription: the App Store, Google Play, or a
/// payment page in the browser.
abstract class Shop {
  /// Called when an account opens. [userId] is all the shop learns.
  Future<void> open(String userId);

  /// What each period costs, or null when nothing is sold here yet.
  Future<Map<Period, Price>?> prices();

  Future<Purchase> buy(Period period);

  /// Finds a subscription bought earlier with the store account of this
  /// device. Null where the server already knows everything.
  Future<void> Function()? get restore;
}

/// Computers pay by card on a page in the browser.
class BrowserShop implements Shop {
  BrowserShop(this._api, {this._launch = launchUrl});
  final SyncApi _api;
  final Future<bool> Function(Uri url) _launch;

  @override
  Future<void> open(String userId) async {}

  /// The payment page shows the final price, with any tax.
  @override
  Future<Map<Period, Price>?> prices() async => const {
    Period.month: (label: r'$9.99', amount: 9.99),
    Period.year: (label: r'$59.99', amount: 59.99),
  };

  @override
  Future<Purchase> buy(Period period) async {
    final Uri page;
    try {
      page = await _api.checkout(period.name);
    } on CheckoutRefused catch (e) {
      if (e.alreadySubscribed) return Purchase.done;
      throw const ShopProblem('Subscriptions are not open yet.');
    } on SignedOut {
      throw const ShopProblem('Sign in again first, in Profile.');
    } on SyncFailure {
      throw const ShopProblem('Connect to the internet and try again.');
    }
    if (!await _launch(page)) {
      throw const ShopProblem('The payment page could not be opened.');
    }
    return Purchase.inBrowser;
  }

  @override
  Future<void> Function()? get restore => null;
}

/// A phone app built without a store key.
class ClosedShop implements Shop {
  const ClosedShop();
  @override
  Future<void> open(String userId) async {}
  @override
  Future<Map<Period, Price>?> prices() async => null;
  @override
  Future<Purchase> buy(Period period) =>
      throw const ShopProblem('Subscriptions are not open yet.');
  @override
  Future<void> Function()? get restore => null;
}
