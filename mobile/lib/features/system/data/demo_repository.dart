import '../domain/system_repository.dart';

class DemoRepository implements SystemRepository {
  const DemoRepository();

  @override
  List<Service> get services => const [
    Service('Player profile', Source.simulated),
    Service('Wearable health', Source.simulated),
    Service('Camera verification', Source.simulated),
    Service('AI coaching', Source.simulated),
  ];
}
