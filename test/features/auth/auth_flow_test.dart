import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_flutter/features/auth/data/auth_repository.dart';
import 'package:projet_flutter/main.dart';

void main() {
  late _MemoryAuth auth;

  setUp(() {
    auth = _MemoryAuth();
    Auth.repositoryOverride = () => auth;
  });

  tearDown(() {
    Auth.repositoryOverride = null;
  });

  testWidgets('affiche l\'introduction Car Care puis l\'accueil', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await auth.signUp(
      lastName: 'Lovelace',
      firstName: 'Ada',
      email: 'ada@carcare.fr',
      password: 'secret1',
      vehicleType: 'Berline',
      vehicleBrand: 'Peugeot',
      vehicleYear: 2018,
      mileage: 12000,
    );

    await tester.pumpWidget(const CarCareApp());

    expect(find.text('Car Care'), findsOneWidget);
    expect(find.text('Votre voiture, sous contrôle'), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    expect(find.text('Commencer'), findsOneWidget);
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();

    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Rester connecté'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('login-email')),
      'ada@carcare.fr',
    );
    await tester.enterText(find.byKey(const Key('login-password')), 'secret1');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Que souhaitez-vous suivre ?'), findsOneWidget);
    expect(find.text('Entretien'), findsWidgets);
    expect(find.text('Papiers'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('les écrans tiennent sur un petit téléphone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CarCareApp());
    expect(tester.takeException(), isNull);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    expect(find.text('Connexion par empreinte'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Mot de passe oublié'));
    await tester.pumpAndSettle();
    expect(find.text('Envoyer le lien'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Créer un compte'));
    await tester.tap(find.text('Créer un compte'));
    await tester.pumpAndSettle();
    expect(find.text('Créer mon compte'), findsOneWidget);
    expect(find.text('Type de véhicule'), findsOneWidget);
    expect(find.text('Marque du véhicule'), findsOneWidget);
    expect(find.text('Année du véhicule'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('l\'inscription ramène à la connexion', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CarCareApp());
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Créer un compte'));
    await tester.tap(find.text('Créer un compte'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('signup-nom')), 'Martin');
    await tester.enterText(find.byKey(const Key('signup-prenom')), 'Léa');
    await tester.enterText(
      find.byKey(const Key('signup-email')),
      'lea@carcare.fr',
    );
    await tester.enterText(find.byKey(const Key('signup-password')), 'secret1');
    await tester.ensureVisible(find.byKey(const Key('signup-type')));
    await tester.tap(find.byKey(const Key('signup-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Berline').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('signup-marque')), 'Peugeot');
    await tester.enterText(find.byKey(const Key('signup-km')), '45000');
    await tester.enterText(find.byKey(const Key('signup-annee')), '2018');
    await tester.ensureVisible(find.text('Créer mon compte'));
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    expect(find.text('Connexion'), findsOneWidget);
    expect(
      find.text('Compte créé. Connectez-vous avec vos identifiants.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byKey(const Key('login-password')), 'secret1');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Peugeot · Berline'), findsOneWidget);
    expect(find.text('2018 · 45000 km'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _MemoryAuth implements AuthStore {
  final List<_StoredUser> _users = [];
  UserAccount? currentUser;
  UserAccount? _remembered;
  var _nextId = 1;

  @override
  Future<AuthOutcome> signUp({
    required String lastName,
    required String firstName,
    required String email,
    required String password,
    required String vehicleType,
    required String vehicleBrand,
    required int vehicleYear,
    required int mileage,
  }) async {
    final exists = _users.any(
      (user) => user.account.email.toLowerCase() == email.trim().toLowerCase(),
    );
    if (exists) {
      return const AuthDenied('Un compte existe déjà avec cet email.');
    }
    final account = UserAccount(
      id: _nextId++,
      lastName: lastName.trim(),
      firstName: firstName.trim(),
      email: email.trim(),
      vehicleType: vehicleType,
      vehicleBrand: vehicleBrand.trim(),
      vehicleYear: vehicleYear,
      mileage: mileage,
    );
    _users.add(_StoredUser(account, password));
    return AuthGranted(account);
  }

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
    required bool remember,
  }) async {
    final match = _users.where(
      (user) => user.account.email.toLowerCase() == email.trim().toLowerCase(),
    );
    if (match.isEmpty || match.first.password != password) {
      return const AuthDenied('Email ou mot de passe incorrect.');
    }
    currentUser = match.first.account;
    _remembered = remember ? currentUser : null;
    return AuthGranted(currentUser!);
  }

  @override
  Future<UserAccount?> rememberedUser() async => _remembered;
}

class _StoredUser {
  _StoredUser(this.account, this.password);

  final UserAccount account;
  final String password;
}
