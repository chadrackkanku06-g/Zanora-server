import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ZanoraApp());
}

class ZanoraApp extends StatelessWidget {
  const ZanoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF1769E0);
    return MaterialApp(
      title: 'ZANORA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: const Color(0xFFF5F8FF),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) return const AuthPage();
        if (!user.emailVerified) return const VerifyEmailPage();
        if (user.phoneNumber == null || user.phoneNumber!.isEmpty) {
          return const PhoneVerificationPage();
        }
        return const HomePage();
      },
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final auth = FirebaseAuth.instance;
      if (_register) {
        final credential = await auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        final displayName = _name.text.trim();
        if (displayName.isNotEmpty) {
          await credential.user?.updateDisplayName(displayName);
        }
        await credential.user?.sendEmailVerification();
      } else {
        await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _authMessage(e.code));
    } catch (_) {
      setState(() => _error = 'Une erreur est survenue. Réessayez.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _authMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Cette adresse e-mail possède déjà un compte.';
      case 'invalid-email':
        return 'Adresse e-mail invalide.';
      case 'weak-password':
        return 'Choisissez un mot de passe plus solide (6 caractères minimum).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Adresse e-mail ou mot de passe incorrect.';
      case 'network-request-failed':
        return 'Connexion Internet indisponible.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard.';
      default:
        return 'Impossible de continuer pour le moment ($code).';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.public, size: 54, color: Color(0xFF1769E0)),
                    const SizedBox(height: 12),
                    const Text(
                      'ZANORA',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1769E0),
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _register ? 'Créer votre compte' : 'Bon retour parmi nous',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 28),
                    if (_register) ...[
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Nom'),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Entrez votre nom.' : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _email,
                      decoration: const InputDecoration(labelText: 'Adresse e-mail'),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        final value = v?.trim() ?? '';
                        return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)
                            ? null
                            : 'Entrez une adresse e-mail valide.';
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      decoration: const InputDecoration(labelText: 'Mot de passe'),
                      obscureText: true,
                      validator: (v) => (v == null || v.length < 6)
                          ? '6 caractères minimum.'
                          : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.all(13),
                        child: _busy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_register ? 'Créer mon compte' : 'Se connecter'),
                      ),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                                _register = !_register;
                                _error = null;
                              }),
                      child: Text(_register
                          ? 'J’ai déjà un compte : me connecter'
                          : 'Je n’ai pas de compte : m’inscrire'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key});

  Future<void> _refresh(BuildContext context) async {
    await FirebaseAuth.instance.currentUser?.reload();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthGate()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Vérification e-mail')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.mark_email_read_outlined,
                size: 58, color: Color(0xFF1769E0)),
            const SizedBox(height: 20),
            const Text(
              'Vérifiez votre adresse e-mail',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('Un lien de vérification a été envoyé à $email.',
                textAlign: TextAlign.center),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () => _refresh(context),
              child: const Text('J’ai vérifié mon e-mail'),
            ),
            TextButton(
              onPressed: () => FirebaseAuth.instance.currentUser?.sendEmailVerification(),
              child: const Text('Renvoyer le lien'),
            ),
            TextButton(
              onPressed: () => FirebaseAuth.instance.signOut(),
              child: const Text('Changer de compte'),
            ),
          ],
        ),
      ),
    );
  }
}


class PhoneVerificationPage extends StatefulWidget {
  const PhoneVerificationPage({super.key});

  @override
  State<PhoneVerificationPage> createState() => _PhoneVerificationPageState();
}

class _PhoneVerificationPageState extends State<PhoneVerificationPage> {
  final _phone = TextEditingController();
  final _smsCode = TextEditingController();
  String? _verificationId;
  int? _resendToken;
  bool _sending = false;
  bool _checking = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _phone.dispose();
    _smsCode.dispose();
    super.dispose();
  }

  void _showHome() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePage()),
      (_) => false,
    );
  }

  Future<void> _linkPhoneCredential(PhoneAuthCredential credential) async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _error = null;
      _info = null;
    });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'no-current-user',
          message: 'Aucun compte connecté.',
        );
      }
      await user.linkWithCredential(credential);
      await FirebaseAuth.instance.currentUser?.reload();
      _showHome();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _error = _phoneMessage(e.code);
          _checking = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'La vérification a échoué. Réessayez.';
          _checking = false;
        });
      }
    }
  }

  Future<void> _sendCode({bool resend = false}) async {
    final number = _phone.text.trim().replaceAll(' ', '');
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(number)) {
      setState(() {
        _error = 'Entrez le numéro au format international, par exemple +243XXXXXXXXX.';
        _info = null;
      });
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
      _info = null;
      _verificationId = null;
      _smsCode.clear();
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: number,
        timeout: const Duration(seconds: 60),
        forceResendingToken: resend ? _resendToken : null,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _linkPhoneCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!mounted) return;
          setState(() {
            _sending = false;
            _error = _phoneMessage(e.code);
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
            _sending = false;
            _info = 'Code SMS envoyé. Saisissez les 6 chiffres reçus.';
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
            _sending = false;
          });
        },
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = _phoneMessage(e.code);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = 'Impossible d’envoyer le SMS. Vérifiez la connexion et réessayez.';
        });
      }
    }
  }

  Future<void> _confirmCode() async {
    final id = _verificationId;
    final code = _smsCode.text.trim();
    if (id == null) {
      setState(() => _error = 'Demandez d’abord un code SMS.');
      return;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = 'Le code doit contenir exactement 6 chiffres.');
      return;
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: id,
      smsCode: code,
    );
    await _linkPhoneCredential(credential);
  }

  String _phoneMessage(String code) {
    switch (code) {
      case 'invalid-phone-number':
        return 'Le numéro de téléphone est invalide.';
      case 'too-many-requests':
        return 'Trop de tentatives. Attendez avant de réessayer.';
      case 'quota-exceeded':
        return 'La limite de SMS Firebase est atteinte. Réessayez plus tard.';
      case 'invalid-verification-code':
        return 'Le code SMS est incorrect.';
      case 'session-expired':
        return 'Le code a expiré. Demandez-en un nouveau.';
      case 'credential-already-in-use':
        return 'Ce numéro est déjà associé à un autre compte ZANORA.';
      case 'provider-already-linked':
        return 'Un numéro est déjà associé à ce compte.';
      case 'operation-not-allowed':
        return 'La connexion par téléphone n’est pas activée dans Firebase.';
      case 'no-current-user':
        return 'Votre session a expiré. Reconnectez-vous.';
      default:
        return 'Vérification impossible pour le moment ($code).';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vérifier le téléphone'),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.sms_outlined,
                      size: 58, color: Color(0xFF1769E0)),
                  const SizedBox(height: 18),
                  const Text(
                    'Confirmez votre numéro',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Pour sécuriser votre compte ZANORA, nous allons envoyer un code par SMS. Utilisez le format international, avec le signe + et l’indicatif du pays.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Numéro de téléphone',
                      hintText: '+243XXXXXXXXX',
                      prefixIcon: Icon(Icons.phone_android),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _sending || _checking
                        ? null
                        : () => _sendCode(resend: _verificationId != null),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_verificationId == null
                              ? 'Envoyer le code SMS'
                              : 'Renvoyer le code'),
                    ),
                  ),
                  if (_verificationId != null) ...[
                    const SizedBox(height: 18),
                    TextField(
                      controller: _smsCode,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        labelText: 'Code reçu par SMS',
                        hintText: '123456',
                        prefixIcon: Icon(Icons.lock_outline),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _checking ? null : _confirmCode,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: _checking
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Vérifier et terminer'),
                      ),
                    ),
                  ],
                  if (_info != null) ...[
                    const SizedBox(height: 14),
                    Text(_info!, style: const TextStyle(color: Colors.green)),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZANORA'),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.public, size: 64, color: Color(0xFF1769E0)),
              const SizedBox(height: 16),
              const Text('Bienvenue sur ZANORA',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(user?.displayName ?? user?.email ?? ''),
              const SizedBox(height: 12),
              const Text(
                'Votre espace est prêt. Les modules réseau social, boutique, studio, vidéos, musique et messagerie seront ajoutés progressivement.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
