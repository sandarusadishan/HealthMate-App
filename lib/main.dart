import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/dashboard/health_provider.dart';
import 'features/dashboard/dashboard_screen.dart'; // Import the new dashboard screen
import 'features/history/history_screen.dart';
import 'features/reports/report_screen.dart'; // Import the new Report Screen

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HealthProvider()),
      ],
      child: const HealthMateApp(),
    ),
  );
}

class HealthMateApp extends StatelessWidget {
  const HealthMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HealthMate',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF009688), // Teal
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Off-white
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF009688),
          primary: const Color(0xFF009688),
          secondary: const Color(0xFF17A2B8), // Teal accent
          background: const Color(0xFFF8F9FA),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F9FA),
          foregroundColor: Color(0xFF009688),
          elevation: 0,
        ),
      ),
      home: const MainContainer(),
    );
  }
}

class MainContainer extends StatefulWidget {
  const MainContainer({super.key});

  @override
  State<MainContainer> createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  int _currentIndex = 0; // 0=Dashboard, 1=Reports, 2=History

  // List of the 3 pages
  final List<Widget> _pages = [
    const DashboardScreen(),
    const ReportScreen(), // <--- New Graph Screen added in the middle
    const HistoryScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Fetch data from the database as soon as the app starts
    Provider.of<HealthProvider>(context, listen: false).loadRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Show the selected page
      body: _pages[_currentIndex],

      // Modern Bottom Navigation Bar
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: Color(0xFF009688)),
            label: 'Dashboard',
          ),
          // --- New Reports Tab ---
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: Color(0xFF009688)),
            label: 'Reports',
          ),
          // ---------------------------
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: Color(0xFF009688)),
            label: 'History',
          ),
        ],
      ),

      // The large Add button
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        backgroundColor: const Color(0xFF009688),
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // Dialog Box for adding data
  void _showAddDialog(BuildContext context) {
    final stepsController = TextEditingController();
    final caloriesController = TextEditingController();
    final waterController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.add_circle, color: Color(0xFF009688)),
            SizedBox(width: 10),
            Text("New Entry"),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(stepsController, "Steps", Icons.directions_walk),
              const SizedBox(height: 10),
              _buildTextField(caloriesController, "Calories (kcal)", Icons.local_fire_department),
              const SizedBox(height: 10),
              _buildTextField(waterController, "Water (ml)", Icons.water_drop),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final steps = int.tryParse(stepsController.text) ?? 0;
              final cal = int.tryParse(caloriesController.text) ?? 0;
              final water = int.tryParse(waterController.text) ?? 0;

              Provider.of<HealthProvider>(context, listen: false).addRecord(steps, cal, water);
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text("Great job! Entry added."),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  backgroundColor: Colors.green[600],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF009688),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Save Record", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }
}