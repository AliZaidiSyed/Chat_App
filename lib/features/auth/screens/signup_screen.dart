import 'package:flutter/material.dart';

import 'package:chat_app/features/auth/providers/auth_provider.dart';
import 'package:chat_app/features/auth/services/auth_service.dart';
import 'package:chat_app/core/widgets/app_snackbar.dart';
import 'package:chat_app/core/widgets/my_button.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignupScreen extends ConsumerWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(authFormProvider);
    final formNotifier = ref.read(authFormProvider.notifier);
    final authMethod = ref.read(authMethodProvider);

    void signup() async {
      formNotifier.setLoading(true);
      final res = await authMethod.signUpUser(
        email: formState.email,
        password: formState.password,
        name: formState.name,
      );
      formNotifier.setLoading(false);
      if (res == "success" && context.mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.success,
          description: "Sign Up Successfully",
        );

        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        if (context.mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.error,
            description: "Error Unsuccessful SignUp",
          );
        }
      }
    }

    final height = MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 480,
          child: SafeArea(
            child: ListView(
              children: [
                Container(
                  height: (height / 2.4).clamp(100.0, 380.0).toDouble(),
                  width: double.infinity,
                  decoration: BoxDecoration(),
                  child: Image.asset("assets/images/logo.png", fit: BoxFit.contain),
                ),
                SizedBox(height: 20),
                Padding(
                  padding: EdgeInsets.all(15),
                  child: Column(
                    children: [
                      TextField(
                        autocorrect: false,
                        onChanged: (value) => formNotifier.updateName(value),
                        keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.person),
                          labelText: "Enter your Name",
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.all(15),
                          errorText: formState.nameError,
                        ),
                      ),
                      SizedBox(height: 15),

                      TextField(
                        autocorrect: false,
                        onChanged: (value) => formNotifier.updateEmail(value),
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.email),
                          labelText: "Enter your Email",
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.all(15),
                          errorText: formState.emailError,
                        ),
                      ),
                      SizedBox(height: 15),

                      TextField(
                        autocorrect: false,
                        obscureText: formState.isPasswordHidden,
                        onChanged: (value) => formNotifier.updatePassword(value),
                        keyboardType: TextInputType.visiblePassword,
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
                              onTab: formState.isFormValid ? signup : null,
                              buttonText: "Sign Up",
                            ),
                      SizedBox(height: 20),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text("Already have an account?"),
                            GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Text(
                                "Login",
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
    );
  }
}
