import 'package:flutter/material.dart';
import 'package:chat_app/features/auth/screens/google_login_screen.dart';
import 'package:chat_app/features/auth/screens/signup_screen.dart';
import 'package:chat_app/features/auth/providers/auth_provider.dart';
import 'package:chat_app/features/auth/services/auth_service.dart';
import 'package:chat_app/core/widgets/app_snackbar.dart';
import 'package:chat_app/core/widgets/my_button.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserLoginScreen extends ConsumerWidget {
  const UserLoginScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final height = MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final formState = ref.watch(authFormProvider);
    final formNotifier = ref.read(authFormProvider.notifier);
    final authMethod = ref.read(authMethodProvider);
    void login() async {
      formNotifier.setLoading(true);
      final res = await authMethod.loginUser(
        email: formState.email,
        password: formState.password,
      );
      formNotifier.setLoading(false);
      if (res == "success" && context.mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.success,
          description: "Successful Login",
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        if (context.mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.error,
            description: "Error Unsuccessful Login",
          );
        }
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 480,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: (height / 2.1).clamp(100.0, 380.0).toDouble(),
                    width: double.infinity,
                    child: Image.asset("assets/images/logo.png", fit: BoxFit.contain),
                  ),
                  Padding(
                    padding: EdgeInsets.all(15),
                    child: Column(
                      children: [
                        TextField(
                          autocorrect: false,
                          onChanged: (value) => formNotifier.updateEmail(value),
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.email),
                            labelText: "Enter your email",
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.all(15),
                            errorText: formState.emailError,
                          ),
                        ),
                        SizedBox(height: 15),
                        TextField(
                          autocorrect: false,
                          onChanged: (value) => formNotifier.updatePassword(value),
                          keyboardType: TextInputType.visiblePassword,
                          obscureText: formState.isPasswordHidden,
                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.lock),
                            labelText: "Enter your password",
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.all(15),
                            errorText: formState.passwordError,
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  formNotifier.togglePasswordVisibility(),
                              icon: Icon(
                                formState.isPasswordHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        formState.isLoading
                            ? Center(child: CircularProgressIndicator())
                            : MyButton(
                                onTab: formState.isFormValid ? login : null,
                                buttonText: "Login",
                              ),
                        SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: Container(height: 1, color: Colors.black26),
                            ),
                            Text(" or "),
                            Expanded(
                              child: Container(height: 1, color: Colors.black26),
                            ),
                          ],
                        ),
                        SizedBox(height: 15),
                        GoogleLoginScreen(),
                        SizedBox(height: 15),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text("Don't have an account? "),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SignupScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  "SignUp",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
