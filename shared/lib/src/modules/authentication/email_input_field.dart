import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';
import 'authentication_bloc.dart';
import 'package:domain/domain.dart';

class EmailInputField extends StatelessWidget {
  const EmailInputField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // final controller = TextEditingController();
    return BlocConsumer<AuthenticationBloc, AuthenticationState>(
      listenWhen: (p, c) => p.showValidationError != c.showValidationError,
      listener: (context, state) {
        // controller.text =
        //     state.credentials.emailAddress.value.getOrElse(() => '');
      },
      builder: (context, state) {
        return SizedBox(
          width: fieldAuthWidth(context.isDesktop),
          child: TextFormField(
            style: TextStyle(color: context.theme.colorScheme.onSurface),
            //controller: controller,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            inputFormatters: [ LowerCaseTextFormatter(),],
            decoration: InputDecoration(
                hintText: S.current.hintUserName,
                prefixIcon: Icon(Icons.person_outline)),
            onChanged: (email) => context.read<AuthenticationBloc>().add(
                AuthenticationEvent.emailAddressChanged(emailAddress: email)),
            validator: (_) => context
                .read<AuthenticationBloc>()
                .state
                .credentials
                .emailAddress
                .value
                .fold(
                  (l) => switch (l) {
                    ValueFailure.empty => "Email address can't be empty.",
                    ValueFailure.invalid => "Invalid email address.",
                    _ => "Invalid email address.",
                  },
                  (_) => null,
                ),
          ),
        );
      },
    );
  }
}
