import 'package:auto_route/auto_route.dart';
      import 'package:flutter/material.dart';
      import 'package:flutter_bloc/flutter_bloc.dart';
      import 'package:get_it/get_it.dart';
      import 'package:shared/shared.dart';

      import 'profile_bloc.dart';

      @RoutePage()
      class ProfilePage extends StatelessWidget
          with LogMixin
          implements AutoRouteWrapper {
        const ProfilePage({super.key});

        @override
        Widget build(BuildContext context) {
          return Scaffold(
            backgroundColor: context.theme.colorScheme.surfaceDim,
            body: SafeArea(
              child: BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // User Profile Header
                          const SizedBox(height: 20),
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: context.theme.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.person,
                              size: 50,
                              color: context.theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            state.user?.displayName ?? "N/A",
                            style: TextStyle().styleProximaNova(
                              context,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: context.theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            state.user?.email ?? "N/A",
                            style: TextStyle().styleProximaNova(
                              context,
                              fontSize: 16,
                              color: context.theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 32),
              
                          // Settings Section
                          _buildSectionTitle(context, "Account Settings"),
                          _buildSettingsOption(
                            context,
                            Icons.person_outline,
                            "Edit Profile",
                            () => _handleEditProfile(context),
                          ),
                          _buildSettingsOption(
                            context,
                            Icons.notifications_outlined,
                            "Notifications",
                            () => _handleNotifications(context),
                          ),
                          _buildSettingsOption(
                            context,
                            Icons.privacy_tip_outlined,
                            "Privacy",
                            () => _handlePrivacy(context),
                          ),
              
                          const SizedBox(height: 20),
                          _buildSectionTitle(context, "App Settings"),
                          _buildSettingsOption(
                            context,
                            Icons.help_outline,
                            "Help & Support",
                            () => _handleHelpSupport(context),
                          ),
                          _buildSettingsOption(
                            context,
                            Icons.info_outline,
                            "About",
                            () => _handleAbout(context),
                          ),
              
                          const SizedBox(height: 40),
                          // Logout Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.logout),
                              onPressed: () {
                                context.read<ProfileBloc>().add(const ProfileEvent.logout());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: context.theme.colorScheme.errorContainer,
                                foregroundColor: context.theme.colorScheme.onErrorContainer,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              label: const Text("Logout"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        }

        Widget _buildSectionTitle(BuildContext context, String title) {
          return Container(
            alignment: Alignment.centerLeft,
            margin: const EdgeInsets.only(bottom: 12),
            child: Text(
              title,
              style: TextStyle().styleProximaNova(
                context,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.theme.colorScheme.primary,
              ),
            ),
          );
        }

        Widget _buildSettingsOption(
          BuildContext context,
          IconData icon,
          String title,
          VoidCallback onTap,
        ) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            color: context.theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: context.theme.colorScheme.outlineVariant,
                width: 1,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      color: context.theme.colorScheme.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle().styleProximaNova(
                          context,
                          fontSize: 16,
                          color: context.theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: context.theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        void _handleEditProfile(BuildContext context) {
          // Navigation or logic for edit profile
        }

        void _handleNotifications(BuildContext context) {
          // Navigation or logic for notifications
        }

        void _handlePrivacy(BuildContext context) {
          // Navigation or logic for privacy settings
        }

        void _handleHelpSupport(BuildContext context) {
          // Navigation or logic for help & support
        }

        void _handleAbout(BuildContext context) {
          // Navigation or logic for about page
        }

        @override
        Widget wrappedRoute(BuildContext context) {
          return BlocProvider(
            create: (context) =>
                GetIt.instance.get<ProfileBloc>()..add(const ProfileEvent.started()),
            child: this,
          );
        }
      }