import 'package:flutter/material.dart';

class AetherLorePage extends StatefulWidget {
  const AetherLorePage({super.key});

  @override
  State<AetherLorePage> createState() => _AetherLorePageState();
}

class _AetherLorePageState extends State<AetherLorePage> with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.0, end: 15.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Aether Lore",
        style:TextStyle(
          fontWeight: FontWeight.bold,
          color: Color.fromARGB(255, 62, 66, 67),
        ),
      ),
        backgroundColor: Colors.pink[200],
        elevation: 0,
      ),
      body: Center(
        child: AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Card(
              color: Colors.white,
              elevation: 5,
              shadowColor: Colors.pink[200]?.withOpacity(0.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              margin: const EdgeInsets.all(24),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.withOpacity(0.4),
                            blurRadius: _glowAnimation.value,
                            spreadRadius: _glowAnimation.value / 3,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.auto_awesome, size: 80, color: Colors.pink),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "The Aether remembers every hero.\n\n"
                       "Power is not given.\nIt is forged.",
                       textAlign: TextAlign.center,
                       style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        ),
                      ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink[200],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      onPressed: () {},
                      child: const Text("Explore the Lore"),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
