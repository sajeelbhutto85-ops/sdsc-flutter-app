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

// ==================== SYMPTOM DATABASE & MATCHING ====================
class Disease {
  final String name;
  final Map<String, int> symptoms;
  final String medicines;
  final String diet;
  final String routine;

  const Disease({
    required this.name,
    required this.symptoms,
    required this.medicines,
    required this.diet,
    required this.routine,
  });
}

const List<Disease> diseaseDatabase = [
  Disease(
    name: 'Suspected Dengue Fever',
    symptoms: {'High Fever': 3, 'Fever': 1, 'Joint Pain': 3, 'Body Ache': 2, 'Headache': 2, 'Skin Rash': 2, 'Nausea': 1, 'Vomiting': 1, 'Fatigue': 1},
    medicines: 'Paracetamol 500mg ONLY (strictly avoid Brufen/Aspirin), ORS',
    diet: 'Papaya leaf extract, coconut water, fresh juices, high fluid intake',
    routine: 'Get a CBC / platelet count test immediately and consult a physician',
  ),
  Disease(
    name: 'Suspected Malaria',
    symptoms: {'High Fever': 3, 'Chills': 3, 'Headache': 2, 'Nausea': 1, 'Vomiting': 1, 'Fatigue': 1, 'Body Ache': 1, 'Dizziness': 1},
    medicines: 'Paracetamol for fever; antimalarial only as prescribed after a blood test',
    diet: 'Light khichdi, boiled vegetables, plenty of water and ORS',
    routine: 'Get a malaria parasite (MP) test, use mosquito nets, rest completely',
  ),
  Disease(
    name: 'Typhoid Fever',
    symptoms: {'Fever': 3, 'Stomach Pain': 2, 'Headache': 2, 'Loss of Appetite': 2, 'Constipation': 2, 'Fatigue': 1, 'Diarrhea': 1},
    medicines: 'Paracetamol for fever; antibiotics only as prescribed by a doctor',
    diet: 'Soft boiled food, rice, banana, yogurt; drink only boiled or filtered water',
    routine: 'Get a Widal / blood culture test, take full rest, wash hands often',
  ),
  Disease(
    name: 'Influenza (Flu)',
    symptoms: {'Fever': 3, 'Body Ache': 3, 'Chills': 2, 'Cough': 2, 'Headache': 2, 'Fatigue': 2, 'Sore Throat': 1, 'Runny Nose': 1},
    medicines: 'Paracetamol 500mg, Vitamin C, warm salt-water gargles',
    diet: 'Chicken soup, warm herbal tea with honey, citrus fruits',
    routine: 'Rest 3-4 days, stay warm, avoid contact with others',
  ),
  Disease(
    name: 'COVID-19 (Suspected)',
    symptoms: {'Dry Cough': 3, 'Loss of Taste/Smell': 3, 'Fever': 2, 'Fatigue': 2, 'Shortness of Breath': 2, 'Body Ache': 1, 'Sore Throat': 1, 'Headache': 1},
    medicines: 'Paracetamol 500mg, Vitamin C and D, Zinc; consult a doctor if breathing worsens',
    diet: 'Warm fluids, protein-rich meals, fruits, steamed vegetables',
    routine: 'Isolate yourself, get tested, monitor oxygen level, rest well',
  ),
  Disease(
    name: 'Common Cold',
    symptoms: {'Runny Nose': 3, 'Sneezing': 3, 'Sore Throat': 2, 'Cough': 1, 'Headache': 1, 'Fatigue': 1},
    medicines: 'Cetirizine 10mg, Panadol Cold, steam inhalation',
    diet: 'Warm water, ginger tea, honey, vitamin C rich fruits',
    routine: 'Steam inhalation twice daily, sleep 8 hours, avoid cold drinks',
  ),
  Disease(
    name: 'Tonsillitis / Throat Infection',
    symptoms: {'Sore Throat': 3, 'Fever': 2, 'Headache': 1, 'Body Ache': 1, 'Loss of Appetite': 1, 'Chills': 1},
    medicines: 'Paracetamol, throat lozenges, warm salt-water gargles; antibiotics only if prescribed',
    diet: 'Warm soups, soft food, lukewarm water, avoid cold and spicy items',
    routine: 'Gargle 3-4 times daily, rest your voice, see an ENT doctor if it lasts 3+ days',
  ),
  Disease(
    name: 'Bronchitis',
    symptoms: {'Cough': 3, 'Chest Tightness': 2, 'Fatigue': 1, 'Wheezing': 1, 'Fever': 1, 'Shortness of Breath': 1, 'Sore Throat': 1},
    medicines: 'Cough syrup (as advised), Paracetamol, steam inhalation',
    diet: 'Warm fluids, honey with ginger, turmeric milk, avoid cold food',
    routine: 'Avoid smoke and dust, steam twice daily, consult a doctor if cough lasts 2+ weeks',
  ),
  Disease(
    name: 'Asthma Flare-up',
    symptoms: {'Wheezing': 3, 'Shortness of Breath': 3, 'Chest Tightness': 3, 'Dry Cough': 2},
    medicines: 'Use your prescribed inhaler (Salbutamol); seek urgent care if no relief',
    diet: 'Warm water, vitamin C fruits, avoid cold drinks and known allergy foods',
    routine: 'Stay away from dust and smoke, sit upright, see a doctor if breathing is difficult',
  ),
  Disease(
    name: 'Allergic Rhinitis (Allergy)',
    symptoms: {'Sneezing': 3, 'Itchy Eyes': 3, 'Runny Nose': 2, 'Skin Rash': 1, 'Headache': 1},
    medicines: 'Cetirizine 10mg or Loratadine, saline nasal rinse',
    diet: 'Warm water, honey, avoid known trigger foods, add vitamin C',
    routine: 'Avoid dust and pollen, wash bedsheets weekly, wear a mask outdoors',
  ),
  Disease(
    name: 'Food Poisoning',
    symptoms: {'Vomiting': 3, 'Diarrhea': 3, 'Stomach Pain': 2, 'Nausea': 2, 'Fever': 1, 'Fatigue': 1},
    medicines: 'ORS sachets, Zinc, Domperidone as advised; avoid anti-diarrheals without a doctor',
    diet: 'Bananas, boiled rice, yogurt, toast; avoid spicy, oily and street food',
    routine: 'Sip fluids frequently, rest, see a doctor if symptoms last over 2 days',
  ),
  Disease(
    name: 'GERD / Acidity',
    symptoms: {'Heartburn': 3, 'Stomach Pain': 2, 'Nausea': 1, 'Chest Tightness': 1, 'Dry Cough': 1, 'Sore Throat': 1},
    medicines: 'Omeprazole 20mg (before breakfast), antacid syrup',
    diet: 'Oatmeal, banana, boiled vegetables; avoid tea, coffee, spicy and fried food',
    routine: 'Eat small meals, do not lie down for 2 hours after eating, raise your pillow',
  ),
  Disease(
    name: 'Migraine',
    symptoms: {'Headache': 3, 'Light Sensitivity': 3, 'Nausea': 2, 'Dizziness': 1, 'Vomiting': 1, 'Fatigue': 1},
    medicines: 'Paracetamol or Ibuprofen 400mg (after meal) at onset; consult a doctor if frequent',
    diet: 'Plenty of water, magnesium-rich foods like nuts and spinach, avoid caffeine and cheese',
    routine: 'Rest in a dark quiet room, reduce screen time, keep a fixed sleep schedule',
  ),
  Disease(
    name: 'Urinary Tract Infection (UTI)',
    symptoms: {'Burning Urination': 3, 'Frequent Urination': 3, 'Back Pain': 2, 'Stomach Pain': 1, 'Fever': 1, 'Chills': 1},
    medicines: 'Antibiotics only after a urine test and doctor prescription; Paracetamol for pain',
    diet: 'Lots of water, cranberry juice, avoid caffeine and spicy food',
    routine: 'Get a urine routine test (R/E), do not hold urine, maintain hygiene',
  ),
  Disease(
    name: 'Dehydration',
    symptoms: {'Dry Mouth': 3, 'Dizziness': 3, 'Fatigue': 2, 'Headache': 1, 'Constipation': 1},
    medicines: 'ORS, electrolyte drinks',
    diet: 'Water, coconut water, watermelon, cucumber, lemon water with salt',
    routine: 'Drink 8-10 glasses of water daily, avoid direct sun, rest in a cool place',
  ),
  Disease(
    name: 'Anemia (Iron Deficiency)',
    symptoms: {'Pale Skin': 3, 'Fatigue': 3, 'Dizziness': 2, 'Shortness of Breath': 1, 'Headache': 1},
    medicines: 'Iron and Folic Acid supplements, Vitamin B12 (after a CBC test and doctor advice)',
    diet: 'Spinach, red meat, liver, lentils, dates, pomegranate, with vitamin C',
    routine: 'Get a CBC and ferritin test, avoid tea right after meals, sleep well',
  ),
];

Map<String, String> findBestMatch(Set<String> selected) {
  Disease? best;
  double bestScore = 0;

  for (final d in diseaseDatabase) {
    int total = 0;
    int matchedWeight = 0;
    int matchedCount = 0;

    d.symptoms.forEach((symptom, weight) {
      total += weight;
      if (selected.contains(symptom)) {
        matchedWeight += weight;
        matchedCount++;
      }
    });

    if (matchedCount == 0) continue;

    final coverage = matchedWeight / total;
    final precision = matchedCount / selected.length;
    final score = (coverage * 0.6) + (precision * 0.4);

    if (score > bestScore) {
      bestScore = score;
      best = d;
    }
  }

  if (best == null) {
    return {
      'disease': 'No Clear Match',
      'confidence': '0%',
      'medicines': 'No specific medicine suggested',
      'diet': 'Balanced diet and plenty of water',
      'routine': 'Rest well and consult a doctor if symptoms continue',
    };
  }

  final percent = (bestScore * 100).round().clamp(5, 98);
  return {
    'disease': best.name,
    'confidence': '$percent%',
    'medicines': best.medicines,
    'diet': best.diet,
    'routine': best.routine,
  };
}

// ==================== 3. SYMPTOM CHECKER TAB ====================
class SymptomCheckerTab extends StatefulWidget {
  const SymptomCheckerTab({super.key});

  @override
  State<SymptomCheckerTab> createState() => _SymptomCheckerTabState();
}

class _SymptomCheckerTabState extends State<SymptomCheckerTab> {
  final List<String> allSymptoms = [
    'Fever', 'High Fever', 'Chills', 'Cough', 'Dry Cough', 'Sore Throat',
    'Runny Nose', 'Sneezing', 'Headache', 'Fatigue', 'Body Ache', 'Joint Pain',
    'Nausea', 'Vomiting', 'Diarrhea', 'Constipation', 'Stomach Pain', 'Heartburn',
    'Loss of Appetite', 'Dizziness', 'Shortness of Breath', 'Chest Tightness', 'Wheezing',
    'Skin Rash', 'Itchy Eyes', 'Light Sensitivity', 'Pale Skin', 'Dry Mouth',
    'Burning Urination', 'Frequent Urination', 'Back Pain', 'Loss of Taste/Smell'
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

    final result = findBestMatch(selectedSymptoms);
    final String disease = result['disease']!;
    final String confidence = result['confidence']!;
    final String medicines = result['medicines']!;
    final String diet = result['diet']!;
    final String routine = result['routine']!;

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
