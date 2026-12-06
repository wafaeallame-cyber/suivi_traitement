
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const vert = Color(0xFF397D70);
  static const fond = Color(0xFFF5F8F6);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showForm = false;
  bool _isLogin = true;
  bool _forgotPassword = false;
  bool _isLoading = false;
  bool _obscurePassword = true;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: vert,
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final client = Supabase.instance.client;

      if (_forgotPassword) {
        await client.auth.resetPasswordForEmail(
          _emailController.text.trim(),
        );
        if (!mounted) return;
        _showMessage('Email de réinitialisation envoyé.');
      } else if (_isLogin) {
        await client.auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await client.auth.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          data: {
            'full_name': _nameController.text.trim(),
          },
        );

        if (!mounted) return;
        _showMessage(
          'Inscription réussie. Vérifiez votre email si nécessaire.',
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Une erreur est survenue.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _openForm(bool login) {
    setState(() {
      _showForm = true;
      _isLogin = login;
      _forgotPassword = false;
    });
  }

  InputDecoration _decoration(
    String label,
    IconData icon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: vert),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE1EBE5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: vert, width: 1.5),
      ),
    );
  }

  Widget _button(String text, VoidCallback onPressed, {
    bool outlined = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: outlined
          ? OutlinedButton(
              onPressed: _isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: vert,
                side: const BorderSide(color: vert),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(text,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            )
          : ElevatedButton(
              onPressed: _isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: vert,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(text,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      )),
            ),
    );
  }

  Widget _logo() {
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: const Color(0xFFE5F1EB),
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Icon(
            Icons.medication_rounded,
            color: vert,
            size: 54,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Suivi Traitement',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: vert,
          ),
        ),
      ],
    );
  }

  Widget _welcomeScreen() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _logo(),
          const SizedBox(height: 38),
          const Text(
            'Prenez soin de votre santé',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF254D43),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Organisez vos médicaments, suivez vos traitements '
            'et recevez des rappels pour ne manquer aucune prise.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 36),
          _button('Se connecter', () => _openForm(true)),
          const SizedBox(height: 14),
          _button(
            'Créer un compte',
            () => _openForm(false),
            outlined: true,
          ),
          const SizedBox(height: 28),
          const Text(
            'Votre traitement, mieux organisé.',
            style: TextStyle(color: Colors.black45, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _formScreen() {
    final title = _forgotPassword
        ? 'Mot de passe oublié ?'
        : _isLogin
            ? 'Bienvenue !'
            : 'Créer un compte';

    final subtitle = _forgotPassword
        ? 'Saisissez votre email pour recevoir un lien de réinitialisation.'
        : _isLogin
            ? 'Connectez-vous pour continuer.'
            : 'Remplissez les informations pour commencer.';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () {
                  setState(() {
                    if (_forgotPassword) {
                      _forgotPassword = false;
                    } else {
                      _showForm = false;
                    }
                  });
                },
                icon: const Icon(Icons.arrow_back_rounded),
                color: vert,
              ),
            ),
            const SizedBox(height: 12),
            Center(child: _logo()),
            const SizedBox(height: 34),
            Text(
              title,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF254D43),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.black54,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),

            if (!_isLogin && !_forgotPassword) ...[
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(
                  'Nom complet',
                  Icons.person_outline_rounded,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir votre nom.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
            ],

            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: _decoration(
                'Adresse email',
                Icons.email_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez saisir votre email.';
                }
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(value.trim())) {
                  return 'Adresse email invalide.';
                }
                return null;
              },
            ),

            if (!_forgotPassword) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: _decoration(
                  'Mot de passe',
                  Icons.lock_outline_rounded,
                  suffix: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: vert,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez saisir votre mot de passe.';
                  }
                  if (!_isLogin && value.length < 6) {
                    return '6 caractères minimum.';
                  }
                  return null;
                },
              ),
            ],

            if (_isLogin && !_forgotPassword)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    setState(() => _forgotPassword = true);
                  },
                  child: const Text(
                    'Mot de passe oublié ?',
                    style: TextStyle(color: vert),
                  ),
                ),
              ),

            const SizedBox(height: 18),
            _button(
              _forgotPassword
                  ? 'Envoyer le lien'
                  : _isLogin
                      ? 'Se connecter'
                      : "S'inscrire",
              _submit,
            ),

            if (!_forgotPassword) ...[
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      _isLogin
                          ? "Vous n'avez pas de compte ?"
                          : 'Vous avez déjà un compte ?',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isLogin = !_isLogin;
                        _formKey.currentState?.reset();
                      });
                    },
                    child: Text(
                      _isLogin ? "S'inscrire" : 'Se connecter',
                      style: const TextStyle(
                        color: vert,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fond,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _showForm
                  ? _formScreen()
                  : _welcomeScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
