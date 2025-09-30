import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Learning App'),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1A237E),
                Color(0xFF3F51B5),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF5F5F5),
              Color(0xFFE3F2FD),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Learn Flutter Development',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Explore Flutter concepts with interactive examples',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildLearningCard(
                        context,
                        'Dart Concepts',
                        'Variables, Functions, OOP, Null Safety',
                        Icons.code,
                        '/dart-concepts',
                      ),
                      _buildLearningCard(
                        context,
                        'Basic Widgets',
                        'Text, Container, Row, Column, Image',
                        Icons.widgets,
                        '/widget-concepts',
                      ),
                      _buildLearningCard(
                        context,
                        'Layout & Design',
                        'Padding, ListView, GridView, Stack',
                        Icons.design_services,
                        '/layout-concepts',
                      ),
                      _buildLearningCard(
                        context,
                        'Forms & Input',
                        'TextField, Button, Validation',
                        Icons.input,
                        '/forms',
                      ),
                      _buildLearningCard(
                        context,
                        'State Management',
                        'setState, Lifting State, Provider',
                        Icons.settings,
                        '/state-management',
                      ),
                      _buildLearningCard(
                        context,
                        'Navigation',
                        'Routes, Push/Pop, Data Passing',
                        Icons.navigation,
                        '/navigation',
                      ),
                      _buildLearningCard(
                        context,
                        'HTTP & JSON',
                        'API Calls, JSON Parsing, REST',
                        Icons.cloud,
                        '/http',
                      ),
                      _buildLearningCard(
                        context,
                        'Cross-Platform',
                        'Native vs Cross-Platform Concepts',
                        Icons.phone_android,
                        '/dart-concepts', // Will show platform info here
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A237E).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF1A237E).withOpacity(0.3),
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📚 Flutter Learning Path',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• Start with Dart Concepts to understand the language\\n'
                        '• Learn Basic Widgets for UI components\\n'
                        '• Master Layout & Design for beautiful interfaces\\n'
                        '• Build interactive Forms & Input handling\\n'
                        '• Understand State Management patterns\\n'
                        '• Implement Navigation between screens\\n'
                        '• Connect to APIs with HTTP & JSON',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLearningCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    String route,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.pushNamed(context, route);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A237E).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: const Color(0xFF1A237E),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}