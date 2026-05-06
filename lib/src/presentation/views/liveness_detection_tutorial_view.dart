import 'package:flutter/material.dart';

class LivenessDetectionTutorialView extends StatelessWidget {
  const LivenessDetectionTutorialView({
    super.key,
    required this.title,
    required this.startButtonText,
    required this.instructions,
    required this.onStartTap,
    required this.isDarkMode,
  });

  final String title;
  final String startButtonText;
  final List<({String title, String description})> instructions;
  final VoidCallback onStartTap;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF101216)
          : const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemBuilder: (context, index) {
                    final item = instructions[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(item.title),
                        subtitle: Text(item.description),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemCount: instructions.length,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onStartTap,
                  child: Text(startButtonText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
