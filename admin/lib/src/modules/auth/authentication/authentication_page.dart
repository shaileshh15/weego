import 'package:admin/src/navigation/app_router.dart';
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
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
          child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.theme.colorScheme.primaryContainer,
                    Colors.white,
                  ],
                ),
              ),
              child: Assets.images.loginImage
                  .image(height: MediaQuery.of(context).size.height)),
        ),
        Expanded(
          child: buildSingleChildScrollView(context),
        ),
      ],
    );
  }

  Widget buildSingleChildScrollView(BuildContext context) {
    return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 80),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _authenticationSuccessfulWidget(context),
                  _errorWidget(context),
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
                  const EmailInputField(),
                  const SizedBox(height: 16),
                  const PasswordInputField(),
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
        );
  }

  Widget buildMobile(BuildContext context) {
    return Center(child: buildSingleChildScrollView(context));
  }

  Widget buildTablet(BuildContext context) {
    return Center(child: buildSingleChildScrollView(context));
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
          successToast(context,
              title: "Authentication Successful", description: null);
          context.read<AuthenticationBloc>().add(AuthenticationEvent.navigated());
          context.router.replaceAll([DashboardRoute()]);
        }
      },
      child: SizedBox.shrink(),
    );
  }

  Widget _buildTextField({
    required String hintText,
    required IconData prefixIcon,
    bool isPassword = false,
  }) {
    return TextField(
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(text),
    );
  }

  Widget _buildForgotPasswordRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: () {
            //context.router.push(ForgotPasswordRoute());
          },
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

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<AuthenticationBloc>()
        ..add(
            AuthenticationEvent.started(AuthenticationMedium.emailAndPassword)),
      child: this, // this as the child Important!
    );
  }
}
