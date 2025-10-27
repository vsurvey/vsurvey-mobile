import 'package:flutter/material.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../models/admin_models.dart' as models;
import 'survey_questions_screen.dart';
import '../constants/colors.dart';

class SurveySetupFirstScreen extends StatefulWidget {
  final models.Survey survey;

  const SurveySetupFirstScreen({
    super.key,
    required this.survey,
  });

  @override
  State<SurveySetupFirstScreen> createState() => _SurveySetupFirstScreenState();
}

class _SurveySetupFirstScreenState extends State<SurveySetupFirstScreen> {
  final _formKey = GlobalKey<FormState>();
  final _boothController = TextEditingController();
  final _areaController = TextEditingController();
  final _constitutionController = TextEditingController();

  // A sample list of constituencies in Tamil Nadu for the searchable dialog.
  final List<String> _constitutions = [
    'Alangulam', 'Alandur', 'Alanganallur', 'Alathur', 'Ambur', 'Anaimalai', 'Andipatti', 'Anna Nagar',
    'Annur', 'Arakkonam', 'Arani', 'Aranthangi', 'Arcot', 'Ariyalur', 'Aruppukkottai', 'Attur',
    'Avanashi', 'Avadi', 'Bargur', 'Bhavani', 'Bodinayakanur', 'Bhuvanagiri', 'Budalur', 'Chepauk-Thiruvallikeni',
    'Cheranmahadevi', 'Cheyyar', 'Chidambaram', 'Coimbatore (North)', 'Coimbatore (South)', 'Cuddalore',
    'Dharapuram', 'Dharmapuri', 'Dindigul', 'Erode (East)', 'Erode (West)', 'Gandharvakottai', 'Gingee',
    'Gudalur', 'Gudiyatham', 'Harur', 'Hosur', 'Jayankondam', 'Jolarpet', 'Kadayanallur', 'Kallakurichi',
    'Kancheepuram', 'Kangayam', 'Kanyakumari', 'Karaikudi', 'Karur', 'Katpadi', 'Kilpennathur', 'Kilvelur',
    'Kovilpatti', 'Krishnagiri', 'Kulithalai', 'Kumbakonam', 'Madhavaram', 'Madurai (Central)', 'Madurai (East)',
    'Madurai (North)', 'Madurai (South)', 'Madurai (West)', 'Madurantakam', 'Manachanallur', 'Manamadurai',
    'Mannargudi', 'Mayiladuthurai', 'Mettupalayam', 'Mettur', 'Mylapore', 'Nagapattinam', 'Nagercoil',
    'Namakkal', 'Nanguneri', 'Nannilam', 'Natham', 'Oddanchatram', 'Omalur', 'Orathanadu', 'Palacode', 'Palani',
    'Palladam', 'Pallavaram', 'Papanasam', 'Pattukkottai', 'Perambalur', 'Peravurani', 'Pollachi', 'Polur',
    'Ponneri', 'Poompuhar', 'Pudukkottai', 'Rajapalayam', 'Ramanathapuram', 'Ranipet', 'Rasipuram',
    'Saidapet', 'Salem (North)', 'Salem (South)', 'Salem (West)', 'Sankarankoil', 'Sankari', 'Sathyamangalam',
    'Sivaganga', 'Sivakasi', 'Sriperumbudur', 'Srivilliputhur', 'Tambaram', 'Thanjavur', 'Thirumangalam',
    'Thirumayam', 'Thirunavalur', 'Thiruparankundram', 'Thiruporur', 'Thiruthuraipoondi', 'Thiruvadanai',
    'Thiruvarur', 'Thiruvattar', 'Thiruvottiyur', 'Thoothukudi', 'Tindivanam', 'Tiruchendur', 'Tiruchengode',
    'Tiruchirappalli (East)', 'Tiruchirappalli (West)', 'Tirukoilur', 'Tirunelveli', 'Tirupattur',
    'Tiruppur (North)', 'Tiruppur (South)', 'Tiruttani', 'Tiruvallur', 'Tiruverumbur', 'Udhagamandalam',
    'Udumalaipettai', 'Ulundurpettai', 'Usilampatti', 'Uthangarai', 'Uthiramerur', 'Vaniyambadi', 'Vedasandur',
    'Vedaranyam', 'Velachery', 'Vellore', 'Veerapandi', 'Vikravandi', 'Vilathikulam', 'Villivakkam',
    'Viluppuram', 'Virudhachalam', 'Virudhunagar', 'Yercaud',
  ];

  @override
  void dispose() {
    _boothController.dispose();
    _areaController.dispose();
    _constitutionController.dispose();
    super.dispose();
  }

  void _startSurvey() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SurveyQuestionsScreen(
            survey: widget.survey,
            constitution: _constitutionController.text,
            area: _areaController.text,
            boothNumber: int.tryParse(_boothController.text) ?? 0,
          ),
        ),
      );
    }
  }

  Future<void> _showConstitutionSearch() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => _SearchableDialog(
        items: _constitutions,
        title: 'Select Constitution',
      ),
    );

    if (selected != null) {
      setState(() {
        _constitutionController.text = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Setup Survey', style: Theme.of(context).textTheme.titleLarge),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.survey.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please provide the survey location details before you proceed.',
                style: TextStyle(color: AppColors.textLight, fontSize: 16),
              ),
              const SizedBox(height: 40),
              TextFormField(
                controller: _constitutionController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Constitution *',
                  prefixIcon: const Icon(Icons.account_balance_outlined, color: AppColors.textLight),
                  suffixIcon: const Icon(Icons.search, color: AppColors.textLight),
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onTap: _showConstitutionSearch,
                validator: (value) =>
                    value?.isEmpty == true ? 'Please select a constitution' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _areaController,
                labelText: 'Area / City *',
                prefixIcon: Icons.location_on_outlined,
                validator: (value) =>
                    value?.isEmpty == true ? 'Area or City is required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _boothController,
                labelText: 'Booth Number',
                prefixIcon: Icons.how_to_vote_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 40),
              CustomButton(
                text: 'Start Survey',
                onPressed: _startSurvey,
              ),
            ],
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
  late List<String> _filteredItems;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _searchController.addListener(() {
      _filterItems(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      _filteredItems = widget.items
          .where((item) => item.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        widget.title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
          fontSize: 22,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: _searchController,
              labelText: 'Search',
              prefixIcon: Icons.search,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _filteredItems.isEmpty
                  ? const Center(
                      child: Text(
                        'No items found.',
                        style: TextStyle(color: AppColors.textLight),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = _filteredItems[index];
                        return ListTile(
                          title: Text(item, style: const TextStyle(color: AppColors.textMedium)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          onTap: () => Navigator.of(context).pop(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: CustomButton(
            text: 'Cancel',
            onPressed: () => Navigator.of(context).pop(),
            isOutlined: true,
          ),
        ),
      ],
      actionsPadding: EdgeInsets.zero,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
    );
  }
}