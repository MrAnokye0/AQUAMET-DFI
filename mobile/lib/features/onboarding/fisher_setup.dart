enum BoatType {
  paddle('Paddle canoe'),
  motor('Motor canoe'),
  semiIndustrial('Semi-industrial');

  const BoatType(this.label);

  final String label;
}

/// Everything collected during fisher onboarding. Saved to Firestore on Finish.
class FisherSetup {
  String name = '';
  String landingSite = '';
  String phone = '';
  String canoeName = '';
  String registration = '';
  BoatType boatType = BoatType.paddle;
  String captain = '';
  List<String> crew = [];
  Set<String> gear = {};
  Set<String> fish = {};
  List<String> customFish = [];
}