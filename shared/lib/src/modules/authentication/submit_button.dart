import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

import 'authentication_bloc.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.buttonTitle,
    required this.loadingButtonTitle,
  });

  final String buttonTitle;
  final String loadingButtonTitle;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      builder: (context, state) {
        return ElevatedButton(
          onPressed: () => context
              .read<AuthenticationBloc>()
              .add(const AuthenticationEvent.signInButtonPressed()),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              state.isSubmitting
                  ? SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        color: context.theme.colorScheme.onPrimary,
                      ),
                    )
                  : const Icon(
                      Icons.login,
                      color: Colors.white,
                    ),
              SizedBox(width: 10),
              Text(
                state.isSubmitting
                    ? loadingButtonTitle
                    : buttonTitle,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
