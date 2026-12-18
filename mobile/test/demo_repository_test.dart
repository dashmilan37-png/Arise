import 'package:flutter_test/flutter_test.dart';
import 'package:monarch_protocol/features/system/data/demo_repository.dart';
import 'package:monarch_protocol/features/system/domain/system_repository.dart';

void main() {
  test('demo services cannot be mistaken for live sources', () {
    final services = const DemoRepository().services;
    expect(services, hasLength(4));
    expect(services.map((item) => item.source), everyElement(Source.simulated));
  });
}
