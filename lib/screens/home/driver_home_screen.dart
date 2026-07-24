import 'package:flutter/material.dart';

import '../../core/services/api_service.dart';
import '../../models/driver_profile.dart';

import '../auth/driver_login_screen.dart';
import '../auth/driver_registration_screen.dart';

import '../rides/available_rides_screen.dart';
import '../rides/ride_history_screen.dart';

import '../earnings/earnings_screen.dart';

import '../support/support_screen.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({
    super.key,
  });

  @override
  State<DriverHomeScreen> createState() =>
      _DriverHomeScreenState();
}

class _DriverHomeScreenState
    extends State<DriverHomeScreen> {
  DriverProfile? _driver;

  bool _isLoading = true;

  bool _isUpdatingStatus = false;

  @override
  void initState() {
    super.initState();

    _loadDriverProfile();
  }

  // ============================================================
  // LOAD DRIVER PROFILE
  // ============================================================

  Future<void> _loadDriverProfile() async {
    try {
      final driver =
          await ApiService.getDriverProfile();

      if (!mounted) return;

      setState(() {
        _driver = driver;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      final errorMessage = e
          .toString()
          .replaceFirst(
            'Exception: ',
            '',
          );

      // ========================================================
      // DRIVER PROFILE DOES NOT EXIST
      // ========================================================

      if (errorMessage
          .toLowerCase()
          .contains(
            'driver profile not found',
          )) {
        setState(() {
          _isLoading = false;
        });

        _openDriverRegistration();

        return;
      }

      // ========================================================
      // OTHER ERROR
      // ========================================================

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text(errorMessage),
        ),
      );
    }
  }

  // ============================================================
  // OPEN DRIVER REGISTRATION
  // ============================================================

  Future<void>
      _openDriverRegistration() async {
    final registered =
        await Navigator.push<bool>(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const DriverRegistrationScreen(),
      ),
    );

    if (!mounted) return;

    // ==========================================================
    // REGISTRATION SUCCESSFUL
    // ==========================================================

    if (registered == true) {
      setState(() {
        _isLoading = true;
      });

      await _loadDriverProfile();
    }
  }

  // ============================================================
  // UPDATE ONLINE / OFFLINE STATUS
  // ============================================================

  Future<void> _toggleOnlineStatus(
    bool value,
  ) async {
    if (_driver == null) {
      return;
    }

    // ==========================================================
    // DRIVER MUST BE VERIFIED
    // ==========================================================

    if (!_driver!.isVerified) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Your driver account must be verified before you can go online.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      // ========================================================
      // UPDATE STATUS
      // ========================================================

      await ApiService.updateDriverStatus(
        isOnline: value,
      );

      // ========================================================
      // GET UPDATED PROFILE
      // ========================================================

      final updatedProfile =
          await ApiService.getDriverProfile();

      if (!mounted) return;

      setState(() {
        _driver = updatedProfile;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            updatedProfile.isOnline
                ? 'You are now online and available for rides.'
                : 'You are now offline.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst(
                  'Exception: ',
                  '',
                ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingStatus = false;
        });
      }
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _logout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const DriverLoginScreen(),
      ),

      (route) => false,
    );
  }

  // ============================================================
  // OPEN AVAILABLE RIDES
  // ============================================================

  void _openAvailableRides() {
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const AvailableRidesScreen(),
      ),
    );
  }

  // ============================================================
  // OPEN EARNINGS
  // ============================================================

  void _openEarnings() {
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const EarningsScreen(),
      ),
    );
  }

  // ============================================================
  // OPEN RIDE HISTORY
  // ============================================================

  void _openRideHistory() {
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const RideHistoryScreen(),
      ),
    );
  }

  // ============================================================
  // OPEN SUPPORT
  // ============================================================

  void _openSupport() {
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const SupportScreen(),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    // ==========================================================
    // LOADING
    // ==========================================================

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    // ==========================================================
    // DRIVER PROFILE NOT AVAILABLE
    // ==========================================================

    if (_driver == null) {
      return Scaffold(
        appBar: AppBar(
          title:
              const Text(
            'RydeX Driver',
          ),
        ),

        body: Center(
          child: Padding(
            padding:
                const EdgeInsets.all(24),

            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              children: [
                const Icon(
                  Icons
                      .person_off_outlined,

                  size: 64,
                ),

                const SizedBox(
                  height: 16,
                ),

                const Text(
                  'Driver profile not available',

                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                const Text(
                  'Please register as a RydeX driver to continue.',

                  textAlign:
                      TextAlign.center,
                ),

                const SizedBox(
                  height: 24,
                ),

                ElevatedButton(
                  onPressed:
                      _openDriverRegistration,

                  child:
                      const Text(
                    'REGISTER AS DRIVER',
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                OutlinedButton(
                  onPressed:
                      _logout,

                  child:
                      const Text(
                    'LOG OUT',
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ==========================================================
    // DRIVER PROFILE EXISTS
    // ==========================================================

    final driver = _driver!;

    return Scaffold(
      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        title:
            const Text(
          'RydeX Driver',
        ),

        actions: [
          // ====================================================
          // NOTIFICATIONS
          // ====================================================

          IconButton(
            onPressed: () {
              // TODO:
              // Open notifications screen.
            },

            icon:
                const Icon(
              Icons
                  .notifications_outlined,
            ),
          ),

          // ====================================================
          // MENU
          // ====================================================

          PopupMenuButton<String>(
            onSelected:
                (value) {
              if (value ==
                  'profile') {
                // TODO:
                // Open driver profile.
              }

              if (value ==
                  'settings') {
                // TODO:
                // Open settings.
              }

              if (value ==
                  'logout') {
                _logout();
              }
            },

            itemBuilder:
                (context) {
              return const [
                PopupMenuItem(
                  value:
                      'profile',

                  child:
                      Text(
                    'Profile',
                  ),
                ),

                PopupMenuItem(
                  value:
                      'settings',

                  child:
                      Text(
                    'Settings',
                  ),
                ),

                PopupMenuItem(
                  value:
                      'logout',

                  child:
                      Text(
                    'Logout',
                  ),
                ),
              ];
            },
          ),
        ],
      ),

      // ========================================================
      // MAIN BODY
      // ========================================================

      body:
          RefreshIndicator(
        onRefresh:
            _loadDriverProfile,

        child:
            ListView(
          padding:
              const EdgeInsets.all(
            20,
          ),

          children: [
            // ==================================================
            // DRIVER HEADER
            // ==================================================

            Card(
              child:
                  Padding(
                padding:
                    const EdgeInsets.all(
                  20,
                ),

                child:
                    Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,

                      child:
                          Icon(
                        Icons.person,

                        size: 32,
                      ),
                    ),

                    const SizedBox(
                      width: 16,
                    ),

                    Expanded(
                      child:
                          Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          // ==================================
                          // DRIVER NAME
                          // ==================================

                          Text(
                            'Welcome, ${driver.fullName}',

                            style:
                                const TextStyle(
                              fontSize: 18,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 6,
                          ),

                          // ==================================
                          // PHONE
                          // ==================================

                          Text(
                            'Phone: ${driver.phoneNumber}',
                          ),

                          const SizedBox(
                            height: 4,
                          ),

                          // ==================================
                          // EMAIL
                          // ==================================

                          Text(
                            'Email: ${driver.email}',

                            style:
                                TextStyle(
                              color:
                                  Colors.grey[600],
                            ),
                          ),

                          const SizedBox(
                            height: 4,
                          ),

                          // ==================================
                          // LICENSE
                          // ==================================

                          Text(
                            'License: ${driver.licenseNumber}',

                            style:
                                TextStyle(
                              color:
                                  Colors.grey[600],
                            ),
                          ),

                          const SizedBox(
                            height: 4,
                          ),

                          // ==================================
                          // DRIVER ID
                          // ==================================

                          Text(
                            'Driver ID: ${driver.id}',

                            style:
                                TextStyle(
                              color:
                                  Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            // ==================================================
            // VERIFICATION STATUS
            // ==================================================

            Card(
              child:
                  Padding(
                padding:
                    const EdgeInsets.all(
                  20,
                ),

                child:
                    Row(
                  children: [
                    Icon(
                      driver.isVerified
                          ? Icons.verified
                          : Icons.pending,

                      size: 32,

                      color:
                          driver.isVerified
                              ? Colors.green
                              : Colors.orange,
                    ),

                    const SizedBox(
                      width: 16,
                    ),

                    Expanded(
                      child:
                          Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          const Text(
                            'Verification Status',

                            style:
                                TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 4,
                          ),

                          Text(
                            driver.isVerified
                                ? 'Your account is verified'
                                : 'Verification pending',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            // ==================================================
            // ONLINE STATUS
            // ==================================================

            Card(
              child:
                  Padding(
                padding:
                    const EdgeInsets.all(
                  20,
                ),

                child:
                    Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,

                  children: [
                    Expanded(
                      child:
                          Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          Text(
                            driver.isOnline
                                ? 'You are Online'
                                : 'You are Offline',

                            style:
                                const TextStyle(
                              fontSize: 18,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 6,
                          ),

                          Text(
                            driver.isOnline
                                ? 'You can receive ride requests'
                                : 'Go online to receive rides',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      width: 16,
                    ),

                    _isUpdatingStatus
                        ? const SizedBox(
                            height: 24,

                            width: 24,

                            child:
                                CircularProgressIndicator(),
                          )
                        : Switch(
                            value:
                                driver.isOnline,

                            onChanged:
                                driver.isVerified
                                    ? _toggleOnlineStatus
                                    : null,
                          ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            // ==================================================
            // QUICK ACTIONS
            // ==================================================

            const Text(
              'Quick Actions',

              style:
                  TextStyle(
                fontSize: 20,

                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            // ==================================================
            // AVAILABLE RIDES + EARNINGS
            // ==================================================

            Row(
              children: [
                Expanded(
                  child:
                      _QuickActionCard(
                    icon:
                        Icons.local_taxi,

                    title:
                        'Available Rides',

                    onTap:
                        _openAvailableRides,
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                Expanded(
                  child:
                      _QuickActionCard(
                    icon:
                        Icons.account_balance_wallet,

                    title:
                        'Earnings',

                    onTap:
                        _openEarnings,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 12,
            ),

            // ==================================================
            // RIDE HISTORY + SUPPORT
            // ==================================================

            Row(
              children: [
                Expanded(
                  child:
                      _QuickActionCard(
                    icon:
                        Icons.history,

                    title:
                        'Ride History',

                    onTap:
                        _openRideHistory,
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                Expanded(
                  child:
                      _QuickActionCard(
                    icon:
                        Icons.support_agent,

                    title:
                        'Support',

                    onTap:
                        _openSupport,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 30,
            ),

            // ==================================================
            // VERIFICATION WARNING
            // ==================================================

            if (!driver.isVerified)
              Card(
                child:
                    Padding(
                  padding:
                      const EdgeInsets.all(
                    20,
                  ),

                  child:
                      Column(
                    children: [
                      const Icon(
                        Icons.info_outline,

                        size: 32,
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      const Text(
                        'Your driver account is awaiting verification.',

                        textAlign:
                            TextAlign.center,

                        style:
                            TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      const Text(
                        'You will be able to go online and receive rides once your account has been verified.',

                        textAlign:
                            TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// QUICK ACTION CARD
// ================================================================

class _QuickActionCard
    extends StatelessWidget {
  final IconData icon;

  final String title;

  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,

    required this.title,

    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return InkWell(
      onTap:
          onTap,

      borderRadius:
          BorderRadius.circular(
        16,
      ),

      child:
          Card(
        child:
            Padding(
          padding:
              const EdgeInsets.all(
            20,
          ),

          child:
              Column(
            children: [
              Icon(
                icon,

                size: 32,
              ),

              const SizedBox(
                height: 10,
              ),

              Text(
                title,

                textAlign:
                    TextAlign.center,

                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}