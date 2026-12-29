import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../store.dart';
import '../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _initialized = false;
  bool _registerMode = true;
  bool _obscurePassword = true;
  bool _submitted = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _registerMode = StoreScope.of(context).users.isEmpty;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    setState(() {
      _registerMode = !_registerMode;
      _submitted = false;
      _error = null;
      _formKey.currentState?.reset();
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.heavyImpact();
      return;
    }

    final AppStore store = StoreScope.of(context, listen: false);
    final String? error = _registerMode
        ? store.register(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          )
        : store.login(
            email: _emailController.text,
            password: _passwordController.text,
          );

    if (error != null) {
      HapticFeedback.heavyImpact();
      setState(() => _error = error);
      return;
    }
    HapticFeedback.mediumImpact();
  }

  String? _validateName(String? value) {
    if (!_registerMode) {
      return null;
    }
    if ((value ?? '').trim().length < 3) {
      return 'أدخل اسمك الكامل (3 أحرف على الأقل).';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final String email = (value ?? '').trim();
    final bool valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!valid) {
      return 'أدخل بريداً إلكترونياً صحيحاً.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final String password = (value ?? '').trim();
    if (_registerMode) {
      if (password.length < 6) {
        return 'كلمة المرور يجب ألا تقل عن 6 أحرف.';
      }
      return null;
    }
    if (password.isEmpty) {
      return 'أدخل كلمة المرور.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final bool firstRun = StoreScope.of(context).users.isEmpty;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    scheme.primaryContainer.withValues(alpha: 0.9),
                    scheme.surface,
                    scheme.surface,
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -70,
            child: _SoftCircle(
              size: 270,
              color: scheme.primary.withValues(alpha: 0.1),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: _SoftCircle(
              size: 310,
              color: scheme.tertiary.withValues(alpha: 0.09),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    children: [
                      const BrandMark(size: 76),
                      const SizedBox(height: 16),
                      Text(
                        'ميتسوكي ستور',
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'شحن الألعاب، USDT، والاشتراكات في مكان واحد.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color:
                                scheme.outlineVariant.withValues(alpha: 0.65),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: scheme.shadow.withValues(alpha: 0.06),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: _submitted
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (firstRun && _registerMode) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: scheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.waving_hand_rounded,
                                        size: 20,
                                        color: scheme.onPrimaryContainer,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'أهلاً بك! ابدأ بإنشاء حسابك الأول.',
                                          style:
                                              textTheme.labelMedium?.copyWith(
                                            color: scheme.onPrimaryContainer,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                              ],
                              Text(
                                _registerMode
                                    ? 'إنشاء حسابك الجديد'
                                    : 'مرحباً بعودتك',
                                style: textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _registerMode
                                    ? 'أول مرة في ميتسوكي؟ حساب واحد يفتح لك كل الخدمات.'
                                    : 'سجّل الدخول لمتابعة طلباتك وخدماتك المفضلة.',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (_registerMode) ...[
                                TextFormField(
                                  controller: _nameController,
                                  textInputAction: TextInputAction.next,
                                  textCapitalization: TextCapitalization.words,
                                  validator: _validateName,
                                  decoration: const InputDecoration(
                                    labelText: 'الاسم الكامل',
                                    hintText: 'مثال: أحمد محمد',
                                    prefixIcon:
                                        Icon(Icons.person_outline_rounded),
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                textDirection: TextDirection.ltr,
                                textAlign: TextAlign.left,
                                autocorrect: false,
                                enableSuggestions: false,
                                validator: _validateEmail,
                                decoration: const InputDecoration(
                                  labelText: 'البريد الإلكتروني',
                                  hintText: 'name@example.com',
                                  prefixIcon:
                                      Icon(Icons.alternate_email_rounded),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                textDirection: TextDirection.ltr,
                                textAlign: TextAlign.left,
                                autocorrect: false,
                                enableSuggestions: false,
                                validator: _validatePassword,
                                onFieldSubmitted: (_) => _submit(),
                                decoration: InputDecoration(
                                  labelText: 'كلمة المرور',
                                  prefixIcon:
                                      const Icon(Icons.lock_outline_rounded),
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? 'إظهار كلمة المرور'
                                        : 'إخفاء كلمة المرور',
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 16),
                                _AuthErrorBanner(message: _error!),
                              ],
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _submit,
                                  icon: Icon(
                                    _registerMode
                                        ? Icons.person_add_alt_1_rounded
                                        : Icons.login_rounded,
                                  ),
                                  label: Text(
                                    _registerMode
                                        ? 'إنشاء الحساب'
                                        : 'تسجيل الدخول',
                                  ),
                                ),
                              ),
                              if (!firstRun) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 4,
                                  children: [
                                    Text(
                                      _registerMode
                                          ? 'لديك حساب بالفعل؟'
                                          : 'جديد في ميتسوكي ستور؟',
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _toggleMode,
                                      child: Text(
                                        _registerMode
                                            ? 'تسجيل الدخول'
                                            : 'إنشاء حساب جديد',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'بيانات الحساب والطلبات محفوظة خلال هذه الجلسة فقط.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthErrorBanner extends StatelessWidget {
  const _AuthErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 20,
              color: scheme.onErrorContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
