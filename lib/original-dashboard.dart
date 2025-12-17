import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../../models/appointment.dart';
import '../../models/service.dart';
import '../../models/staff.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('Admin Dashboard', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _showLogoutConfirmationDialog(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Enhanced Welcome Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryColor.withAlpha(229),
                        AppTheme.primaryColor.withAlpha(178),
                        AppTheme.secondaryColor.withAlpha(204),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: const [0.0, 0.5, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withAlpha(76),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: Colors.black.withAlpha(26),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Background Pattern
                      Positioned(
                        right: -30,
                        top: -30,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(26),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 40,
                        bottom: -20,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(13),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),

                      // Main Content
                      Row(
                        children: [
                          // Enhanced Avatar/Icon
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(51),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withAlpha(76),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(26),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.admin_panel_settings,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),

                          const SizedBox(width: 20),

                          // Enhanced Text Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        'Welcome back, Admin!',
                                        style: AppTheme.headline2.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5,
                                          fontSize: 20,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      flex: 1,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withAlpha(51),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: Colors.white.withAlpha(76),
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 5,
                                                height: 5,
                                                decoration: const BoxDecoration(
                                                  color: Colors.green,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                'Online',
                                                style: AppTheme.caption.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 9,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Here\'s your business overview for today',
                                  style: AppTheme.bodyText1.copyWith(
                                    color: Colors.white.withAlpha(229),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 6),

                                // Quick Stats Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Expanded(
                                      child: _buildWelcomeStat('24', 'Appointments'),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 16,
                                      color: Colors.white.withAlpha(76),
                                      margin: const EdgeInsets.symmetric(horizontal: 6),
                                    ),
                                    Expanded(
                                      child: _buildWelcomeStat('₱1.3k', 'Revenue'),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 16,
                                      color: Colors.white.withAlpha(76),
                                      margin: const EdgeInsets.symmetric(horizontal: 6),
                                    ),
                                    Expanded(
                                      child: _buildWelcomeStat('8/10', 'Staff'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Quick Actions Button
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(51),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withAlpha(76),
                                width: 1,
                              ),
                            ),
                            child: IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.notifications_outlined,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Enhanced Today's Overview
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryColor.withAlpha(13),
                        AppTheme.secondaryColor.withAlpha(13),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.primaryColor.withAlpha(26),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withAlpha(20),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header with enhanced design
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withAlpha(26),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppTheme.primaryColor.withAlpha(51),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.dashboard,
                                  color: AppTheme.primaryColor,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Today\'s Overview',
                                    style: AppTheme.headline2.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Real-time business metrics',
                                    style: AppTheme.caption.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.primaryColor.withAlpha(26),
                                  AppTheme.secondaryColor.withAlpha(26),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppTheme.primaryColor.withAlpha(51),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withAlpha(26),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(4),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.green.withAlpha(76),
                                        blurRadius: 4,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Live Data',
                                  style: AppTheme.caption.copyWith(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Enhanced Stats Cards Grid with restored styling
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(178),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.withAlpha(26),
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.1,
                          children: [
                            _buildEnhancedStatCard(
                              'Total Appointments',
                              '24',
                              Icons.calendar_today,
                              AppTheme.primaryColor,
                              '+12% from yesterday',
                              'Bookings completed today',
                              Icons.trending_up,
                            ),
                            _buildEnhancedStatCard(
                              'Revenue',
                              '1,250',
                              Icons.payments,
                              AppTheme.secondaryColor,
                              '+320 from yesterday',
                              'Total earnings today',
                              Icons.attach_money,
                            ),
                            _buildEnhancedStatCard(
                              'Active Staff',
                              '8/10',
                              Icons.people,
                              AppTheme.accentColor,
                              '2 on break',
                              'Staff currently working',
                              Icons.person,
                            ),
                            _buildEnhancedStatCard(
                              'Pending',
                              '3',
                              Icons.schedule,
                              Colors.orange,
                              'Requires attention',
                              'Awaiting confirmation',
                              Icons.pending,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Income Statistics - Weekly & Monthly
                Row(
                  children: [
                    Icon(
                      Icons.analytics_outlined,
                      size: 24,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Income Analytics',
                      style: AppTheme.headline3.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Income Stats Cards - Enhanced Layout
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.grey.withAlpha(26),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.1,
                    children: [
                      _buildEnhancedIncomeCard(
                        'This Week',
                        '₱12,450',
                        Icons.trending_up,
                        Colors.green,
                        '+15% from last week',
                        _mockWeeklyIncome,
                        'Weekly Revenue',
                      ),
                      _buildEnhancedIncomeCard(
                        'This Month',
                        '₱48,200',
                        Icons.bar_chart,
                        AppTheme.secondaryColor,
                        '+8% from last month',
                        _mockMonthlyIncome,
                        'Monthly Revenue',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Enhanced Revenue Trend Chart
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.grey.withAlpha(26),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withAlpha(26),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.show_chart,
                                  color: AppTheme.primaryColor,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Revenue Trends',
                                    style: AppTheme.headline3.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    'Monthly performance overview',
                                    style: AppTheme.caption.copyWith(
                                      color: Colors.grey[600],
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.primaryColor.withAlpha(26),
                                  AppTheme.secondaryColor.withAlpha(26),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.primaryColor.withAlpha(51),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_view_month,
                                  size: 14,
                                  color: AppTheme.primaryColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '6 Months',
                                  style: AppTheme.caption.copyWith(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: 120,
                          maxHeight: 160,
                        ),
                        child: _buildEnhancedRevenueChart(),
                      ),
                      const SizedBox(height: 12),
                      // Chart Legend
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildChartLegend('Revenue', AppTheme.primaryColor),
                          const SizedBox(width: 20),
                          _buildChartLegend('Target', Colors.grey[400]!),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Enhanced Quick Actions
                Row(
                  children: [
                    Icon(
                      Icons.electric_bolt,
                      size: 24,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Quick Actions',
                      style: AppTheme.headline3.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white,
                        AppTheme.primaryColor.withAlpha(5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withAlpha(20),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(
                      color: AppTheme.primaryColor.withAlpha(26),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Action Grid with enhanced design
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.2,
                        children: [
                          _buildEnhancedActionCard(
                            'Manage Appointments',
                            'View and manage all bookings',
                            Icons.calendar_today,
                            AppTheme.primaryColor,
                            () => Navigator.of(context).pushNamed('/admin/appointments'),
                          ),
                          _buildEnhancedActionCard(
                            'Staff Management',
                            'Schedule and manage staff',
                            Icons.people,
                            AppTheme.secondaryColor,
                            () => Navigator.of(context).pushNamed('/admin/staff'),
                          ),
                          _buildEnhancedActionCard(
                            'Service Catalog',
                            'Add and edit services',
                            Icons.build,
                            AppTheme.accentColor,
                            () => Navigator.of(context).pushNamed('/admin/services'),
                          ),
                          _buildEnhancedActionCard(
                            'Customer Database',
                            'View customer information',
                            Icons.person_search,
                            Colors.purple,
                            () => Navigator.of(context).pushNamed('/admin/customers'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Additional quick stats row
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryColor.withAlpha(13),
                              AppTheme.secondaryColor.withAlpha(13),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.primaryColor.withAlpha(26),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: _buildQuickStat('Today\'s Bookings', '24', Icons.today),
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: Colors.grey.withAlpha(76),
                            ),
                            Expanded(
                              child: _buildQuickStat('Revenue Today', '₱1.3k', Icons.attach_money),
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: Colors.grey.withAlpha(76),
                            ),
                            Expanded(
                              child: _buildQuickStat('Staff Active', '8/10', Icons.people),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Enhanced Today's Appointments
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.event_note,
                          size: 24,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Today\'s Appointments',
                              style: AppTheme.headline3.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '3 upcoming • 2 completed',
                              style: AppTheme.caption.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryColor.withAlpha(26),
                            AppTheme.secondaryColor.withAlpha(26),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.primaryColor.withAlpha(51),
                          width: 1,
                        ),
                      ),
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).pushNamed('/admin/appointments'),
                        icon: Icon(Icons.arrow_forward, size: 16, color: AppTheme.primaryColor),
                        label: Text(
                          'View All',
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Enhanced Appointments List
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white,
                        AppTheme.primaryColor.withAlpha(5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withAlpha(20),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(
                      color: AppTheme.primaryColor.withAlpha(26),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Appointments list with enhanced cards
                      ..._mockTodaysAppointments.map((appointment) => Column(
                        children: [
                          _buildEnhancedAppointmentCard(appointment),
                          if (appointment != _mockTodaysAppointments.last)
                            Container(
                              height: 1,
                              margin: const EdgeInsets.symmetric(horizontal: 20),
                              color: Colors.grey.withAlpha(26),
                            ),
                        ],
                      )),

                      // Quick actions removed per admin UI simplification
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedStatCard(String title, String value, IconData icon, Color color, String change, String description, IconData trendIcon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(26),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: color.withAlpha(26),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon and trend
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withAlpha(51),
                      color.withAlpha(26),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: color.withAlpha(51),
                    width: 1,
                  ),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
              Container(
                constraints: const BoxConstraints(maxWidth: 70),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: change.startsWith('+') || change.contains('on break') || change.contains('Requires')
                      ? color.withAlpha(26)
                      : Colors.red.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: change.startsWith('+') || change.contains('on break') || change.contains('Requires')
                        ? color.withAlpha(51)
                        : Colors.red.withAlpha(51),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      trendIcon,
                      size: 10,
                      color: change.startsWith('+') || change.contains('on break') || change.contains('Requires')
                          ? color
                          : Colors.red,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        change,
                        style: AppTheme.caption.copyWith(
                          color: change.startsWith('+') || change.contains('on break') || change.contains('Requires')
                              ? color
                              : Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 9,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Value display
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppTheme.headline1.copyWith(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          const SizedBox(height: 2),

          // Title
          Text(
            title,
            style: AppTheme.bodyText1.copyWith(
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 2),

          // Description
          Text(
            description,
            style: AppTheme.caption.copyWith(
              color: Colors.grey[500],
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 6),

          // Progress indicator for some metrics
          if (title == 'Active Staff') ...[
            Container(
              height: 3,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(1.5),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.8, // 8/10 = 0.8
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '80% utilization',
              style: AppTheme.caption.copyWith(
                color: Colors.grey[500],
                fontSize: 9,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ] else if (title == 'Pending') ...[
            Container(
              height: 3,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(1.5),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.3, // 3 pending out of ~10 total
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Low priority',
              style: AppTheme.caption.copyWith(
                color: Colors.grey[500],
                fontSize: 9,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEnhancedActionCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(26),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: color.withAlpha(26),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: color.withAlpha(26),
          highlightColor: color.withAlpha(13),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withAlpha(51),
                        color.withAlpha(26),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: color.withAlpha(51),
                      width: 1,
                    ),
                  ),
                  child: Icon(icon, size: 24, color: color),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: AppTheme.bodyText1.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[800],
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTheme.caption.copyWith(
                    color: Colors.grey[600],
                    height: 1.2,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withAlpha(26),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: AppTheme.primaryColor),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTheme.bodyText1.copyWith(
            fontWeight: FontWeight.w700,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTheme.caption.copyWith(
            color: Colors.grey[600],
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildWelcomeStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTheme.bodyText1.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: AppTheme.caption.copyWith(
            color: Colors.white.withAlpha(204),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedIncomeCard(String period, String amount, IconData icon, Color color, String change, List<double> data, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            color.withAlpha(5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(26),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: color.withAlpha(26),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header with icon and change indicator
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withAlpha(51),
                      color.withAlpha(26),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: color.withAlpha(51),
                    width: 1,
                  ),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: change.startsWith('+')
                      ? Colors.green.withAlpha(26)
                      : Colors.red.withAlpha(26),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: change.startsWith('+')
                        ? Colors.green.withAlpha(51)
                        : Colors.red.withAlpha(51),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      change.startsWith('+') ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 10,
                      color: change.startsWith('+') ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      change,
                      style: AppTheme.caption.copyWith(
                        color: change.startsWith('+') ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Amount display
          Text(
            amount,
            style: AppTheme.headline1.copyWith(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 2),

          // Period and subtitle
          Text(
            period,
            style: AppTheme.bodyText1.copyWith(
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),

          Text(
            subtitle,
            style: AppTheme.caption.copyWith(
              color: Colors.grey[500],
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 12),

          // Enhanced mini chart with gradient
          Container(
            height: 32,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final barWidth = (constraints.maxWidth - (data.length - 1) * 2) / data.length;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: data.map((value) {
                    final maxValue = data.reduce((a, b) => a > b ? a : b);
                    final height = (value / maxValue) * 24;
                    final isHighest = value == maxValue;
                    return Container(
                      width: barWidth,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withAlpha(isHighest ? 204 : 102),
                            color.withAlpha(isHighest ? 153 : 51),
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: isHighest ? [
                          BoxShadow(
                            color: color.withAlpha(76),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ] : null,
                      ),
                      height: height,
                    );
                  }).toList(),
                );
              },
            ),
          ),

          const SizedBox(height: 6),

          // Chart label
          Text(
            'Daily breakdown',
            style: AppTheme.caption.copyWith(
              color: Colors.grey[500],
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedRevenueChart() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.withAlpha(51),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: CustomPaint(
        painter: EnhancedRevenueChartPainter(_mockMonthlyRevenueData),
        child: Container(),
      ),
    );
  }

  Widget _buildChartLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTheme.caption.copyWith(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedAppointmentCard(Appointment appointment) {
    final service = _getServiceById(appointment.serviceId);
    final staff = appointment.staffId != null ? _getStaffById(appointment.staffId!) : null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        splashColor: AppTheme.primaryColor.withAlpha(13),
        highlightColor: AppTheme.primaryColor.withAlpha(5),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Time and status indicator
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _getStatusColor(appointment.status).withAlpha(51),
                      _getStatusColor(appointment.status).withAlpha(26),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _getStatusColor(appointment.status).withAlpha(76),
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      appointment.dateTime.hour.toString().padLeft(2, '0'),
                      style: AppTheme.bodyText1.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _getStatusColor(appointment.status),
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      appointment.dateTime.minute.toString().padLeft(2, '0'),
                      style: AppTheme.caption.copyWith(
                        color: _getStatusColor(appointment.status).withAlpha(204),
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // Appointment details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Customer Name', // TODO: Get from customer data
                            style: AppTheme.bodyText1.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[800],
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          flex: 2,
                          child: _buildEnhancedStatusChip(appointment.status),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        Icon(
                          Icons.content_cut,
                          size: 11,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            service?.name ?? 'Unknown Service',
                            style: AppTheme.bodyText2.copyWith(
                              color: Colors.grey[700],
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        Icon(
                          Icons.person,
                          size: 11,
                          color: AppTheme.secondaryColor,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          flex: 2,
                          child: Text(
                            staff?.name ?? 'Unassigned',
                            style: AppTheme.caption.copyWith(
                              color: Colors.grey[600],
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.attach_money,
                          size: 11,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 1),
                        Flexible(
                          flex: 1,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '₱${appointment.totalPrice.toStringAsFixed(0)}',
                              style: AppTheme.caption.copyWith(
                                color: Colors.green[700],
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action button with popup menu
              Builder(
                builder: (context) => PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'view_details':
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Viewing details for ${service?.name ?? 'Unknown Service'}')),
                        );
                        break;
                      case 'edit':
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Edit appointment feature coming soon!')),
                        );
                        break;
                      case 'reschedule':
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Reschedule appointment feature coming soon!')),
                        );
                        break;
                      case 'cancel':
                        _showCancelConfirmationDialog(context, appointment);
                        break;
                      case 'complete':
                        if (appointment.status != AppointmentStatus.completed) {
                          _showCompleteConfirmationDialog(context, appointment);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Appointment is already completed')),
                          );
                        }
                        break;
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    const PopupMenuItem<String>(
                      value: 'view_details',
                      child: Row(
                        children: [
                          Icon(Icons.visibility, size: 14),
                          SizedBox(width: 4),
                          Text('View Details'),
                        ],
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 14),
                          SizedBox(width: 4),
                          Text('Edit Appointment'),
                        ],
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'reschedule',
                      child: Row(
                        children: [
                          Icon(Icons.schedule, size: 14),
                          SizedBox(width: 4),
                          Text('Reschedule'),
                        ],
                      ),
                    ),
                    if (appointment.status != AppointmentStatus.completed)
                      const PopupMenuItem<String>(
                        value: 'complete',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, size: 14),
                            SizedBox(width: 4),
                            Text('Mark Complete'),
                          ],
                        ),
                      ),
                    if (appointment.status != AppointmentStatus.cancelled)
                      const PopupMenuItem<String>(
                        value: 'cancel',
                        child: Row(
                          children: [
                            Icon(Icons.cancel, size: 14),
                            SizedBox(width: 4),
                            Text('Cancel Appointment'),
                          ],
                        ),
                      ),
                  ],
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.more_vert,
                      size: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.orange;
      case AppointmentStatus.confirmed:
        return AppTheme.primaryColor;
      case AppointmentStatus.inProgress:
        return AppTheme.secondaryColor;
      case AppointmentStatus.completed:
        return Colors.green;
      case AppointmentStatus.cancelled:
        return Colors.red;
    }
  }

  Widget _buildEnhancedStatusChip(AppointmentStatus status) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case AppointmentStatus.pending:
        color = Colors.orange;
        text = 'Pending';
        icon = Icons.schedule;
        break;
      case AppointmentStatus.confirmed:
        color = AppTheme.primaryColor;
        text = 'Confirmed';
        icon = Icons.check_circle;
        break;
      case AppointmentStatus.inProgress:
        color = AppTheme.secondaryColor;
        text = 'In Progress';
        icon = Icons.play_circle;
        break;
      case AppointmentStatus.completed:
        color = Colors.green;
        text = 'Completed';
        icon = Icons.done_all;
        break;
      case AppointmentStatus.cancelled:
        color = Colors.red;
        text = 'Cancelled';
        icon = Icons.cancel;
        break;
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(26),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withAlpha(51),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
            Text(
              text,
              style: AppTheme.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Service? _getServiceById(String id) {
    final services = [
      Service(id: '1', name: 'Haircut', description: '', duration: 45, price: 35.0, category: 'Hair'),
      Service(id: '2', name: 'Hair Color', description: '', duration: 120, price: 85.0, category: 'Hair'),
      Service(id: '3', name: 'Beard Trim', description: '', duration: 30, price: 20.0, category: 'Beard'),
    ];
    return services.firstWhere((service) => service.id == id);
  }

  Staff? _getStaffById(String id) {
    final staff = [
      Staff(id: '1', name: 'Alex Johnson', specialty: 'Hair Stylist', rating: 4.8, reviewCount: 127, services: []),
      Staff(id: '2', name: 'Maria Garcia', specialty: 'Beard Specialist', rating: 4.9, reviewCount: 89, services: []),
    ];
    return staff.firstWhere((s) => s.id == id);
  }

  void _showCancelConfirmationDialog(BuildContext context, Appointment appointment) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cancel Appointment'),
          content: const Text('Are you sure you want to cancel this appointment? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () {
                // TODO: Implement actual cancellation logic
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Appointment cancelled successfully')),
                );
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Yes, Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showCompleteConfirmationDialog(BuildContext context, Appointment appointment) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Mark as Completed'),
          content: const Text('Are you sure you want to mark this appointment as completed?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () {
                // TODO: Implement actual completion logic
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Appointment marked as completed')),
                );
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.green),
              child: const Text('Yes, Complete'),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to log out? You will need to log in again to access the admin dashboard.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                await authProvider.logout();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/onboarding',
                  (route) => false,
                  arguments: {'isAdmin': false, 'startWithLogin': true},
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}

// Mock data
final _mockTodaysAppointments = [
  Appointment(
    id: '1',
    customerId: 'user1',
    serviceId: '1',
    staffId: '1',
    dateTime: DateTime.now().add(const Duration(hours: 2)),
    duration: 45,
    totalPrice: 35.0,
    status: AppointmentStatus.confirmed,
  ),
  Appointment(
    id: '2',
    customerId: 'user2',
    serviceId: '3',
    staffId: '2',
    dateTime: DateTime.now().add(const Duration(hours: 4)),
    duration: 30,
    totalPrice: 20.0,
    status: AppointmentStatus.pending,
  ),
  Appointment(
    id: '3',
    customerId: 'user3',
    serviceId: '2',
    staffId: '1',
    dateTime: DateTime.now().add(const Duration(hours: 6)),
    duration: 120,
    totalPrice: 85.0,
    status: AppointmentStatus.confirmed,
  ),
];

// Income mock data
final _mockWeeklyIncome = [850.0, 920.0, 780.0, 1050.0, 1200.0, 1100.0, 1245.0];
final _mockMonthlyIncome = [42000.0, 38500.0, 45200.0, 39800.0, 43100.0, 48200.0];

// Monthly revenue data for chart (last 6 months)
final _mockMonthlyRevenueData = [
  {'month': 'Jul', 'revenue': 42000.0},
  {'month': 'Aug', 'revenue': 38500.0},
  {'month': 'Sep', 'revenue': 45200.0},
  {'month': 'Oct', 'revenue': 39800.0},
  {'month': 'Nov', 'revenue': 43100.0},
  {'month': 'Dec', 'revenue': 48200.0},
];

// Enhanced Revenue Chart Painter
class EnhancedRevenueChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;

  EnhancedRevenueChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    // Colors and paints
    final linePaint = Paint()
      ..color = AppTheme.primaryColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppTheme.primaryColor.withAlpha(76),
          AppTheme.primaryColor.withAlpha(13),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = Colors.grey.withAlpha(38)
      ..strokeWidth = 1;

    final pointPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final pointBorderPaint = Paint()
      ..color = AppTheme.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final targetLinePaint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Calculate dimensions
    final maxRevenue = data.map((d) => d['revenue'] as double).reduce((a, b) => a > b ? a : b);
    final targetRevenue = maxRevenue * 0.85; // 85% target line
    final chartHeight = size.height * 0.8;
    final chartBottom = size.height - 20;

    // Draw horizontal grid lines
    for (int i = 0; i <= 4; i++) {
      final y = 20 + (i * chartHeight / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw target line
    final targetY = 20 + chartHeight - ((targetRevenue / maxRevenue) * chartHeight);
    canvas.drawLine(Offset(0, targetY), Offset(size.width, targetY), targetLinePaint);

    // Calculate points
    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = (i * (size.width - 40)) / (data.length - 1) + 20;
      final y = 20 + chartHeight - ((data[i]['revenue'] / maxRevenue) * chartHeight);
      points.add(Offset(x, y));
    }

    // Draw filled area with gradient
    if (points.length > 1) {
      final path = Path();
      path.moveTo(points[0].dx, chartBottom);
      for (final point in points) {
        path.lineTo(point.dx, point.dy);
      }
      path.lineTo(points.last.dx, chartBottom);
      path.close();
      canvas.drawPath(path, fillPaint);
    }

    // Draw smooth line
    if (points.length > 1) {
      final path = Path();
      path.moveTo(points[0].dx, points[0].dy);

      for (int i = 0; i < points.length - 1; i++) {
        final current = points[i];
        final next = points[i + 1];
        final controlPoint1 = Offset(
          current.dx + (next.dx - current.dx) / 3,
          current.dy,
        );
        final controlPoint2 = Offset(
          next.dx - (next.dx - current.dx) / 3,
          next.dy,
        );
        path.cubicTo(
          controlPoint1.dx, controlPoint1.dy,
          controlPoint2.dx, controlPoint2.dy,
          next.dx, next.dy,
        );
      }

      canvas.drawPath(path, linePaint);
    }

    // Draw data points with enhanced styling
    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      canvas.drawCircle(point, 6, pointPaint);
      canvas.drawCircle(point, 6, pointBorderPaint);

      // Add value labels for key points
      if (i == 0 || i == points.length - 1 || data[i]['revenue'] == maxRevenue) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: '₱${(data[i]['revenue'] / 1000).round()}k',
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        final labelY = point.dy - 25;
        final labelX = point.dx - textPainter.width / 2;

        // Draw label background
        final labelRect = Rect.fromLTWH(
          labelX - 4,
          labelY - 2,
          textPainter.width + 8,
          textPainter.height + 4,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(labelRect, const Radius.circular(4)),
          Paint()..color = Colors.white,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(labelRect, const Radius.circular(4)),
          Paint()
            ..color = AppTheme.primaryColor.withAlpha(51)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );

        textPainter.paint(canvas, Offset(labelX, labelY));
      }
    }

    // Draw month labels with better styling
    for (int i = 0; i < data.length; i++) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: data[i]['month'],
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      final x = (i * (size.width - 40)) / (data.length - 1) + 20 - textPainter.width / 2;
      textPainter.paint(canvas, Offset(x, size.height - 15));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
