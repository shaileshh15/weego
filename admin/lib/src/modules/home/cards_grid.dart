import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CardsGridWidget extends StatelessWidget {
  CardsGridWidget({super.key});

  final List<Map<String, dynamic>> cardData = [
    {
      'value': '200',
      'title': 'On Time Buses',
      'buttonText': 'View Vehicles',
      'imagePath': 'assets/images/bus.png',
      'color': Color(0xFFEBFDF9),
    },
    {
      'value': '800',
      'title': 'Route Timings',
      'buttonText': 'View Route',
      'imagePath': 'assets/images/destination.png',
      'color': Color(0xFFF6E5EA),
    },
    {
      'value': '50',
      'title': 'Breakdown Reasons',
      'buttonText': 'View Reasons',
      'imagePath': 'assets/images/buzzer.png',
      'color': Color(0xFFECE5F6),
    },
    {
      'value': '20',
      'title': 'Delay Reasons',
      'buttonText': 'View Reasons',
      'imagePath': 'assets/images/clock.png',
      'color': Color(0xFFD0E5D1),
    },
    {
      'value': '100',
      'title': 'Average ETA',
      'buttonText': 'View ETA',
      'imagePath': 'assets/images/ETA.png',
      'color': Color(0xFFEBFDF9),
    },
    {
      'value': '20',
      'title': 'Reported Emergencies',
      'buttonText': 'View Tasks',
      'imagePath': 'assets/images/destination.png',
      'color': Color(0xFFE4EBF6),
    },
    {
      'value': '200',
      'title': 'Active Buses',
      'buttonText': 'View Vehicles',
      'imagePath': 'assets/images/bus.png',
      'color': Color(0xFFF6E5EA),
    },
    {
      'value': '20',
      'title': 'Total Students',
      'buttonText': 'View Reasons',
      'imagePath': 'assets/images/clock.png',
      'color': Color(0xFFE2EDF5),
    },
  ];
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = (screenWidth ~/ 150).clamp(2, 5);

    return SizedBox(
      height: 280,
      child: CupertinoScrollbar(
        controller: _scrollController,
        child: ListView.builder(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          itemCount: cardData.length,
          itemBuilder: (context, index) {
            final card = cardData[index];
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: _buildCard(
                value: card['value'],
                title: card['title'],
                buttonText: card['buttonText'],
                imagePath: card['imagePath'],
                backgroundColor: card['color'],
              ),
            );
          },
        ),
      ),
    );

    // return LayoutBuilder(
    //   builder: (context, constraints) {
    //     final double maxWidth = constraints.maxWidth;
    //     return GridView.builder(
    //       shrinkWrap: true,
    //       physics: const NeverScrollableScrollPhysics(),
    //       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    //         crossAxisCount: (maxWidth ~/ 150).clamp(2, 4),
    //         childAspectRatio: 0.9,
    //         crossAxisSpacing: 16,
    //         mainAxisSpacing: 16,
    //       ),
    //       itemCount: cardData.length,
    //       itemBuilder: (context, index) {
    //         final card = cardData[index];
    //         return _buildCard(
    //           value: card['value'],
    //           title: card['title'],
    //           buttonText: card['buttonText'],
    //           imagePath: card['imagePath'],
    //           backgroundColor: card['color'],
    //         );
    //       },
    //     );
    //   },
    // );
  }

  Widget _buildCard({
    required String value,
    required String title,
    required String buttonText,
    required String imagePath,
    required Color backgroundColor,
  }) {
    return Container(
      width: 230,
      height: 260,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          ClipPath(
            clipper: HexagonClipper(),
            child: Container(
              // color: ResColors.white,
              padding: const EdgeInsets.all(10),
              child: _buildImageWithFallback(imagePath),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          Spacer(),
          // Responsive Button
          Builder(
            builder: (context) {
              final screenWidth = MediaQuery.of(context).size.width;
              final buttonPadding = screenWidth < 400 ? 8.0 : 12.0;
              final fontSize = screenWidth < 400 ? 10.0 : 12.0;

              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 2,
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: EdgeInsets.symmetric(
                      horizontal: buttonPadding, vertical: 8),
                ),
                onPressed: () {},
                child: Text(
                  buttonText,
                  style: TextStyle(fontSize: fontSize),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildImageWithFallback(String imagePath) {
    return Image.asset(
      imagePath,
      height: 50,
      width: 50,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
          Icons.image_not_supported,
          color: Colors.grey,
          size: 40,
        );
      },
    );
  }
}

class HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final double width = size.width;
    final double height = size.height;

    final Path path = Path();
    path.moveTo(width / 2, 0);
    path.lineTo(width, height / 4);
    path.lineTo(width, 3 * height / 4);
    path.lineTo(width / 2, height);
    path.lineTo(0, 3 * height / 4);
    path.lineTo(0, height / 4);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
