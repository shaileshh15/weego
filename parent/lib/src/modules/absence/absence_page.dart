import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'absence_bloc.dart';
import 'widgets/calendar_widget.dart';
import 'widgets/category_selection.dart';

@RoutePage()
class AbsencePage extends StatelessWidget implements AutoRouteWrapper {
  final int studentId;

  const AbsencePage(
      {super.key, @PathParam('studentId') required this.studentId});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<AbsenceBloc>()
        ..add(AbsenceEvent.initialize(studentId)),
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
        title: const Text(
          'Child absence notification',
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.router.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: BlocConsumer<AbsenceBloc, AbsenceState>(
        listenWhen: (previous, current) =>
            previous.isSuccess != current.isSuccess ||
            previous.error != current.error,
        listener: (context, state) {
          if (state.isSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Absence notification submitted successfully')),
            );
            context.router.pop();
          }

          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error!)),
            );
          }
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const _LoadingView();
          }

          return _ContentView(state: state);
        },
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: _ContentView(
        state: AbsenceState.initial().copyWith(
          selectedMonth: DateTime.now(),
          selectedDate: DateTime.now(),
        ),
      ),
    );
  }
}

class _ContentView extends StatelessWidget {
  final AbsenceState state;

  const _ContentView({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Calendar section
                  CalendarWidget(
                    selectedMonth: state.selectedMonth ?? DateTime.now(),
                    selectedDate: state.selectedDate,
                    markedDates: state.markedDates,
                    onMonthChanged: (month) => context.read<AbsenceBloc>().add(
                          AbsenceEvent.changeMonth(month),
                        ),
                    onDateSelected: (date) => context.read<AbsenceBloc>().add(
                          AbsenceEvent.selectDate(date),
                        ),
                  ),

                  const SizedBox(height: 20),

                  // Unavailability section
                  const Text(
                    'Unavailability from',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Selected date display
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          state.formattedSelectedDate,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today,
                          color: Colors.grey,
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Category selection
                  const Text(
                    'Select Category',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 16),

                  CategorySelection(
                    selectedCategory: state.selectedCategory,
                    onCategorySelected: (category) =>
                        context.read<AbsenceBloc>().add(
                              AbsenceEvent.selectCategory(category),
                            ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Submit Button
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: state.isSubmitting
                  ? null
                  : () => context.read<AbsenceBloc>().add(
                        const AbsenceEvent.submitNotification(),
                      ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F487E),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                disabledBackgroundColor: Colors.grey,
              ),
              child: state.isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Submit',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
