import 'package:flutter/material.dart';

class CopingScreen extends StatefulWidget {
  const CopingScreen({super.key});

  @override
  State<CopingScreen> createState() => _CopingScreenState();
}

class _CopingScreenState extends State<CopingScreen> with TickerProviderStateMixin {
  late AnimationController _breathController;
  late Animation<double> _breathAnimation;
  bool _isBreathing = false;
  String _breathPhase = 'Tap to begin';

  // State for Grounding 5-4-3-2-1
  bool _isGrounding = false;
  int _groundingStep = 5;
  String _groundingPrompt = 'Find 5 things you can SEE';

  // State for Body Scan
  bool _isBodyScan = false;
  int _bodyScanStep = 0;
  final List<String> _bodyScanPhases = [
    'Focus on your toes. Notice any tension.',
    'Moving up to your calves. Let them relax.',
    'Focus on your stomach. Take a deep breath.',
    'Relax your shoulders and chest.',
    'Relax your jaw and forehead.',
    'Complete! You feel grounded and relaxed.'
  ];

  // State for Progressive Relaxation
  bool _isProgressive = false;
  bool _isTensing = true;
  String _progressivePhase = 'Tap to start';
  AnimationController? _progressiveController;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _breathAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
  }

  void _toggleBreathing() {
    _resetAllTechniques();
    if (_isBreathing) {
      _breathController.stop();
      setState(() {
        _isBreathing = false;
        _breathPhase = 'Tap to begin';
      });
    } else {
      setState(() => _isBreathing = true);
      _runBreathingCycle();
    }
  }

  void _toggleGrounding() {
    _resetAllTechniques();
    if (_isGrounding) {
      setState(() => _isGrounding = false);
    } else {
      setState(() {
        _isGrounding = true;
        _groundingStep = 5;
        _groundingPrompt = 'Find 5 things you can SEE';
      });
    }
  }

  void _nextGroundingStep() {
    setState(() {
      _groundingStep--;
      switch (_groundingStep) {
        case 4: _groundingPrompt = 'Find 4 things you can FEEL'; break;
        case 3: _groundingPrompt = 'Find 3 things you can HEAR'; break;
        case 2: _groundingPrompt = 'Find 2 things you can SMELL'; break;
        case 1: _groundingPrompt = 'Find 1 good thing about YOURSELF'; break;
        case 0: 
          _isGrounding = false; 
          _showCompletion('Grounding Complete!', 'You did great.');
          break;
      }
    });
  }

  void _toggleBodyScan() {
    _resetAllTechniques();
    if (_isBodyScan) {
      setState(() => _isBodyScan = false);
    } else {
      setState(() {
        _isBodyScan = true;
        _bodyScanStep = 0;
      });
    }
  }

  void _nextBodyScanStep() {
    setState(() {
      _bodyScanStep++;
      if (_bodyScanStep >= _bodyScanPhases.length - 1) {
        _showCompletion('Body Scan Complete!', 'Your body is completely relaxed.');
        _isBodyScan = false;
      }
    });
  }

  void _toggleProgressive() {
    _resetAllTechniques();
    if (_isProgressive) {
      _progressiveController?.stop();
      setState(() {
        _isProgressive = false;
        _progressivePhase = 'Tap to start';
      });
    } else {
      setState(() {
        _isProgressive = true;
        _isTensing = true;
      });
      _runProgressiveCycle();
    }
  }

  Future<void> _runProgressiveCycle() async {
    _progressiveController = AnimationController(vsync: this, duration: const Duration(seconds: 5));
    final groups = ['Hands & Arms', 'Face & Neck', 'Chest & Core', 'Legs & Feet'];
    
    for (String group in groups) {
      if (!_isProgressive) break;
      
      setState(() {
        _isTensing = true;
        _progressivePhase = 'TENSE: $group (5s)';
      });
      _progressiveController!.duration = const Duration(seconds: 5);
      await _progressiveController!.forward(from: 0);
      
      if (!_isProgressive) break;
      
      setState(() {
        _isTensing = false;
        _progressivePhase = 'RELEASE & RELAX (10s)';
      });
      _progressiveController!.duration = const Duration(seconds: 10);
      await _progressiveController!.forward(from: 0);
    }
    
    if (_isProgressive && mounted) {
      setState(() {
        _isProgressive = false;
        _progressivePhase = 'Complete';
      });
      _showCompletion('Progressive Relaxation Complete', 'All major muscle groups released.');
    }
  }

  void _resetAllTechniques() {
    _breathController.stop();
    _progressiveController?.stop();
    setState(() {
      _isBreathing = false;
      _isGrounding = false;
      _isBodyScan = false;
      _isProgressive = false;
    });
  }

  void _showCompletion(String title, String subtitle) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(subtitle),
          ],
        ),
        backgroundColor: Colors.teal,
        duration: const Duration(seconds: 4),
      )
    );
  }

  Future<void> _runBreathingCycle() async {
    while (_isBreathing) {
      setState(() => _breathPhase = 'Inhale');
      await _breathController.forward();
      if (!_isBreathing) break;
      
      setState(() => _breathPhase = 'Hold (4s)');
      await Future.delayed(const Duration(seconds: 4));
      if (!_isBreathing) break;
      
      setState(() => _breathPhase = 'Exhale');
      await _breathController.reverse();
      if (!_isBreathing) break;
      
      setState(() => _breathPhase = 'Hold (4s)');
      await Future.delayed(const Duration(seconds: 4));
    }
  }

  @override
  void dispose() {
    _breathController.dispose();
    _progressiveController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          Container(color: Theme.of(context).scaffoldBackgroundColor),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildActiveBreathing(),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 32, 20, 16),
                    child: Text('Explore Techniques', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  _buildTechniquesList(),
                ],
              ),
            ),
          )
        ],
      ),
      bottomNavigationBar: const _CustomBottomNav(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ClipRect(
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor.withAlpha(200),
            border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.primary.withAlpha(25))),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.primary),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, '/home');
                }
              },
            ),
            title: const Text('Coping Assistant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                    builder: (context) => Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('About Coping Exercises', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          const Text('These evidence-based exercises are designed to help regulate your nervous system. Box Breathing helps lower your heart rate, Grounding re-centers your mind in panic, and Body Scan/Progressive Relaxation release stored kinetic tension from stress.'),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          )
                        ],
                      ),
                    )
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveBreathing() {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: primary.withAlpha(15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primary.withAlpha(25)),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: _toggleBreathing,
            child: SizedBox(
              height: 180,
              width: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _breathAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _breathAnimation.value * 1.25,
                        child: Container(
                          decoration: BoxDecoration(color: primary.withAlpha(30), shape: BoxShape.circle),
                        ),
                      );
                    },
                  ),
                  AnimatedBuilder(
                    animation: _breathAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _breathAnimation.value * 1.1,
                        child: Container(
                          decoration: BoxDecoration(color: primary.withAlpha(50), shape: BoxShape.circle),
                        ),
                      );
                    },
                  ),
                  AnimatedBuilder(
                    animation: _breathAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _breathAnimation.value,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: primary.withAlpha(100), blurRadius: 40)],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _isBreathing ? _breathPhase : 'Start',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Box Breathing', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(_isBreathing ? 'Follow the rhythm...' : 'Tap circle to begin', style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildTechniquesList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _TechniqueCard(
            title: 'Box Breathing (4 min)',
            desc: 'Calm your nervous system with rhythmic breathing.',
            icon: Icons.air,
            color: Theme.of(context).colorScheme.primary,
            isActive: _isBreathing,
            onTap: _toggleBreathing,
            child: _isBreathing ? null : null, // Uses the top active visualizer
          ),
          _TechniqueCard(
            title: 'Grounding 5-4-3-2-1',
            desc: 'Reconnect with the present moment using your senses.',
            icon: Icons.filter_5,
            color: Colors.teal,
            isActive: _isGrounding,
            onTap: _toggleGrounding,
            child: _isGrounding ? _buildGroundingStepper() : null,
          ),
          _TechniqueCard(
            title: 'Full Body Scan',
            desc: 'Release tension by focusing on each part of your body.',
            icon: Icons.accessibility_new,
            color: Colors.blue,
            isActive: _isBodyScan,
            onTap: _toggleBodyScan,
            child: _isBodyScan ? _buildBodyScanStepper() : null,
          ),
          _TechniqueCard(
            title: 'Progressive Relaxation',
            desc: 'Tense and release muscle groups to achieve deep calm.',
            icon: Icons.self_improvement,
            color: Colors.orange,
            isActive: _isProgressive,
            onTap: _toggleProgressive,
            child: _isProgressive ? _buildProgressiveStepper() : null,
          ),
        ],
      ),
    );
  }

  Widget _buildGroundingStepper() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(color: Colors.teal.withAlpha(20), borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Text('Step $_groundingStep', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
              const SizedBox(height: 8),
              Text(_groundingPrompt, style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _nextGroundingStep,
                style: FilledButton.styleFrom(backgroundColor: Colors.teal),
                child: const Text('Next'),
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _buildBodyScanStepper() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(color: Colors.blue.withAlpha(20), borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              const Text('Focus Area:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              const SizedBox(height: 8),
              Text(_bodyScanPhases[_bodyScanStep], style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < _bodyScanPhases.length - 1; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _bodyScanStep ? 12 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i <= _bodyScanStep ? Colors.blue : Colors.grey.shade300,
                        shape: BoxShape.circle,
                      ),
                    )
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _nextBodyScanStep,
                style: FilledButton.styleFrom(backgroundColor: Colors.blue),
                child: const Text('Move Up'),
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _buildProgressiveStepper() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(color: _isTensing ? Colors.redAccent.withAlpha(20) : Colors.green.withAlpha(20), borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Text(_progressivePhase, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _isTensing ? Colors.redAccent : Colors.green), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              if (_progressiveController != null)
                AnimatedBuilder(
                  animation: _progressiveController!,
                  builder: (context, child) {
                    return LinearProgressIndicator(
                      value: _progressiveController!.value,
                      backgroundColor: Colors.grey.shade200,
                      color: _isTensing ? Colors.redAccent : Colors.green,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    );
                  }
                )
            ],
          ),
        )
      ],
    );
  }
}

class _TechniqueCard extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final bool isActive;
  final VoidCallback? onTap;
  final Widget? child;

  const _TechniqueCard({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
    required this.isActive,
    this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withAlpha(40)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(color: color.withAlpha(25)),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 48, color: color.withAlpha(150)),
                if (isActive)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withAlpha(200), borderRadius: BorderRadius.circular(12)),
                      child: Text('Active Now', style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                FilledButton(
                  onPressed: onTap ?? () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: isActive ? Colors.grey.shade300 : Theme.of(context).colorScheme.primary,
                    foregroundColor: isActive ? Colors.black87 : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(isActive ? 'Reset' : 'Start'),
                )
              ],
            ),
          ),
          if (child != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: child!,
            )
        ],
      ),
    );
  }
}

class _CustomBottomNav extends StatelessWidget {
  const _CustomBottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 24, top: 12, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withAlpha(240),
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.primary.withAlpha(25))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.home_outlined, label: 'Home', isSelected: false, route: '/home'),
          _NavItem(icon: Icons.monitor_heart, label: 'Coping', isSelected: true, route: '/coping'),
          _NavItem(icon: Icons.menu_book, label: 'Journal', isSelected: false, route: '/journal'),
          _NavItem(icon: Icons.group_outlined, label: 'Support', isSelected: false, route: '/support'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final String route;

  const _NavItem({required this.icon, required this.label, required this.isSelected, required this.route});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: () {
        if (!isSelected) Navigator.pushReplacementNamed(context, route);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isSelected ? primary : Colors.grey, size: 24),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? primary : Colors.grey)),
        ],
      ),
    );
  }
}
