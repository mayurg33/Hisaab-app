import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/app_state.dart';
import 'screens/dashboard.dart';
import 'screens/transactions.dart';
import 'screens/debts.dart';
import 'widgets/voice_assistant_button.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const FarmerApp(),
    ),
  );
}

class FarmerApp extends StatelessWidget {
  const FarmerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hisaab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  late PageController _pageController;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const TransactionScreen(),
    const DebtScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isHi = appState.isHindi;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100.0),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD), // Light Pastel Blue
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                spreadRadius: 2,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
            child: Stack(
              children: [
                // Layered Gradient
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFE3F2FD), Color(0xFFF3E5F5)], // Blue to Lavender Pastel
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
                // Decorative Glass Circle
                Positioned(
                  right: -40,
                  top: -20,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isHi ? 'हिसाब' : 'Hisaab',
                              style: GoogleFonts.montserrat(
                                color: Colors.blueGrey.shade900,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                            Text(
                              isHi ? 'आपका डिजिटल मुनीम' : 'Your Digital Accountant',
                              style: GoogleFonts.poppins(
                                color: Colors.blueGrey.shade700,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () => _showApiKeyDialog(context, appState),
                          borderRadius: BorderRadius.circular(25),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Icon(Icons.settings, color: Colors.blueGrey.shade900, size: 20),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => appState.toggleLanguage(),
                          borderRadius: BorderRadius.circular(25),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.language, color: Colors.blueGrey.shade900, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  isHi ? 'ENG' : 'हिंदी',
                                  style: TextStyle(
                                    color: Colors.blueGrey.shade900,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _buildFab(context, appState),
      body: Padding(
        padding: const EdgeInsets.only(top: 110), // Offset for extended AppBar
        child: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          children: _screens,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: isHi ? 'डैशबोर्ड' : 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long),
            label: isHi ? 'लेन-देन' : 'History',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.people),
            label: isHi ? 'उधार' : 'Debts',
          ),
        ],
      ),
    );
  }

  Widget _buildFab(BuildContext context, AppState appState) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_selectedIndex == 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: FloatingActionButton.small(
              heroTag: 'add_transaction',
              onPressed: () => TransactionScreen.showAddDialog(context),
              backgroundColor: Colors.green.shade700,
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        if (_selectedIndex == 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: FloatingActionButton.small(
              heroTag: 'add_debt',
              onPressed: () => DebtScreen.showAddDialog(context),
              backgroundColor: Colors.deepPurple,
              child: const Icon(Icons.person_add, color: Colors.white),
            ),
          ),
        const VoiceAssistantButton(key: ValueKey('global_voice_assistant')),
      ],
    );
  }

  void _showApiKeyDialog(BuildContext context, AppState appState) {
    final controller = TextEditingController(text: appState.geminiApiKey);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('AI Voice Assistant Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter Gemini API Key for advanced AI parsing:'),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'API Key',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.setApiKey(controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
