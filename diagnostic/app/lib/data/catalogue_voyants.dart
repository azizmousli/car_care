import '../models/voyant.dart';

const catalogue = <Voyant>[
  Voyant(
      "Pression d'huile",
      "Pression d'huile moteur insuffisante.",
      'urgent',
      "Niveau d'huile bas, pompe à huile ou capteur défectueux.",
      "Arrêtez-vous immédiatement, coupez le moteur et vérifiez le niveau d'huile.",
      ['huile', 'pression huile']),
  Voyant(
      'Batterie',
      'Problème de charge électrique.',
      'a_surveiller',
      'Alternateur, courroie ou batterie usée.',
      'Évitez les longs trajets et faites tester la batterie et l\'alternateur.',
      ['batterie', 'alternateur', 'charge']),
  Voyant(
      'Température moteur',
      'Surchauffe du moteur.',
      'urgent',
      'Manque de liquide de refroidissement, thermostat ou ventilateur.',
      'Arrêtez-vous, laissez refroidir et vérifiez le liquide. Ne roulez pas.',
      ['temperature', 'surchauffe', 'refroidissement']),
  Voyant(
      'ABS',
      "Le système antiblocage des roues est désactivé.",
      'a_surveiller',
      'Capteur de roue ou module ABS défectueux.',
      'Le freinage normal fonctionne. Roulez prudemment et passez au garage.',
      ['abs', 'antiblocage']),
  Voyant(
      'Airbag',
      'Défaut du système airbag.',
      'urgent',
      'Capteur, ceinture ou connecteur de siège défectueux.',
      'Les airbags peuvent ne pas se déclencher. Faites contrôler rapidement.',
      ['airbag', 'coussin']),
  Voyant(
      'Défaut moteur',
      'Anomalie détectée par le calculateur moteur.',
      'a_surveiller',
      'Injection, sonde lambda, bougies ou filtre à particules.',
      'Si le voyant clignote, arrêtez-vous. Sinon, faites lire les codes au garage.',
      ['moteur', 'check engine', 'injection']),
  Voyant(
      'Pression des pneus',
      'Un ou plusieurs pneus sont sous-gonflés.',
      'a_surveiller',
      'Crevaison lente ou pression insuffisante.',
      'Vérifiez et regonflez les pneus à la pression indiquée sur la portière.',
      ['pneu', 'pneus']),
  Voyant(
      'Niveau de carburant',
      'Réservoir presque vide.',
      'information',
      'Réserve atteinte.',
      'Faites le plein dès que possible pour ne pas abîmer la pompe.',
      ['carburant', 'essence', 'reservoir', 'gasoil']),
];