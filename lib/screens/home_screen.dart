// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../utils/auth_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';
import 'survey_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _boothController = TextEditingController();
  final _areaController = TextEditingController();
  final _constitutionController = TextEditingController();

  String? _selectedConstitution;

  final List<String> _constitutions = [
      'Alangulam', 'Alandur', 'Alanganallur', 'Alathur', 'Ambur', 'Anavatti', 'Andipatti', 'Anna Nagar',
      'Annur', 'Arakkonam', 'Arani', 'Aranthangi', 'Arcot', 'Ariyalur', 'Aruppukkottai', 'Attur',
      'Avanashi', 'Avadi', 'Bargur', 'Bhavani', 'Bodinayakanur', 'Bhuvanagiri', 'Budalur', 'Chepauk-Thiruvallikeni',
      'Cheranmahadevi', 'Chennai Central', 'Chennai North', 'Chennai South', 'Chengalpattu', 'Cheyyar', 'Chidambaram',
      'Chinnasalem', 'Colachel', 'Coimbatore North', 'Coimbatore South', 'Coonoor', 'Cuddalore', 'Cumbum',
      'Devakottai', 'Dharmapuri', 'Dharapuram', 'Dindigul', 'Dr. Radhakrishnan Nagar', 'Edappadi', 'Egmore',
      'Erode East', 'Erode West', 'Gangavalli', 'Gandharvakottai', 'Gingee', 'Gobichettipalayam', 'Gudalur', 'Gudiyatham',
      'Gummidipoondi', 'Harbour', 'Harur', 'Hosur', 'Jayankondam', 'Jolarpet', 'Kadaladi', 'Kadayanallur',
      'Kallakurichi', 'Kalasapakkam', 'Kalkulam', 'Kancheepuram', 'Kangeyam', 'Kanniyakumari', 'Karaikudi',
      'Karur', 'Katpadi', 'Kattumannarkoil', 'Kavundampalayam', 'Kilpennathur', 'Kilvelur', 'Kinathukadavu',
      'Kodumudi', 'Komarapalayam', 'Kotagiri', 'Kovilpatti', 'Krishnagiri', 'Krishnarayapuram', 'Kulithalai',
      'Kumbakonam', 'Kundrathur', 'Kunnam', 'Kurinjipadi', 'Lalgudi', 'Madathukulam', 'Madurai Central',
      'Madurai East', 'Madurai North', 'Madurai South', 'Madurai West', 'Maduravoyal', 'Manamadurai', 'Manachanallur',
      'Manapparai', 'Mandapam', 'Mannargudi', 'Mayiladuthurai', 'Melur', 'Mettupalayam', 'Mettur', 'Modakurichi',
      'Mudukulathur', 'Musiri', 'Mylapore', 'Nagercoil', 'Nagapattinam', 'Namakkal', 'Nanguneri', 'Nannilam',
      'Natham', 'Neyveli', 'Nilakottai', 'Oddanchatram', 'Omalur', 'Orathanadu', 'Ottapidaram', 'Padmanabhapuram',
      'Palacode', 'Palacurichi', 'Palani', 'Palayamkottai', 'Palladam', 'Pallathur', 'Pallavaram', 'Panruti',
      'Papanasam', 'Paramakudi', 'Pennagaram', 'Perambalur', 'Perambur', 'Peranamallur', 'Periyakulam', 'Perundurai',
      'Pollachi', 'Polur', 'Ponneri', 'Poonamallee', 'Pudukkottai', 'Purasawalkam', 'Radhapuram', 'Rajapalayam',
      'Ramachandrapuram', 'Ramanathapuram', 'Rameswaram', 'Ranipet', 'Rasipuram', 'Rishivandinam', 'Royapuram',
      'Saidapet', 'Salem North', 'Salem South', 'Salem West', 'Sankarankoil', 'Sankarapuram', 'Sankari',
      'Sathankulam', 'Sattur', 'Sengottai', 'Senthamangalam', 'Shenkottai', 'Sholavandan', 'Sholinganallur',
      'Sholinghur', 'Singanallur', 'Sirkali', 'Sirkazhi', 'Sivaganga', 'Sivakasi', 'Sriperumbudur', 'Srirangam',
      'Srivaikuntam', 'St. Thomas Mount', 'Sulur', 'Tambaram', 'Tenkasi', 'Tharangambadi', 'Thanjavur', 'Theni',
      'Thirumangalam', 'Thirumayam', 'Thirupparankundram', 'Thiruthuraipoondi', 'Thirukkuvalai', 'Thiruvarur',
      'Thiruvidaimarudur', 'Thiruvonam', 'Thoothukudi', 'Thousand Lights', 'Tindivanam', 'Tiruchendur',
      'Tiruchengode', 'Tiruchirappalli East', 'Tiruchirappalli West', 'Tirukoilur', 'Tirunelveli', 'Tirupathur',
      'Tiruppur North', 'Tiruppur South', 'Tiruttani', 'Tiruvallur', 'Tiruvannamalai', 'Tiruverumbur', 'Tittagudi',
      'Udayarpalayam', 'Udumalaipettai', 'Udhagamandalam', 'Ulundurpet', 'Usilampatti', 'Uthangarai', 'Uthiramerur',
      'Uthamapalayam', 'Valparai', 'Vandavasi', 'Vaniyambadi', 'Vanur', 'Vedaranyam', 'Velachery', 'Vellore',
      'Veppanahalli', 'Veerapandi', 'Veppanthattai', 'Vilavancode', 'Vilathikulam', 'Villivakkam', 'Viluppuram',
      'Viralimalai', 'Virudhachalam', 'Virudhunagar', 'Vridhachalam', 'Walajapet', 'Yercaud'
  ];

  @override
  void dispose() {
    _boothController.dispose();
    _areaController.dispose();
    _constitutionController.dispose();
    super.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    await AuthService.signOut();
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  void _continueToSurveys() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SurveyListScreen(
            // Pass the selected data to the survey list screen
            constitution: _selectedConstitution!,
            area: _areaController.text,
          ),
        ),
      );
    }
  }

  Future<void> _showConstitutionSearch() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) =>
          _SearchableDialog(items: _constitutions, title: 'Select Constitution'),
    );

    if (selected != null) {
      setState(() {
        _selectedConstitution = selected;
        _constitutionController.text = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Collection'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade600, Colors.blue.shade50],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Survey Setup',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please enter the survey location details to continue.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _constitutionController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Constitution *',
                        prefixIcon: const Icon(Icons.account_balance),
                        suffixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onTap: _showConstitutionSearch,
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please select a constitution' : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _areaController,
                      labelText: 'Area *',
                      prefixIcon: Icons.location_on,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Area is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _boothController,
                      labelText: 'Booth Code (Optional)',
                      prefixIcon: Icons.how_to_vote,
                    ),
                    const SizedBox(height: 32),
                    CustomButton(
                      text: 'Continue',
                      onPressed: _continueToSurveys,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchableDialog extends StatefulWidget {
  final List<String> items;
  final String title;

  const _SearchableDialog({required this.items, required this.title});

  @override
  State<_SearchableDialog> createState() => _SearchableDialogState();
}

class _SearchableDialogState extends State<_SearchableDialog> {
  String _query = '';
  late List<String> _filteredItems;

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
  }

  void _filterItems(String query) {
    setState(() {
      _query = query;
      _filteredItems = widget.items
          .where((item) => item.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: _filterItems,
              decoration: InputDecoration(
                labelText: 'Search',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredItems.length,
                itemBuilder: (context, index) {
                  final item = _filteredItems[index];
                  return ListTile(
                    title: Text(item),
                    onTap: () {
                      Navigator.of(context).pop(item);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}