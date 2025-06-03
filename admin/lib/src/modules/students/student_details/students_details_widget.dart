import 'package:admin/src/modules/students/student_details/student_details_bloc.dart';
import 'package:admin/src/modules/students/student_details/tabs/changelog/change_log_tab_widget.dart';
import 'package:admin/src/modules/students/student_details/tabs/general/general_tab_widget.dart';
import 'package:admin/src/modules/students/student_details/tabs/rides/rides_tab_widget.dart';
import 'package:admin/src/modules/students/student_details/tabs/routes/routes_tab_widget.dart';
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class StudentDetailsWidget extends StatelessWidget {
  const StudentDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class StudentsDetailsWidget extends StatefulWidget {
  final StudentInfo student;

  const StudentsDetailsWidget({super.key, required this.student});

  @override
  State<StudentsDetailsWidget> createState() => _StudentsDetailsWidgetState();
}

class _StudentsDetailsWidgetState extends State<StudentsDetailsWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _sheet = GlobalKey();
  final _controller = DraggableScrollableController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _controller.addListener(_onChanged);
  }

  DraggableScrollableSheet get sheet =>
      (_sheet.currentWidget as DraggableScrollableSheet);

  void _onChanged() {
    final currentSize = _controller.size;
    if (currentSize <= 0.05) _collapse();
  }

  void _collapse() => _animateSheet(sheet.snapSizes!.first);

  void _anchor() => _animateSheet(sheet.snapSizes!.last);

  void _expand() => _animateSheet(sheet.maxChildSize);

  void _hide() => _animateSheet(sheet.minChildSize);

  void _animateSheet(double size) {
    _controller.animateTo(
      size,
      duration: const Duration(milliseconds: 50),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return DraggableScrollableSheet(
        builder: (BuildContext context, ScrollController scrollController) {
          return BlocProvider(
            create: (context) =>
                GetIt.instance.get<StudentDetailsBloc>(param1: null)
                  ..add(StudentDetailsEvent.started(widget.student.id)),
            child: BlocBuilder<StudentDetailsBloc, StudentDetailsState>(
              builder: (context, state) {
                return switch (state) {
                  Loading _ => Center(child: CircularProgressIndicator()),
                  Loaded(student: final student) => buildLoadedState(context, student),
                  Error(message: final message) => Text(message),
                  _ => const SizedBox.shrink(),
                };
              },
            ),
          );
        },
        key: _sheet,
        initialChildSize: 0.8,
        maxChildSize: 1,
        minChildSize: 0,
        expand: false,
        snap: true,
        snapSizes: [
          60 / constraints.maxHeight,
          0.5,
        ],
      );
    });
  }

  Container buildLoadedState(BuildContext context, StudentInfo student) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildHeader(context, student),
            Divider(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  GeneralTabContent(student: student),
                  RoutesTabWidget(student: student),
                  RidesTabWidget(),
                  ChangeLogTabWidget(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, StudentInfo student) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Assets.images.logo.svg(width: 30, height: 30),
          // CircleAvatar(
          //   backgroundImage: Icons.person,
          //   radius: 30,
          // ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                student.fullName,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                student.fullName,
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          Spacer(),
          ElevatedButton(
            onPressed: () {},
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Manage student'),
                Icon(Icons.keyboard_arrow_down),
              ],
            ),
          ),
          SizedBox(width: 16),
          IconButton(
            icon: Icon(Icons.close),
            onPressed: () {
              context.router.maybePop();
              // context
              //     .read<StudentBloc>()
              //     .add(StudentEvent.closeStudentDetails());
              // Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      indicatorColor: Colors.green,
      labelColor: Colors.black,
      unselectedLabelColor: Colors.grey,
      tabAlignment: TabAlignment.center,
      dividerHeight: 1,
      tabs: [
        Tab(text: 'General'),
        Tab(text: 'Routes'),
        Tab(text: 'Rides'),
        Tab(text: 'Change Log'),
      ],
    );
  }
}
