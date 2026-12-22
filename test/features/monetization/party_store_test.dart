import 'package:flutter_test/flutter_test.dart';
import 'package:prove_it/features/monetization/data/party_store.dart';

void main() {
  tearDown(PartyStore.clear);

  test('free users can buy every product', () {
    expect(PartyStore.owns('plus_monthly'), isFalse);
    expect(PartyStore.owns('ad_free'), isFalse);
  });

  test('ad-free users can still buy Plus', () {
    PartyStore.access.value = {PartyStore.adFree};
    expect(PartyStore.owns('ad_free'), isTrue);
    expect(PartyStore.owns('plus_monthly'), isFalse);
  });

  test('Plus users have nothing left to buy', () {
    PartyStore.access.value = {PartyStore.plus};
    expect(PartyStore.owns('plus_monthly'), isTrue);
    expect(PartyStore.owns('ad_free'), isTrue);
  });
}
