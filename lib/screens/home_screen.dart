import 'package:flutter/material.dart';
import 'map_screen.dart';
import 'report_screen.dart';
import 'education_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final String name;
  final String email;

  const HomeScreen({
    super.key,
    required this.name,
    required this.email,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      const MapScreen(),
      const ReportScreen(),
      const FloodEducationScreen(),
      ProfileScreen(
        name: widget.name,
        email: widget.email,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF1565C0),
        child: pages[_selectedIndex],
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: Colors.blue.shade700.withOpacity(0.85),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              navItem(Icons.map, "Peta", 0),
              navItem(Icons.report, "Lapor", 1),
              navItem(Icons.school, "Edukasi", 2),
              navItem(Icons.person, "Profil", 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String label, int index) {
    bool isActive = _selectedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.25) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),

        child: Row(
          children: [
            Icon(
              icon,
              size: 28,
              color: isActive ? Colors.white : Colors.white70,
            ),
            const SizedBox(width: 6),
            AnimatedOpacity(
              opacity: isActive ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Text(
                isActive ? label : "",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
