// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:credbird/model/user_models/api_transaction_model.dart';
import 'package:credbird/model/user_models/dashboard_count.dart';
import 'package:credbird/repositories/user_repository/transaction_repository.dart';
import 'package:credbird/utils/transaction_detail_dialog.dart';
import 'package:credbird/view/authentication%20view/login_signup_view.dart';
import 'package:credbird/view/initial_views/card_view.dart';
import 'package:credbird/view/home_page_views/forex_rates_view.dart';
import 'package:credbird/view/home_page_views/international_tourist_view.dart';
import 'package:credbird/view/profile_views/profile_page_view.dart';
import 'package:credbird/view/profile_views/transaction_screen_view.dart';
import 'package:credbird/view/send_page_views/send_page_view.dart';
import 'package:credbird/viewmodel/authentication_provider.dart';
import 'package:credbird/viewmodel/card_provider.dart';
import 'package:credbird/viewmodel/home_page_viewmodels/dashboard_viewmodel.dart';
import 'package:credbird/viewmodel/home_page_viewmodels/forex_rates_provider.dart';
import 'package:credbird/viewmodel/home_page_viewmodels/international_tourist_provider.dart';
import 'package:credbird/viewmodel/home_page_viewmodels/home_provider.dart';
import 'package:credbird/viewmodel/home_page_viewmodels/transaction_view_model.dart';
import 'package:credbird/viewmodel/send_page_viewmodels/send_money_provider.dart';
import 'package:credbird/viewmodel/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import 'package:intl/intl.dart';

class HomePageView extends StatefulWidget {
  const HomePageView({super.key});

  @override
  State<HomePageView> createState() => _HomePageViewState();
}

class _HomePageViewState extends State<HomePageView>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _appBarController;
  final int _profileImageNumber = DateTime.now().microsecond % 100;
  String? _selectedRecipientName;
  String? _selectedActionButton;

  @override
  void initState() {
    super.initState();
    _appBarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: 0,
    );

    _scrollController.addListener(() {
      if (!mounted) return;
      final scrollPosition = _scrollController.position.pixels;
      final maxScroll = MediaQuery.of(context).size.height * 0.15;
      final targetOpacity = (scrollPosition / maxScroll).clamp(0.0, 1.0);
      _appBarController.animateTo(targetOpacity);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthViewModel>().fetchUserDetails();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionViewModel>().loadTransactions();
    });
  }

  @override
  void dispose() {
    _appBarController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).themeConfig;
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final transactionViewModel = Provider.of<TransactionViewModel>(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.grey[50],
        elevation: 0,
        toolbarHeight: 70,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey[300],
              child: Text(
                authViewModel.userName?.substring(0, 1).toUpperCase() ?? 'A',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              "Hello ${authViewModel.userName ?? 'Ajay'}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black54),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: Colors.black54),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black54),
            onPressed: () {},
          ),
        ],
      ),
      drawer: _buildDrawer(context, theme, homeViewModel, authViewModel),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Promotional Banner
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4A90E2), Color(0xFF357ABD)],
                ),
              ),
              child: Stack(
                children: [
                  // Background decorative elements
                  Positioned(
                    right: -20,
                    bottom: -20,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -30,
                    top: -30,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Fee dropped. Only for a limited time!",
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "10% OFF on Wallet top-up",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text(
                              "Load via credit card",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Illustration placeholder
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.yellow[400],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Popular Services Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "POPULAR SERVICES",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildServiceButton(
                        "RedBus",
                        Icons.directions_bus,
                        Colors.red[400]!,
                        () {},
                      ),
                      _buildServiceButton(
                        "Send money\nabroad",
                        FontAwesomeIcons.paperPlane,
                        Colors.green[400]!,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => ChangeNotifierProvider(
                                    create: (_) => SendMoneyViewModel(),
                                    child: const SendPageView(),
                                  ),
                            ),
                          );
                        },
                      ),
                      _buildServiceButton(
                        "E-sim",
                        Icons.sim_card,
                        Colors.blue[400]!,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => ChangeNotifierProvider(
                                    create:
                                        (_) => InternationalTouristViewModel(),
                                    child: const InternationalTouristView(),
                                  ),
                            ),
                          );
                        },
                      ),
                      _buildServiceButton(
                        "Card\nCompare",
                        Icons.credit_card,
                        Colors.purple[400]!,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => ChangeNotifierProvider(
                                    create: (_) => CardViewModel(),
                                    child: const CardView(),
                                  ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Send Money Abroad Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4A90E2), Color(0xFF357ABD)],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "SEND Your\nMONEY ABROAD",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Cashless, Cashfree Anywhere Anytime WORLD",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.yellow[400],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.phone_android,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Offer Cards
            Container(
              height: 140,
              margin: const EdgeInsets.only(left: 16),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildOfferCard(
                    "Biggies Burger",
                    "UPTO 20% OFF",
                    Colors.green[100]!,
                    Colors.green[600]!,
                  ),
                  _buildOfferCard(
                    "Pizza Hut",
                    "UPTO 30% OFF",
                    Colors.blue[100]!,
                    Colors.blue[600]!,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Dashboard Stats (keeping your existing logic)
            _buildDashboardStats(context, theme),

            const SizedBox(height: 24),

            // Transactions Section (keeping your existing logic)
            _buildTransactionSection(context, theme, transactionViewModel),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceButton(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 70,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(
    String restaurant,
    String offer,
    Color backgroundColor,
    Color textColor,
  ) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              restaurant,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Placeholder for food image
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(Icons.fastfood, color: textColor, size: 16),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Keep all your existing methods for drawer, dashboard stats, and transactions
  Widget _buildDrawer(
    BuildContext context,
    Map<String, dynamic> theme,
    HomeViewModel homeViewModel,
    AuthViewModel authViewModel,
  ) {
    final userName = authViewModel.userName ?? 'User';
    final userEmail = authViewModel.userEmail ?? '';
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.8,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme["backgroundColor"]),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: theme["textColor"],
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: theme["textColor"],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    userName,
                    style: TextStyle(
                      color: theme["textColor"],
                      fontSize: 20,
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    userEmail,
                    style: TextStyle(
                      color: theme["textColor"],
                      fontSize: 14,
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem(
                    context,
                    Icons.home,
                    "Home",
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildDrawerItem(
                    context,
                    Icons.credit_card,
                    "Cards",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => ChangeNotifierProvider(
                                create: (_) => CardViewModel(),
                                child: const CardView(),
                              ),
                        ),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    Icons.history,
                    "Transaction History",
                    onTap: () {
                      Navigator.pop(context);
                      homeViewModel.showTransactionHistory(context);
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    Icons.help_outline,
                    "Help & Support",
                    onTap: () {
                      Navigator.pop(context);
                      homeViewModel.contactSupport(context);
                    },
                  ),
                  const Divider(),
                  _buildDrawerItem(
                    context,
                    Icons.logout,
                    "Logout",
                    onTap: () async {
                      Navigator.pop(context);
                      await authViewModel.logout(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginSignupView(),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    IconData icon,
    String title, {
    required VoidCallback onTap,
  }) {
    final theme = Provider.of<ThemeProvider>(context).themeConfig;

    return SizedBox(
      height: 50,
      child: ListTile(
        leading: Icon(icon, color: theme["textColor"]),
        title: Text(
          title,
          style: TextStyle(
            color: theme["textColor"],
            fontWeight: FontWeight.w300,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildTransactionSection(
    BuildContext context,
    Map<String, dynamic> theme,
    TransactionViewModel transactionViewModel,
  ) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Transactions",
                style: TextStyle(
                  color: theme["textColor"],
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => ChangeNotifierProvider(
                            create:
                                (_) => TransactionViewModel(
                                  TransactionRepository(),
                                ),
                            child: TransactionScreenView(),
                          ),
                    ),
                  );
                },
                child: Text(
                  'View All',
                  style: TextStyle(color: theme["buttonHighlight"]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (transactionViewModel.isLoading &&
              transactionViewModel.transactionResponse == null)
            Center(child: CircularProgressIndicator()),
          if (transactionViewModel.error != null)
            Text(
              'Error: ${transactionViewModel.error}',
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }

  Widget _buildDashboardStats(
    BuildContext context,
    Map<String, dynamic> theme,
  ) {
    final dashboardVm = Provider.of<DashboardViewModel>(context);

    return Container(
      decoration: BoxDecoration(
        color: theme["cardBackground"],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Transaction Summary",
                style: TextStyle(
                  color: theme["textColor"],
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: theme["textColor"],
                ),
                onPressed: () => _showDateRangePicker(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (dashboardVm.fromDate != null && dashboardVm.toDate != null)
            Text(
              "${DateFormat('MMM d, y').format(dashboardVm.fromDate!)} - ${DateFormat('MMM d, y').format(dashboardVm.toDate!)}",
              style: TextStyle(color: theme["secondaryText"], fontSize: 12),
            ),
          const SizedBox(height: 16),
          if (dashboardVm.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (dashboardVm.error != null)
            Text(dashboardVm.error!, style: TextStyle(color: Colors.red))
          else if (dashboardVm.dashboardCount != null)
            _buildStatsGrid(dashboardVm.dashboardCount!, theme)
          else
            Text(
              "Select a date range to view stats",
              style: TextStyle(color: theme["secondaryText"]),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(DashboardCount count, Map<String, dynamic> theme) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.5,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      children: [
        _buildStatItem("Total", count.totalTransactions.toString(), theme),
        _buildStatItem(
          "Successful",
          count.successfulTransactions.toString(),
          theme,
          isSuccess: true,
        ),
        _buildStatItem(
          "Failed",
          count.failedTransactions.toString(),
          theme,
          isError: true,
        ),
        _buildStatItem(
          "Pending",
          count.pendingTransactions.toString(),
          theme,
          isPending: true,
        ),
      ],
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    Map<String, dynamic> theme, {
    bool isSuccess = false,
    bool isError = false,
    bool isPending = false,
  }) {
    Color color;
    if (isSuccess) {
      color = Colors.green;
    } else if (isError) {
      color = Colors.red;
    } else if (isPending) {
      color = Colors.orange;
    } else {
      color = theme["textColor"] ?? Colors.black;
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(color: theme["secondaryText"], fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDateRangePicker(BuildContext context) async {
    final dashboardVm = Provider.of<DashboardViewModel>(context, listen: false);
    final initialFromDate =
        dashboardVm.fromDate ??
        DateTime.now().subtract(const Duration(days: 30));
    final initialToDate = dashboardVm.toDate ?? DateTime.now();

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: initialFromDate,
        end: initialToDate,
      ),
    );

    if (picked != null) {
      dashboardVm.setFromDate(picked.start);
      dashboardVm.setToDate(picked.end);
      dashboardVm.fetchDashboardCount();
    }
  }
}
