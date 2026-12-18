import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/app_logo.dart';
import '../../../core/theme/app_colors.dart';
import '../controller/auth_controller.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AppLogo(size: 84)),
                  const SizedBox(height: 20),
                  const Text('Hours Desk Chat', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.text)),
                  const SizedBox(height: 6),
                  const Text('Sign in with your Hours Desk account', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
                  const SizedBox(height: 32),
                  TextField(
                    controller: controller.emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(hintText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
                  ),
                  const SizedBox(height: 12),
                  Obx(() => TextField(
                        controller: controller.passwordCtrl,
                        obscureText: controller.hidePassword.value,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => controller.login(),
                        decoration: InputDecoration(
                          hintText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: controller.hidePassword.value ? 'Show password' : 'Hide password',
                            icon: Icon(controller.hidePassword.value ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: controller.hidePassword.toggle,
                          ),
                        ),
                      )),
                  Obx(() {
                    final e = controller.error.value;
                    if (e == null) return const SizedBox(height: 24);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(e, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
                    );
                  }),
                  Obx(() => FilledButton(
                        onPressed: controller.busy.value ? null : controller.login,
                        child: controller.busy.value
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                            : const Text('Sign in'),
                      )),
                  const SizedBox(height: 18),
                  const Text(
                    'Forgot your password? Ask your System Admin to reset it.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
