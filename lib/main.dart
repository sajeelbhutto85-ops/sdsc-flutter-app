import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

const Color kTeal = Color(0xFF0D9488);
const Color kCyan = Color(0xFF06B6D4);
const Color kBg = Color(0xFFF2F7F7);
const Color kDark = Color(0xFF0F172A);

const LinearGradient kGradient = LinearGradient(
  colors: [kTeal, kCyan],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

List<BoxShadow> softShadow = [
  BoxShadow(
    color: Colors.black.withOpacity(0.06),
    blurRadius: 16,
    offset: const Offset(0, 6),
  ),
];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SDSCApp());
}

class SDSCApp extends StatelessWidget {
  const SDSCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Disease Symptoms Checker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kTeal),
        scaffoldBackgroundColor: kBg,
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator(color: kTeal)));
          }
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          return const AuthScreen();
        },
      ),
    );
  }
}

// ==================== SHARED WIDGETS ====================
class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;

  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    return Opacity(
      opacity: disabled ? 0.7 : 1,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: kGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: kTeal.withOpacity(0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onPressed,
            child: Center(
              child: loading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration inputDecoration(String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: kTeal),
    filled: true,
    fillColor: const Color(0xFFF1F5F9),
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: kTeal, width: 1.5),
    ),
  );
}

// ==================== 1. LOGIN & SIGNUP SCREEN ====================
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool isLoading = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  Future<void> _submitAuth() async {
    setState(() => isLoading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        await cred.user?.updateDisplayName(_nameController.text.trim());
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'Authentication failed'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: kGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.health_and_safety, size: 56, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Smart Disease\nSymptoms Checker',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isLogin ? 'Welcome back, stay healthy!' : 'Create your health account',
                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          isLogin ? 'Login' : 'Sign Up',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kDark),
                        ),
                        const SizedBox(height: 20),
                        if (!isLogin) ...[
                          TextField(
                            controller: _nameController,
                            decoration: inputDecoration('Full Name', Icons.person_outline),
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: inputDecoration('Email Address', Icons.email_outlined),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: inputDecoration('Password', Icons.lock_outline),
                        ),
                        const SizedBox(height: 22),
                        GradientButton(
                          label: isLogin ? 'Login' : 'Create Account',
                          loading: isLoading,
                          onPressed: isLoading ? null : _submitAuth,
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: () => setState(() => isLogin = !isLogin),
                          child: Text(
                            isLogin ? "Don't have an account? Sign Up" : "Already have an account? Login",
                            style: const TextStyle(color: kTeal, fontWeight: FontWeight.w600),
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
      ),
    );
  }
}

// ==================== 2. MAIN NAVIGATION SCREEN ====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    SymptomCheckerTab(),
    MedicalSlipsTab(),
    EmergencyTab(),
  ];

  final List<String> _subtitles = const [
    'How are you feeling today?',
    'Your saved medical reports',
    'Help is just a call away',
  ];

  String _userName(User? user) {
    final name = user?.displayName;
    if (name != null && name.trim().isNotEmpty) return name.trim();
    final email = user?.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'there';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 12, 24),
            decoration: const BoxDecoration(
              gradient: kGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white.withOpacity(0.25),
                  child: const Icon(Icons.person, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StreamBuilder<User?>(
                    stream: FirebaseAuth.instance.userChanges(),
                    builder: (context, snapshot) {
                      final name = _userName(snapshot.data ?? FirebaseAuth.instance.currentUser);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $name 👋',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _subtitles[_selectedIndex],
                            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  tooltip: 'Logout',
                  onPressed: () => FirebaseAuth.instance.signOut(),
                ),
              ],
            ),
          ),
          Expanded(child: _pages[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: kTeal.withOpacity(0.18),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.medical_services_outlined),
              selectedIcon: Icon(Icons.medical_services, color: kTeal),
              label: 'Check Symptoms',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: kTeal),
              label: 'Saved Slips',
            ),
            NavigationDestination(
              icon: Icon(Icons.emergency_outlined),
              selectedIcon: Icon(Icons.emergency, color: kTeal),
              label: 'Emergency',
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== 3. SYMPTOM CHECKER TAB ====================
class SymptomCheckerTab extends StatefulWidget {
  const SymptomCheckerTab({super.key});

  @override
  State<SymptomCheckerTab> createState() => _SymptomCheckerTabState();
}

class _SymptomCheckerTabState extends State<SymptomCheckerTab> {
  final List<String> allSymptoms = [
    'Fever', 'Cough', 'Headache', 'Fatigue', 'Sore Throat',
    'Body Ache', 'Nausea', 'Stomach Pain', 'Dizziness', 'Runny Nose',
    'Chills', 'Shortness of Breath', 'Skin Rash', 'Joint Pain'
  ];

  final Set<String> selectedSymptoms = {};
  Map<String, dynamic>? analysisResult;
  bool isSaving = false;

  void _analyzeSymptoms() {
    if (selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select at least one symptom'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    String disease = 'General Viral Infection';
    String confidence = '82%';
    String medicines = 'Paracetamol 500mg (for fever/pain), Vitamin C, ORS';
    String diet = 'Warm fluids, chicken soup, khichdi, avoid cold/oily food';
    String routine = 'Complete bed rest for 2-3 days, monitor temperature every 6 hours';

    if (selectedSymptoms.contains('Fever') && selectedSymptoms.contains('Joint Pain')) {
      disease = 'Suspected Dengue / Viral Fever';
      confidence = '89%';
      medicines = 'Paracetamol 500mg ONLY (Strictly avoid Brufen/Aspirin)';
      diet = 'Papaya leaf extract, fresh juices, coconut water, high fluid intake';
      routine = 'Get CBC Blood Test immediately, consult a physician';
    } else if (selectedSymptoms.contains('Sore Throat') && selectedSymptoms.contains('Runny Nose')) {
      disease = 'Upper Respiratory Tract Infection (Flu)';
      confidence = '91%';
      medicines = 'Cetirizine 10mg, Panadol, Warm salt-water gargles';
      diet = 'Herbal tea with honey, warm water, soft meals';
      routine = 'Steam inhalation twice daily, rest well';
    } else if (selectedSymptoms.contains('Stomach Pain') && selectedSymptoms.contains('Nausea')) {
      disease = 'Acute Gastritis / Food Poisoning';
      confidence = '86%';
      medicines = 'Omeprazole 20mg (before breakfast), ORS sachets';
      diet = 'Bananas, boiled rice, yogurt, avoid spicy & junk food';
      routine = 'Small frequent meals, stay hydrated';
    } else if (selectedSymptoms.contains('Headache') && selectedSymptoms.contains('Dizziness')) {
      disease = 'Dehydration / Tension Headache';
      confidence = '84%';
      medicines = 'Ibuprofen 400mg (after meal), Electrolytes';
      diet = 'Plenty of water, fresh fruits, balanced meals';
      routine = 'Reduce screen time, 7-8 hours of uninterrupted sleep';
    }

    setState(() {
      analysisResult = {
        'disease': disease,
        'confidence': confidence,
        'symptoms': selectedSymptoms.toList(),
        'medicines': medicines,
        'diet': diet,
        'routine': routine,
      };
    });
  }

  Future<void> _saveSlipToFirebase() async {
    if (analysisResult == null) return;
    setState(() => isSaving = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      await FirebaseFirestore.instance.collection('medical_slips').add({
        'userId': user.uid,
        'userEmail': user.email,
        'disease': analysisResult!['disease'],
        'confidence': analysisResult!['confidence'],
        'symptoms': analysisResult!['symptoms'],
        'medicines': analysisResult!['medicines'],
        'diet': analysisResult!['diet'],
        'routine': analysisResult!['routine'],
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Medical Slip saved to Cloud Firestore!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving slip: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.checklist_rounded, color: kTeal),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Select Your Symptoms',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kDark),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: kTeal.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${selectedSymptoms.length} selected',
                        style: const TextStyle(color: kTeal, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: allSymptoms.map((symptom) {
                    final isSelected = selectedSymptoms.contains(symptom);
                    return FilterChip(
                      label: Text(symptom),
                      selected: isSelected,
                      showCheckmark: false,
                      backgroundColor: const Color(0xFFF1F5F9),
                      selectedColor: kTeal,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : kDark,
                        fontWeight: FontWeight.w500,
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            selectedSymptoms.add(symptom);
                          } else {
                            selectedSymptoms.remove(symptom);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                GradientButton(
                  label: 'Analyze Symptoms',
                  icon: Icons.analytics_outlined,
                  onPressed: _analyzeSymptoms,
                ),
              ],
            ),
          ),
          if (analysisResult != null) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: softShadow,
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(gradient: kGradient),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Possible Condition',
                                style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                analysisResult!['disease'],
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Text(
                                analysisResult!['confidence'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text('Match', style: TextStyle(color: Colors.white, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoRow(Icons.medication_outlined, const Color(0xFF3B82F6), 'Suggested Medicines', analysisResult!['medicines']),
                        _infoRow(Icons.restaurant_outlined, const Color(0xFF22C55E), 'Recommended Diet', analysisResult!['diet']),
                        _infoRow(Icons.bedtime_outlined, const Color(0xFF8B5CF6), 'Daily Routine', analysisResult!['routine']),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kTeal,
                              side: const BorderSide(color: kTeal, width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: isSaving ? null : _saveSlipToFirebase,
                            icon: const Icon(Icons.cloud_upload_outlined),
                            label: Text(isSaving ? 'Saving...' : 'Save Medical Slip'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, Color color, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: kDark)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(color: Colors.black54, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== 4. SAVED MEDICAL SLIPS TAB ====================
class MedicalSlipsTab extends StatelessWidget {
  const MedicalSlipsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('medical_slips')
          .where('userId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kTeal));
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: kTeal.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.description_outlined, size: 56, color: kTeal),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'No medical slips saved yet.\nAnalyze symptoms and save a report!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.black54, height: 1.4),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final docId = docs[index].id;
            final symptomsList = (data['symptoms'] as List<dynamic>?)?.join(', ') ?? '';

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: softShadow,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      gradient: kGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.description, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['disease'] ?? 'Report',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kDark),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Symptoms: $symptomsList',
                          style: const TextStyle(color: Colors.black54, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Medicines: ${data['medicines']}',
                          style: const TextStyle(color: Colors.black54, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => FirebaseFirestore.instance.collection('medical_slips').doc(docId).delete(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ==================== 5. EMERGENCY CONTACTS TAB ====================
class EmergencyTab extends StatelessWidget {
  const EmergencyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final contacts = [
      {'name': 'Rescue Emergency Service', 'number': '1122', 'desc': 'Ambulance & Medical Emergency'},
      {'name': 'Edhi Ambulance Service', 'number': '115', 'desc': '24/7 Nationwide Ambulance'},
      {'name': 'Chhipa Ambulance', 'number': '1020', 'desc': 'Emergency Medical & Rescue'},
      {'name': 'Aman Health Helpline', 'number': '021-111-111-823', 'desc': '24/7 Telehealth Medical Advice'},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.red.withOpacity(0.25)),
          ),
          child: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 36),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Disclaimer: This app is for educational & preliminary guidance only. Always consult a qualified doctor.',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, height: 1.35),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...contacts.map((c) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: softShadow,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.phone_in_talk, color: Colors.red),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c['name']!,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: kDark),
                        ),
                        const SizedBox(height: 3),
                        Text(c['desc']!, style: const TextStyle(color: Colors.black54, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: kTeal.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      c['number']!,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: kTeal),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}