import 'blind_player.dart';

extension CampaignEligibility on Persona {
  bool appliesTo(String id) => this != Persona.beginner || int.parse(id) <= 30;
}
