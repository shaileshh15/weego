import 'package:domain/domain.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/utils/context_ext.dart';

import 'authentication_bloc.dart';

class PasswordInputField extends StatelessWidget {
  const PasswordInputField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();
    return BlocConsumer<AuthenticationBloc, AuthenticationState>(
      listenWhen: (p, c) => p.showValidationError != c.showValidationError,
      listener: (context, state) {
        controller.text = state.credentials.password.value.getOrElse(() => '');
      },
      builder: (context, state) {
        return SizedBox(
          width: fieldAuthWidth(context.isDesktop),
          child: TextFormField(
            style: TextStyle(color: context.theme.colorScheme.onSurface),
            controller: controller,
            autovalidateMode: state.showValidationError
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            decoration: InputDecoration(
              errorMaxLines: 3,
              border: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.deepPurple),
                borderRadius: BorderRadius.circular(10),
              ),
              hintText: S.current.hintPassword,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: () => context
                    .read<AuthenticationBloc>()
                    .add(const AuthenticationEvent.obscureTextChanged()),
                icon: Icon(
                  state.hidePassword
                      ? CupertinoIcons.eye
                      : CupertinoIcons.eye_slash,
                ),
              ),
            ),
            obscureText: state.hidePassword,
            onChanged: (password) => context
                .read<AuthenticationBloc>()
                .add(AuthenticationEvent.passwordChanged(password: password)),
            validator: (_) => context
                .read<AuthenticationBloc>()
                .state
                .credentials
                .password
                .value
                .fold(
                 (l) {
                    switch (l) {
                      case ValueFailure.empty:
                        return "Password can't be empty";
                      case ValueFailure.invalid:
                        return 'Password must be minimum six characters, at least one uppercase letter, one lowercase letter, one number and one special character';
                      default:
                        return 'Invalid password';
                    }
                  },
                  (r) => null,
                ),
          ),
        );
      },
    );
  }
}
