import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

class GeneralTabContent extends StatelessWidget {
  final StudentInfo student;
  final spacing = 26.0;

  const GeneralTabContent({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  context,
                  'Verification status',
                  Text(
                    'Not verified',
                    style: TextStyle().descriptionStyle(
                      context,
                      fontSize: 14,
                    ),
                  ),
                ),
                SizedBox(height: spacing),
                _buildSection(
                  context,
                  'RFID bus card',
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Card status',
                                style: TextStyle().titleFontStyle(context,
                                    fontWeight: FontWeight.normal,
                                    fontSize: 14,
                                    color: context.theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5))),
                            Text(
                              student.fullName,
                              style: TextStyle().descriptionStyle(
                                context,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('RFID note',
                                style: TextStyle().titleFontStyle(context,
                                    fontWeight: FontWeight.normal,
                                    fontSize: 14,
                                    color: context.theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5))),
                            Text(
                              student.fullName,
                              style: TextStyle().descriptionStyle(
                                context,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spacing),
                _buildSection(
                  context,
                  'Profile',
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Age',
                                style: TextStyle().titleFontStyle(context,
                                    fontWeight: FontWeight.normal,
                                    fontSize: 14,
                                    color: context.theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5))),
                            Text(
                              student.age.toString(),
                              style: TextStyle().descriptionStyle(
                                context,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Gender',
                                style: TextStyle().titleFontStyle(context,
                                    fontWeight: FontWeight.normal,
                                    fontSize: 14,
                                    color: context.theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5))),
                            Text(
                              student.gender.name.toTitleCase,
                              style: TextStyle().descriptionStyle(
                                context,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spacing),
                _buildSection(
                  context,
                  'Guardians',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: student.parents.map((guardian) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.person_outline),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    guardian?.fullName == null
                                        ? ""
                                        : "${guardian?.fullName} (primary)",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14),
                                  ),
                                  Text(
                                    guardian?.phoneNumber.toString() ?? "",
                                    style: TextStyle().descriptionStyle(
                                      context,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    guardian?.email ?? "",
                                    style: TextStyle().descriptionStyle(
                                      context,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  context,
                  'Addresses',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined),
                          SizedBox(width: 8),
                          Text(
                            student.address?.addressLine1 ?? "",
                            style: TextStyle().descriptionStyle(
                              context,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spacing),
                _buildSection(
                  context,
                  "Timing",
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(student.gradeSection?.schedule?.name ?? "",
                                style: TextStyle().titleFontStyle(context,
                                    fontWeight: FontWeight.normal,
                                    fontSize: 14,
                                    color: context.theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5))),
                            Text(
                              "Mon, Tue, Wed, Thu, Fri",
                              style: TextStyle().descriptionStyle(
                                context,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Pickup instructions',
                                    style: TextStyle().titleFontStyle(context,
                                        fontWeight: FontWeight.normal,
                                        fontSize: 14,
                                        color: context
                                            .theme.colorScheme.onSurface
                                            .withValues(alpha: 0.5))),
                                Text(
                                  student.fullName,
                                  style: TextStyle().descriptionStyle(
                                    context,
                                    fontSize: 14,
                                  ),
                                ),
                                //pickupInstructions
                              ],
                            ),
                            SizedBox(height: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Dropoff instructions',
                                    style: TextStyle().titleFontStyle(context,
                                        fontWeight: FontWeight.normal,
                                        fontSize: 14,
                                        color: context
                                            .theme.colorScheme.onSurface
                                            .withValues(alpha: 0.5))),
                                Text(
                                  student.fullName,
                                  style: TextStyle().descriptionStyle(
                                    context,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle().titleFontStyle(context,
              fontWeight: FontWeight.w500, fontSize: 18),
        ),
        Divider(),
        SizedBox(height: 8),
        content,
      ],
    );
  }
}
