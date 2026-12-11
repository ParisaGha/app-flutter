import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:prove_it/app/prove_it_app.dart';

void main() {
  test('PROVE IT! verwendet das richtige App-Widget', () {
    const app = ProveItApp();

    expect(app, isA<StatefulWidget>());
  });
}
