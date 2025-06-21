import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../navigation/app_router.dart';
import 'student_profile_bloc.dart';
import 'widget/profile_header.dart';

@RoutePage()
class StudentProfilePage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  final StudentInfo student;
  final int studentId;

  const StudentProfilePage(
      {super.key,
      @PathParam('studentId') required this.studentId,
      required this.student});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<StudentProfileBloc>()
        ..add(StudentProfileEvent.loadStudentProfile(studentId, student)),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.router.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black),
            onPressed: () {},
          ),
        ],
        title: BlocBuilder<StudentProfileBloc, StudentProfileState>(
          // buildWhen: (previous, current) =>
          //     current is _Loaded || current is _Loading || current is _Initial,
          buildWhen: (previous, current) {
            switch (current) {
              case Loading _:
                return true;
              case Loaded _:
                return true;
              default:
                return false;
            }
          },
          builder: (context, state) {
            return switch (state) {
              Loaded(:final studentProfile) => Text(
                  studentProfile.fullName,
                  style: const TextStyle(color: Colors.black),
                ),
              Loading _ => const Skeletonizer(
                  enabled: true,
                  child: Text('Student Name'),
                ),
              _ => const Text('Profile'),
            };
          },
        ),
      ),
      body: BlocBuilder<StudentProfileBloc, StudentProfileState>(
        builder: (context, state) {
          return switch (state) {
            Initial _ => const Center(child: Text('Loading...')),
            Loading _ => const _LoadingProfileView(),
            Loaded(:final studentProfile) =>
              _LoadedProfileView(profile: studentProfile),
            Error(:final message) => Center(child: Text('Error: $message')),
            SendingNotification() => const Center(child: Text('Loading...')),
            NotificationSent() => _studentAbsenceSuccess(context),
            NotificationError() => Center(child: Text('Error: Failed to send notification')),
          };
        },
      ),
    );
  }

  Widget _studentAbsenceSuccess(BuildContext context) {
    context.router.maybePop();
    return SizedBox.shrink();
  }
}

class _LoadingProfileView extends StatelessWidget {
  const _LoadingProfileView();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: _LoadedProfileView(
        profile: StudentInfo(),
      ),
    );
  }
}

class _LoadedProfileView extends StatelessWidget {
  final StudentInfo profile;

  const _LoadedProfileView({required this.profile});

  @override
  Widget build(BuildContext context) {
    final parent = Parents(
        fullName: '',
        phoneNumber: '',
        email: '',
        relationship: Relationship.father);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileHeader(
              name: profile.fullName,
              grade: profile.grade,
              school: "",
            ),
            const SizedBox(height: 32),
            const Text(
              'Parents Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ParentInfoSection(
                parentInfo: profile.parents.isNotEmpty
                    ? profile.parents.first ?? parent
                    : parent),
            const SizedBox(height: 16),
            _buildAddressSection(
                profile.address?.addressLine1 ?? 'No address provided'),
            const SizedBox(height: 24),
            _buildDropStatus("Status"), //profile.dropStatus
            const SizedBox(height: 40),
            _buildAbsenceButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressSection(String address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Address',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          address,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDropStatus(String status) {
    return Text(
      status,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildAbsenceButton(BuildContext context) {
    return BlocBuilder<StudentProfileBloc, StudentProfileState>(
      // buildWhen: (previous, current) =>
      //     current is SendingNotification ||
      //     current is NotificationSent ||
      //     current is NotificationError ||
      //     current is Loaded,
      buildWhen: (previous, current) => switch (current) {
        SendingNotification _ => true,
        NotificationSent _ => false,
        NotificationError _ => false,
        Initial _ => false,
        Loading _ => false,
        Loaded _ => false,
        Error _ => false,
      },
      builder: (context, state) {
        // bool isLoading = state is _SendingNotification;
        bool isLoading = context
            .select<StudentProfileBloc, bool>((bloc) => switch (bloc.state) {
                  SendingNotification _ => true,
                  NotificationSent _ => false,
                  NotificationError _ => false,
                  Initial _ => false,
                  Loading _ => false,
                  Loaded _ => false,
                  Error _ => false,
                });
        return ElevatedButton(
          onPressed: isLoading
              ? null
              // : () =>
              // context.router.navigate(AbsenceRoute(studentId: profile.id)),
              : () => context.read<StudentProfileBloc>().add(
                    StudentProfileEvent.sendAbsenceNotification(
                      profile.id,
                    ),
                  ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1F487E),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : const Text(
                  'Child absence',
                  style: TextStyle(fontSize: 16),
                ),
        );
      },
    );
  }
}
