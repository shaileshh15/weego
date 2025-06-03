import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:parent/src/navigation/app_router.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

@RoutePage()
class AuthenticationPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const AuthenticationPage({super.key});

  @override
  Widget build(BuildContext context) {
    // return Placeholder();
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            return buildMobile(context);
          } else if (constraints.maxWidth > 600 && constraints.maxWidth < 900) {
            return buildTablet(context);
          } else {
            return buildWeb(context);
          }
        },
      ),
    );
  }

  Widget buildWeb(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 80),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      S.current.sign_in,
                      style: const TextStyle().titleFontStyle(context),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Urna arcu tempor et tellus, lobortis interdu.',
                      style:
                          TextStyle().descriptionStyle(context, fontSize: 12),
                    ),
                    const SizedBox(height: 48),
                    _buildAuthenticationMedium(context),
                    const SizedBox(height: 24),
                    SubmitButton(
                      buttonTitle: S.current.login,
                      loadingButtonTitle: S.current.signInButtonLoadingLabel,
                    ),
                    const SizedBox(height: 24),
                    _buildForgotPasswordRow(context),
                    const SizedBox(height: 24),
                    _buildDivider(context),
                    const SizedBox(height: 24),
                    _buildSocialButton(
                      context,
                      text: 'Google',
                      icon: 'assets/google_icon.png',
                      onPressed: () {},
                    ),
                    const SizedBox(height: 16),
                    _buildSocialButton(
                      context,
                      text: 'Facebook',
                      icon: 'assets/facebook_icon.png',
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildMobile(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Enter Mobile Number",
          style: TextStyle().descriptionStyle(context, fontSize: 16),
        ),
        centerTitle: false,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _authenticationSuccessfulWidget(context),
                  _errorWidget(context),
                  SizedBox(
                    height: 16,
                  ),
                  Text(
                    "Please enter the mobile number on file with your school/district",
                    textAlign: TextAlign.center,
                    style: TextStyle().descriptionStyle(context,
                        color: context.theme.colorScheme.onSurface,
                        fontSize: 14),
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  _buildAuthenticationMedium(context),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "by continuing you agree to sms messages and call according to Weego Terms of Services.",
                    textAlign: TextAlign.center,
                    style: TextStyle().descriptionStyle(context,
                        color: context.theme.colorScheme.onSurface,
                        fontSize: 12),
                  ),
                  SizedBox(
                    height: 50,
                  ),
                  SubmitButton(
                    buttonTitle: S.current.nextButtonLabel,
                    loadingButtonTitle: S.current.signInButtonLoadingLabelOtp,
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Divider(),
                      ),
                      SizedBox(
                        width: 8,
                      ),
                      Text(
                        "or",
                        textAlign: TextAlign.center,
                        style: TextStyle().descriptionStyle(context,
                            color: context.theme.colorScheme.primary,
                            fontSize: 16),
                      ),
                      SizedBox(
                        width: 8,
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  _buildSwitchAuthenticationButton(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchAuthenticationButton(BuildContext context) {
    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      builder: (context, state) {
        String title = "";
        switch (state.authenticationMedium) {
          case AuthenticationMedium.email:
            title = "Login using Phone Number";
            break;
          case AuthenticationMedium.emailAndPassword:
            title = " ";
            break;
          case AuthenticationMedium.phone:
            title = "Login using email address";
            break;
        }
        return OutlinedButton(
            onPressed: () => context.read<AuthenticationBloc>().add(
                AuthenticationEvent.changeAuthenticationMediumButtonPressed()),
            child: Text(title));
      },
    );
  }

  Widget _buildAuthenticationMedium(BuildContext context) {
    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      builder: (context, state) {
        switch (state.authenticationMedium) {
          case AuthenticationMedium.email:
            return TextFormField(
              style: TextStyle().descriptionStyle(context),
              autovalidateMode: state.showValidationError
                  ? AutovalidateMode.always
                  : AutovalidateMode.disabled,
              decoration: InputDecoration(
                hintText: S.current.emailPlaceholder,
                hintStyle: TextStyle().descriptionStyle(context, fontSize: 12),
                prefixIcon: const Icon(Icons.person_outline),
                border: const OutlineInputBorder(),
              ),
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
                      _ => "",
                    },
                    (_) => null,
                  ),
            );
          case AuthenticationMedium.emailAndPassword:
            return Column(
              children: [
                const EmailInputField(),
                const SizedBox(height: 16),
                const PasswordInputField(),
              ],
            );
          case AuthenticationMedium.phone:
            return PhoneFormField(
              initialValue: PhoneNumber.parse('+91'),
              style: TextStyle().descriptionStyle(
                context,
              ),
              validator: (_) => context
                  .read<AuthenticationBloc>()
                  .state
                  .credentials
                  .phoneNumber
                  .value
                  .fold(
                    (l) => switch (l) {
                      ValueFailure.empty => "Phone number is required.",
                      ValueFailure.invalid => "Invalid phone number.",
                      _ => "",
                    },
                    (_) => null,
                  ),
              // or use the controller
              // validator: PhoneValidator.compose([
              //   PhoneValidator.required(context,
              //       errorText: "Phone number is required"),
              //   PhoneValidator.validMobile(context,
              //       errorText: "Invalid phone number"),
              // ]),
              countrySelectorNavigator:
                  CountrySelectorNavigator.draggableBottomSheet(
                backgroundColor: context.theme.colorScheme.surface,
                searchBoxTextStyle: TextStyle().descriptionStyle(context),
              ),
              onChanged: (phoneNumber) =>
                  context.read<AuthenticationBloc>().add(
                        AuthenticationEvent.phoneNumberChanged(
                            phoneNumber: phoneNumber),
                      ),
              enabled: true,
              isCountrySelectionEnabled: true,
              isCountryButtonPersistent: true,
              decoration: InputDecoration(
                hintText: "Enter your phone number",
                hintStyle: TextStyle().descriptionStyle(context, fontSize: 12),
                border: const OutlineInputBorder(),
              ),
              autovalidateMode: state.showValidationError
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              countryButtonStyle: CountryButtonStyle(
                  textStyle: TextStyle().descriptionStyle(context),
                  showDialCode: true,
                  showIsoCode: false,
                  showFlag: true,
                  flagSize: 16),
            );
        }
      },
    );
  }

  Widget buildTablet(BuildContext context) {
    return Placeholder();
  }

  Widget _buildForgotPasswordRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: () {},
          child: Text(
            S.current.forgot_password,
            style: TextStyle().linkLabelStyle(context),
          ),
        ),
        Text(
          S.current.or,
          style: TextStyle().descriptionStyle(context),
        ),
        TextButton(
          onPressed: () {},
          child: Text(
            S.current.contact_support,
            style: TextStyle().linkLabelStyle(context),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider()),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child:
              Text(S.current.or, style: TextStyle().descriptionStyle(context)),
        ),
        Expanded(child: Divider()),
      ],
    );
  }

  Widget _buildSocialButton(
    BuildContext context, {
    required String text,
    required String icon,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image.asset(icon, height: 24),
          const SizedBox(width: 12),
          Text(text, style: TextStyle().buttonLabelStyle(context)),
        ],
      ),
    );
  }

  Widget _errorWidget(BuildContext context) {
    return BlocListener<AuthenticationBloc, AuthenticationState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          errorToast(context,
              errorTitle: state.errorMessage, errorDescription: null);
        }
      },
      child: SizedBox.shrink(),
    );
  }

  Widget _authenticationSuccessfulWidget(BuildContext context) {
    return BlocListener<AuthenticationBloc, AuthenticationState>(
      listener: (context, state) {
        if (state.successfulAuthenticated != null &&
            state.successfulAuthenticated == true) {
          context
              .read<AuthenticationBloc>()
              .add(AuthenticationEvent.navigated());
          context.router.navigate(OtpVerificationRoute(
            phoneNumber:
                state.authenticationMedium == AuthenticationMedium.phone
                    ? state.credentials.phoneNumber.value.fold(
                        (failure) => '',
                        (validValue) => validValue,
                      )
                    : state.credentials.emailAddress.value.fold(
                        (failure) => '',
                        (validValue) => validValue,
                      ),
          ));
        }
      },
      child: SizedBox.shrink(),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<AuthenticationBloc>()
        ..add(AuthenticationEvent.started(AuthenticationMedium.phone)),
      child: this, // this as the child Important!
    );
  }
}
