import 'package:flutter/material.dart';

class DartConceptsScreen extends StatefulWidget {
  const DartConceptsScreen({super.key});

  @override
  State<DartConceptsScreen> createState() => _DartConceptsScreenState();
}

class _DartConceptsScreenState extends State<DartConceptsScreen> {
  // Variables and Data Types Examples
  String stringExample = 'Hello Flutter!';
  int integerExample = 42;
  double doubleExample = 3.14159;
  bool booleanExample = true;
  List<String> listExample = ['Flutter', 'Dart', 'Mobile'];
  Map<String, dynamic> mapExample = {
    'name': 'Flutter',
    'version': '3.0',
    'platform': 'Cross-platform'
  };

  // Null Safety Examples
  String? nullableString;
  late String lateString;
  String nonNullableString = 'Cannot be null';

  @override
  void initState() {
    super.initState();
    lateString = 'Initialized late';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dart Concepts'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A237E), Color(0xFF3F51B5)],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cross-Platform vs Native
            _buildSection(
              'Cross-Platform vs Native Development',
              [
                _buildInfoCard(
                  'Cross-Platform (Flutter)',
                  '• One codebase for multiple platforms\\n'
                  '• Faster development & maintenance\\n'
                  '• Consistent UI across platforms\\n'
                  '• Hot reload for quick iteration\\n'
                  '• Examples: Instagram, Google Ads, BMW',
                  Icons.phone_android,
                  Colors.green,
                ),
                _buildInfoCard(
                  'Native Development',
                  '• Platform-specific languages (Java/Kotlin, Swift)\\n'
                  '• Maximum performance & platform features\\n'
                  '• Separate codebases for each platform\\n'
                  '• Full access to device capabilities\\n'
                  '• Platform-specific UI guidelines',
                  Icons.code,
                  Colors.orange,
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Variables and Data Types
            _buildSection(
              'Variables & Data Types',
              [
                _buildCodeExample(
                  'Basic Data Types',
                  '''
// String
String name = '$stringExample';

// Numbers  
int age = $integerExample;
double pi = $doubleExample;

// Boolean
bool isFlutterAwesome = $booleanExample;

// List (Array)
List<String> frameworks = ${listExample.toString()};

// Map (Dictionary)
Map<String, dynamic> info = ${mapExample.toString()};
''',
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Null Safety
            _buildSection(
              'Null Safety',
              [
                _buildCodeExample(
                  'Null Safety Examples',
                  '''
// Non-nullable (cannot be null)
String nonNull = '$nonNullableString';

// Nullable (can be null)
String? nullable = ${nullableString ?? 'null'};

// Late initialization
late String lateVar = '$lateString';

// Safe navigation
int? length = nullable?.length;
''',
                ),
                _buildInteractiveCard(
                  'Try Null Safety',
                  'Tap to toggle nullable value',
                  () {
                    setState(() {
                      nullableString = nullableString == null 
                          ? 'Now has value!' 
                          : null;
                    });
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Control Flow
            _buildSection(
              'Control Flow',
              [
                _buildCodeExample(
                  'Conditional Statements',
                  '''
// if-else
if (age >= 18) {
  print('Adult');
} else {
  print('Minor');
}

// Ternary operator
String status = age >= 18 ? 'Adult' : 'Minor';

// Switch statement
switch (name) {
  case 'Flutter':
    print('Google\\'s UI toolkit');
    break;
  default:
    print('Unknown');
}
''',
                ),
                _buildCodeExample(
                  'Loops',
                  '''
// For loop
for (int i = 0; i < 5; i++) {
  print('Count: \$i');
}

// For-in loop
for (String framework in frameworks) {
  print('Framework: \$framework');
}

// While loop
int count = 0;
while (count < 3) {
  print('While: \$count');
  count++;
}
''',
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Functions
            _buildSection(
              'Functions',
              [
                _buildCodeExample(
                  'Function Examples',
                  '''
// Simple function
String greet(String name) {
  return 'Hello, \$name!';
}

// Arrow function
int add(int a, int b) => a + b;

// Optional parameters
void printInfo([String? message]) {
  print(message ?? 'No message');
}

// Named parameters
void createUser({required String name, int? age}) {
  print('User: \$name, Age: \$age');
}

// Function as parameter
void processData(List<int> data, Function(int) processor) {
  data.forEach(processor);
}
''',
                ),
                _buildInteractiveCard(
                  'Test Functions',
                  'Greeting: ${_greet("Flutter Developer")}\\n'
                  'Add 5 + 3 = ${_add(5, 3)}',
                  () {
                    setState(() {
                      stringExample = _greet("Updated!");
                    });
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // OOP Concepts
            _buildSection(
              'Object-Oriented Programming',
              [
                _buildCodeExample(
                  'Classes & Objects',
                  '''
class Person {
  // Properties
  String name;
  int age;
  
  // Constructor
  Person(this.name, this.age);
  
  // Named constructor
  Person.baby(this.name) : age = 0;
  
  // Method
  void introduce() {
    print('Hi, I\\'m \$name, \$age years old');
  }
  
  // Getter
  bool get isAdult => age >= 18;
  
  // Setter
  set updateAge(int newAge) {
    if (newAge >= 0) age = newAge;
  }
}

// Inheritance
class Student extends Person {
  String school;
  
  Student(String name, int age, this.school) 
    : super(name, age);
  
  @override
  void introduce() {
    super.introduce();
    print('I study at \$school');
  }
}

// Abstract class
abstract class Animal {
  void makeSound();
}

class Dog extends Animal {
  @override
  void makeSound() {
    print('Woof!');
  }
}
''',
                ),
                _buildInteractiveCard(
                  'Create Objects',
                  _getDemoPersonInfo(),
                  () {
                    setState(() {
                      // This would create new person instances
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A237E),
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildCodeExample(String title, String code) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String content, IconData icon, Color color) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style: const TextStyle(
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
    );
  }

  Widget _buildInteractiveCard(String title, String content, VoidCallback onTap) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.touch_app,
                    color: Color(0xFF1A237E),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                content,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper functions for examples
  String _greet(String name) {
    return 'Hello, $name!';
  }

  int _add(int a, int b) => a + b;

  String _getDemoPersonInfo() {
    return 'Person example:\\n'
           'Name: John Doe\\n'
           'Age: 25\\n'
           'Is Adult: ${25 >= 18}\\n\\n'
           'Student example:\\n'
           'Name: Jane Smith\\n'
           'Age: 20\\n'
           'School: Flutter University';
  }
}