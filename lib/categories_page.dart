import 'package:flutter/material.dart';
import 'sports_page.dart';
import 'politics_page.dart';
import 'movies_page.dart';
import 'andhra_page.dart';
import 'telangana_page.dart';
import 'nri_page.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: [
            CategoryItem(
              icon: Icons.sports,
              label: 'Sports',
              iconColor: Colors.blue,
              borderColor: Colors.red,
              borderWidth: 1,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SportsPage(userId: '',),
                  ),
                );
              },
            ),
            CategoryItem(
              icon: Icons.account_balance,
              label: 'Politics',
              iconColor: Colors.green,
              borderColor: Colors.red,
              borderWidth: 1,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PoliticsPage(userId: '',),
                  ),
                );
              },
            ),
            CategoryItem(
              icon: Icons.movie,
              label: 'Movies',
              iconColor: Colors.orange,
              borderColor: Colors.red,
              borderWidth: 1,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MoviesPage(userId: '',),
                  ),
                );
              },
            ),
            CategoryItem(
              icon: Icons.pin_drop,
              label: 'Andhra',
              iconColor: Colors.deepPurple,
              borderColor: Colors.red,
              borderWidth: 1,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AndhraPage(userId: '',),
                  ),
                );
              },
            ),
            CategoryItem(
              icon: Icons.history,
              label: 'Telangana',
              iconColor: Colors.cyan,
              borderColor: Colors.red,
              borderWidth: 1,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TelanganaPage(),
                  ),
                );
              },
            ),
            CategoryItem(
              icon: Icons.star_border,
              label: 'NRI',
              iconColor: Colors.amber,
              borderColor: Colors.red,
              borderWidth: 1,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NriNewsPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color borderColor;
  final double borderWidth;
  final VoidCallback onTap;

  const CategoryItem({
    super.key,
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.borderColor,
    required this.borderWidth,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 10,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 60, color: iconColor),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}