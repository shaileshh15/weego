import 'package:admin/src/modules/rides/grade_dropdown/grade_drop_down_bloc.dart';
import 'package:admin/src/modules/rides/grade_dropdown/grade_drop_down_bloc.dart';
import 'package:domain/domain.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GradeDropdownWidget extends StatelessWidget {
  const GradeDropdownWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GradeDropDownBloc(),
      child: BlocBuilder<GradeDropDownBloc, GradeDropDownState>(
        builder: (context, state) {
          return SizedBox.shrink();
          // return DropdownButtonFormField2<Grade>(
          //   buttonStyleData: ButtonStyleData(),
          //   value: null,
          //   items: state.listOfGrades
          //       .map((item) => DropdownMenuItem<Grade>(
          //             value: item,
          //             child: Text(
          //               item.label,
          //             ),
          //           ))
          //       .toList(),
          //   dropdownStyleData: DropdownStyleData(
          //     decoration: BoxDecoration(
          //       borderRadius: BorderRadius.circular(15),
          //     ),
          //   ),
          //   onChanged: (value) {
          //     if (value != null) {
          //       // context
          //       //     .read<AddStudentFormBloc>()
          //       //     .add(AddStudentFormEvent
          //       //     .gradeChanged(value));
          //     }
          //   },
          // );
        },
      ),
    );
  }
}
