import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_core/shared_core.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _isLoading = false;
  bool _isSignUp = false;
  bool _waitingForEmail = false;
  double _buttonScale = 1.0;
  bool _obscurePassword = true;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  Future<void> _handleAuth() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() => _isLoading = true);
    try {
      if (_isSignUp) {
        await Supabase.instance.client.auth.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          emailRedirectTo: 'io.supabase.autismparent://login-callback',
        );
        if (mounted) {
          TextInput.finishAutofillContext();
          setState(() => _waitingForEmail = true);
        }
      } else {
        await Supabase.instance.client.auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        if (mounted) {
          TextInput.finishAutofillContext();
          context.go('/');
        }
      }
    } on AuthException catch (e) {
      if (mounted) {
        AppErrorCode code = AppErrorCode.unknown;
        if (e.message.toLowerCase().contains('invalid login credentials')) {
          code = AppErrorCode.invalidCredentials;
        } else if (e.message.toLowerCase().contains('weak password')) {
          code = AppErrorCode.weakPassword;
        } else if (e.message.toLowerCase().contains('not found')) {
          code = AppErrorCode.userNotFound;
        }
        
        final appError = AppException(code, originalError: e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error [${appError.code.code}]: ${e.message}'),
            backgroundColor: GentleSanctuaryTheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        AppErrorCode code = AppErrorCode.unknown;
        String message = 'An unexpected error occurred.';
        
        if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
          code = AppErrorCode.noInternet;
          message = 'No internet connection. Please check your network and try again.';
        } else if (e.toString().contains('TimeoutException')) {
          code = AppErrorCode.timeout;
          message = 'The connection timed out. Please try again.';
        }
        
        final appError = AppException(code, originalError: e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error [${appError.code.code}]: $message'),
            backgroundColor: GentleSanctuaryTheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _toggleMode() {
    _animController.reset();
    setState(() {
      _isSignUp = !_isSignUp;
      _buttonScale = 1.0;
    });
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GentleSanctuaryTheme.surfaceContainerHigh,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: _waitingForEmail 
            ? _buildWaitingForEmailState()
            : _buildLoginForm(),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return LayoutBuilder(
      key: const ValueKey('login_form'),
      builder: (context, constraints) {
        final isCompact = constraints.maxHeight < 600;
        final iconSize = isCompact ? 44.0 : 56.0;
        final containerRadius = isCompact ? 28.0 : 36.0;

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: constraints.maxWidth > 500 ? constraints.maxWidth * 0.12 : 24,
          ),
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    children: [
                      // ── Top Spacer ──
                      SizedBox(height: isCompact ? 8 : 24),

                      // ── Brand Badge ──
                      Container(
                        width: iconSize + 28,
                        height: iconSize + 28,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              GentleSanctuaryTheme.primary.withValues(alpha: 0.12),
                              GentleSanctuaryTheme.secondary.withValues(alpha: 0.08),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(containerRadius),
                          border: Border.all(
                            color: GentleSanctuaryTheme.primary.withValues(alpha: 0.1),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Symbols.shield_with_heart,
                            size: iconSize,
                            color: GentleSanctuaryTheme.primary,
                          ),
                        ),
                      ),

                      SizedBox(height: isCompact ? 12 : 20),

                      // ── Brand Name ──
                      Text(
                        'NABRA',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 4,
                          color: GentleSanctuaryTheme.primary.withValues(alpha: 0.6),
                        ),
                      ),

                      SizedBox(height: isCompact ? 8 : 16),

                      // ── Headline ──
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          _isSignUp ? 'Create Account' : 'Welcome Back',
                          key: ValueKey(_isSignUp ? 'signup_title' : 'login_title'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: GentleSanctuaryTheme.onSurface,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),

                      SizedBox(height: isCompact ? 2 : 6),

                      // ── Sub-headline ──
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          _isSignUp 
                            ? 'A safe space begins here' 
                            : 'Access behavioral insights',
                          key: ValueKey(_isSignUp ? 'signup_sub' : 'login_sub'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: GentleSanctuaryTheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      // ── Flexible space before fields ──
                      const Spacer(flex: 2),

                      // ── Fields Card ──
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompact ? 20 : 24,
                          vertical: isCompact ? 16 : 22,
                        ),
                        decoration: BoxDecoration(
                          color: GentleSanctuaryTheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(containerRadius),
                          boxShadow: [
                            BoxShadow(
                              color: GentleSanctuaryTheme.primary.withValues(alpha: 0.04),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ── Email Field ──
                            TextFormField(
                              controller: _emailController,
                              focusNode: _emailFocus,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              autocorrect: false,
                              enableSuggestions: false,
                              textCapitalization: TextCapitalization.none,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                              decoration: InputDecoration(
                                hintText: 'Email Address',
                                hintStyle: TextStyle(
                                  color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.5),
                                  fontWeight: FontWeight.w500,
                                ),
                                prefixIcon: const Icon(
                                  Symbols.alternate_email,
                                  color: GentleSanctuaryTheme.secondary,
                                  size: 20,
                                ),
                                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                              ),
                              validator: (value) {
                                final v = (value ?? '').trim();
                                if (v.isEmpty) return 'Email is required.';
                                final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
                                if (!ok) return 'Enter a valid email.';
                                return null;
                              },
                              onFieldSubmitted: (_) =>
                                  FocusScope.of(context).requestFocus(_passwordFocus),
                            ),

                            const SizedBox(height: 12),

                            // ── Password Field ──
                            TextFormField(
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: [
                                _isSignUp ? AutofillHints.newPassword : AutofillHints.password,
                              ],
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                              decoration: InputDecoration(
                                hintText: 'Password',
                                hintStyle: TextStyle(
                                  color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.5),
                                  fontWeight: FontWeight.w500,
                                ),
                                prefixIcon: const Icon(
                                  Symbols.key,
                                  color: GentleSanctuaryTheme.secondary,
                                  size: 20,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Symbols.visibility
                                        : Symbols.visibility_off,
                                    color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.5),
                                    size: 20,
                                  ),
                                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                                ),
                                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                              ),
                              validator: (value) {
                                final v = (value ?? '').trim();
                                if (v.isEmpty) return 'Password is required.';
                                if (_isSignUp && v.length < 6) {
                                  return 'Password must be at least 6 characters.';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _isLoading ? null : _handleAuth(),
                            ),
                          ],
                        ),
                      ),

                      // ── Flexible space after fields ──
                      const Spacer(flex: 1),

                      // ── Submit Button ──
                      GestureDetector(
                        onTapDown: (_) => setState(() => _buttonScale = 0.97),
                        onTapUp: (_) => setState(() => _buttonScale = 1.0),
                        onTapCancel: () => setState(() => _buttonScale = 1.0),
                        onTap: _isLoading ? null : _handleAuth,
                        child: AnimatedScale(
                          scale: _buttonScale,
                          duration: const Duration(milliseconds: 100),
                          child: Container(
                            width: double.infinity,
                            height: isCompact ? 56 : 64,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  GentleSanctuaryTheme.primary,
                                  GentleSanctuaryTheme.primary.withValues(alpha: 0.85),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(32),
                              boxShadow: [
                                BoxShadow(
                                  color: GentleSanctuaryTheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24, height: 24,
                                    child: CircularProgressIndicator(
                                      color: GentleSanctuaryTheme.onPrimary,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _isSignUp ? 'Create Account' : 'Sign In',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: GentleSanctuaryTheme.onPrimary,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        Symbols.arrow_forward,
                                        color: GentleSanctuaryTheme.onPrimary.withValues(alpha: 0.8),
                                        size: 20,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),

                      SizedBox(height: isCompact ? 12 : 20),

                      // ── Toggle Auth Mode ──
                      GestureDetector(
                        onTap: _toggleMode,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isSignUp
                                    ? 'Already have an account?'
                                    : 'New here?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                  color: GentleSanctuaryTheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isSignUp ? 'Sign In' : 'Create Account',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: GentleSanctuaryTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: isCompact ? 4 : 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaitingForEmailState() {
    return Center(
      key: const ValueKey('waiting_email'),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Mail Icon ──
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    GentleSanctuaryTheme.primary.withValues(alpha: 0.12),
                    GentleSanctuaryTheme.secondary.withValues(alpha: 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(36),
              ),
              child: const Center(
                child: Icon(
                  Symbols.outgoing_mail,
                  size: 52,
                  color: GentleSanctuaryTheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 36),
            Text(
              'Check Your Inbox',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: GentleSanctuaryTheme.onSurface,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'We sent a verification link to your email.\nClick it to activate your account.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: GentleSanctuaryTheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 32, height: 32,
              child: CircularProgressIndicator(
                color: GentleSanctuaryTheme.primary.withValues(alpha: 0.6),
                strokeWidth: 2.5,
              ),
            ),
            const SizedBox(height: 40),
            GestureDetector(
              onTap: () => setState(() {
                _waitingForEmail = false;
                _isSignUp = false;
                _animController.reset();
                _animController.forward();
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: GentleSanctuaryTheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: const Text(
                  'Back to Sign In',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: GentleSanctuaryTheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
