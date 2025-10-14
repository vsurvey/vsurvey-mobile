import 'dart:async';
import 'package:flutter/material.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../utils/auth_service.dart';
import '../utils/user_service.dart';
import 'login_screen.dart';
import 'survey_setup_first_screen.dart';
import '../constants/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  String userName = "User";
  List<models.Survey> surveys = [];
  List<models.Survey> filteredSurveys = [];
  bool isLoading = true;
  String? errorMessage;
  Timer? _refreshTimer;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
    _startAutoRefresh();
    _searchController.addListener(_filterSurveys);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadData(showLoading: false);
    }
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (mounted) {
        _loadData(showLoading: false);
      }
    });
  }

  Future<void> _loadData({bool showLoading = true}) async {
    if (!mounted) return;

    if (showLoading) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final name = await UserService.getUserName();
      final userData = await UserService.getUserData();
      final userId = userData['id'];
      final userEmail = userData['email'];

      if (userId != null && userEmail != null) {
        final surveyData = await FirebaseService.getAssignedSurveys(userId, userEmail);
        if (mounted) {
          setState(() {
            userName = name;
            surveys = surveyData;
            filteredSurveys = surveyData;
            isLoading = false;
          });
        }
      } else {
        throw Exception('User data not found.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
          isLoading = false;
        });
      }
    }
  }

  void _filterSurveys() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredSurveys = surveys.where((survey) {
        return survey.title.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: AppColors.white,
        elevation: 0,
      ),
      backgroundColor: AppColors.white,
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.white,
              elevation: 0,
              // MODIFIED: Changed the title to "vsurvey"
              title: Text(
                'vsurvey',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontFamily: 'PlayfairDisplay',
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, color: AppColors.textDark),
                  onPressed: () => _logout(context),
                  tooltip: 'Logout',
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(70.0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search surveys...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.textLight),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _buildBody(),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return SliverFillRemaining(
        child: Center(child: Text('Error: $errorMessage')),
      );
    }

    if (surveys.isEmpty) {
      return const SliverFillRemaining(
        child: Center(
          child: Text(
            'No surveys assigned.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16.0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final survey = filteredSurveys[index];
            return Card(
              elevation: 4,
              shadowColor: Colors.grey.withOpacity(0.2),
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                leading: const Icon(Icons.article_outlined, color: AppColors.primaryBlue, size: 36),
                title: Text(
                  survey.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                subtitle: survey.description != null && survey.description!.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          survey.description!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      )
                    : null,
                trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.primaryBlue),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SurveySetupFirstScreen(survey: survey),
                  ),
                ),
              ),
            );
          },
          childCount: filteredSurveys.length,
        ),
      ),
    );
  }
}