import 'package:flutter/material.dart';

class DashboardSOSButton extends StatelessWidget {
  final VoidCallback? onTap;

  const DashboardSOSButton({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipPath(
              clipper: HexagonClipper(),
              child: Container(
                padding: const EdgeInsets.all(12),
                color: Colors.white,
                child: Icon(Icons.phone, color: Colors.red, size: 32),
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              "SOS",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final height = size.height;
    final width = size.width;

    path.moveTo(width / 2, 0);
    path.lineTo(width, height / 4);
    path.lineTo(width, height * 3 / 4);
    path.lineTo(width / 2, height);
    path.lineTo(0, height * 3 / 4);
    path.lineTo(0, height / 4);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}