import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // State
  final Set<String> _selectedGoals = {'Reduce Anxiety'};
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final List<Map<String, String>> _circle = [
    {'name': 'Mom', 'phone': '+1 (555) 123-4567'}
  ];

  void _nextPage() async {
    if (_currentPage < 2) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasCompletedOnboarding', true);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background soft glows
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary.withAlpha(15),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.teal.withAlpha(15),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                if (_currentPage > 0) _buildHeader(),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    children: [
                      _buildWelcomePage(),
                      _buildGoalsPage(),
                      _buildSupportCirclePage(),
                    ],
                  ),
                ),
                if (_currentPage > 0)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _nextPage,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 8,
                          shadowColor: Theme.of(context).colorScheme.primary.withAlpha(50),
                        ),
                        child: Text(
                          _currentPage < 2 ? 'Continue' : 'Finish Setup',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  _pageController.previousPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut);
                },
                icon: const Icon(Icons.arrow_back),
              ),
              const Expanded(
                child: Text('MentalMesh',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 48), // balance back button
            ],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Your Journey',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text('Step $_currentPage of 2',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: LinearProgressIndicator(
              value: _currentPage / 2,
              backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(30),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Column(
      children: [
        const SizedBox(height: 24),
        const Text('MentalMesh',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 48),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          height: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary.withAlpha(25),
                Colors.teal.withAlpha(25)
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Icon(Icons.hub,
                size: 100, color: Theme.of(context).colorScheme.primary.withAlpha(50)),
          ),
        ),
        const Spacer(),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily),
            children: [
              const TextSpan(text: 'Your emotions,\n'),
              TextSpan(
                  text: 'mapped.',
                  style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            "Welcome to MentalMesh, your proactive emotional immune system. Let's start your journey to resilience.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
          ),
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 24, height: 8, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 8),
            Container(width: 8, height: 8, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withAlpha(50), shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Container(width: 8, height: 8, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withAlpha(50), shape: BoxShape.circle)),
          ],
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _nextPage,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Get Started',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Already have an account? Sign In',
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 48),
      ],
    );
  }

  Widget _buildGoalsPage() {
    final goals = [
      {'title': 'Reduce Anxiety', 'desc': 'Calm your mind and nerves', 'icon': Icons.psychology, 'color': Colors.purple},
      {'title': 'Manage Stress', 'desc': 'Find balance in daily life', 'icon': Icons.spa, 'color': Colors.teal},
      {'title': 'Improve Sleep', 'desc': 'Rest deeper and wake refreshed', 'icon': Icons.bedtime, 'color': Colors.blue},
      {'title': 'Better Focus', 'desc': 'Enhance clarity and productivity', 'icon': Icons.center_focus_strong, 'color': Colors.orange},
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        const SizedBox(height: 8),
        const Text('Choose your emotional goals',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 1.2)),
        const SizedBox(height: 8),
        const Text('Select all that apply to help us personalize your experience.',
            style: TextStyle(fontSize: 16, color: Colors.grey)),
        const SizedBox(height: 24),
        ...goals.map((g) {
          final isSelected = _selectedGoals.contains(g['title']);
          final primary = Theme.of(context).colorScheme.primary;
          final color = g['color'] as Color;
          return GestureDetector(
            onTap: () {
              setState(() {
                isSelected
                    ? _selectedGoals.remove(g['title'])
                    : _selectedGoals.add(g['title'] as String);
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? primary.withAlpha(15) : Colors.white,
                border: Border.all(
                  color: isSelected ? primary : Colors.grey.withAlpha(50),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(g['icon'] as IconData, color: color, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g['title'] as String,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(g['desc'] as String,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isSelected ? primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: isSelected ? primary : Colors.grey.withAlpha(100),
                          width: 2),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  )
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSupportCirclePage() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        const Text('Build Your Support Circle',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 1.2),
            textAlign: TextAlign.center),
        const SizedBox(height: 8),
        const Text("Invite 3-5 trusted people to receive your 'Mood Ripple' signals when you need a lift.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey)),
        const SizedBox(height: 24),
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withAlpha(15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(Icons.people_alt,
              size: 80, color: Theme.of(context).colorScheme.primary.withAlpha(100)),
        ),
        const SizedBox(height: 24),
        const Text('Full Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'e.g. Sarah Jenkins',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.withAlpha(50))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: '+1 (555) 000-0000',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.withAlpha(50))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            if (_nameController.text.isNotEmpty) {
              setState(() {
                _circle.add({
                  'name': _nameController.text,
                  'phone': _phoneController.text.isNotEmpty ? _phoneController.text : 'No number'
                });
                _nameController.clear();
                _phoneController.clear();
              });
            }
          },
          icon: const Icon(Icons.person_add),
          label: const Text('Add to Circle', style: TextStyle(fontWeight: FontWeight.bold)),
          style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        ),
        const SizedBox(height: 32),
        Text('YOUR CIRCLE (${_circle.length}/5)',
            style: const TextStyle(
                fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
        const SizedBox(height: 12),
        ..._circle.map((c) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withAlpha(30))),
              child: Row(
                children: [
                  CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(25),
                      child: Text(c['name']![0].toUpperCase(),
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(c['phone']!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                    onPressed: () => setState(() => _circle.remove(c)),
                  )
                ],
              ),
            )),
      ],
    );
  }
}
