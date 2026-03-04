import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RiveNative.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Rive Bear Login',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFb5c9db)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Rive Machine States
  BooleanInput? isChecking;
  NumberInput? numLook;
  BooleanInput? isHandsUp;
  TriggerInput? trigSuccess;
  TriggerInput? trigFail;

  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final TextEditingController _emailController = TextEditingController();

  RiveWidgetController? _controller;
  File? _riveFile;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_onEmailFocusChange);
    _passwordFocus.addListener(_onPasswordFocusChange);
    _emailController.addListener(_onEmailTextChanged);
    _initRive();
  }

  Future<void> _initRive() async {
    _riveFile = await File.asset('assets/bear.riv', riveFactory: Factory.rive);
    if (_riveFile == null) return;
    
    _controller = RiveWidgetController(_riveFile!);
    // Using the legacy input fetching method described in example inputs.dart
    isChecking = _controller?.stateMachine.boolean('isChecking');
    numLook = _controller?.stateMachine.number('numLook');
    isHandsUp = _controller?.stateMachine.boolean('isHandsUp');
    trigSuccess = _controller?.stateMachine.trigger('trigSuccess');
    trigFail = _controller?.stateMachine.trigger('trigFail');
    
    setState(() {
      _isInitialized = true;
    });
  }

  @override
  void dispose() {
    _emailFocus.removeListener(_onEmailFocusChange);
    _passwordFocus.removeListener(_onPasswordFocusChange);
    _emailController.removeListener(_onEmailTextChanged);
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _controller?.dispose();
    _riveFile?.dispose();
    super.dispose();
  }

  void _onEmailFocusChange() {
    isChecking?.value = _emailFocus.hasFocus;
  }

  void _onPasswordFocusChange() {
    isHandsUp?.value = _passwordFocus.hasFocus;
  }

  void _onEmailTextChanged() {
    if (isChecking?.value ?? false) {
      double value = _emailController.text.length * 3.0;
      numLook?.value = value.clamp(0, 100);
    }
  }

  void _handleLogin() {
    // Unfocus everything and hide keyboard
    FocusScope.of(context).unfocus();

    // Trigger success for demonstration. Add actual logic later if needed.
    // For now, let's just trigger success to show the animation.
    Future.delayed(const Duration(milliseconds: 200), () {
        trigSuccess?.fire();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFd6e2ea),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center, // Changed to allow easy alignment later if not column's default
              children: [
                const SizedBox(height: 48),
                // Logo placeholder
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'ra',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Title
                const Text(
                  'Rive + Flutter\nAnimated Guardian\nPolar Bear',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                // Bear Animation
                SizedBox(
                  height: 200,
                  child: _isInitialized 
                      ? RiveWidget(
                          controller: _controller!,
                          fit: Fit.contain,
                        )
                      : const Center(child: CircularProgressIndicator()),
                ),
                // Login Form Card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Email Field
                      TextField(
                        controller: _emailController,
                        focusNode: _emailFocus,
                        decoration: InputDecoration(
                          hintText: 'Email',
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: Colors.grey[200],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Password Field
                      TextField(
                        focusNode: _passwordFocus,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: 'Password',
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: Colors.grey[200],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2196F3),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
