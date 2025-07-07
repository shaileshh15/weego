import 'package:flutter/material.dart';

class DashboardOverviewCard extends StatelessWidget {
  final Widget icon;
  final String title;
  final String value;
  final Color backgroundColor;
  final double? starRating;

  const DashboardOverviewCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.backgroundColor,
    this.starRating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value.split('\n')[0],
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (value.contains('\n'))
            Text(
              value.split('\n')[1],
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          if (starRating != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < starRating!.floor()
                        ? Icons.star
                        : (index < starRating! ? Icons.star_half : Icons.star_border),
                    color: Colors.amber,
                    size: 20,
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}