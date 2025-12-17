import 'package:flutter/material.dart';
import '../../utils/theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('About', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // App Logo and Name
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Icon(
                      Icons.content_cut,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'SalonStyle',
                    style: AppTheme.headline1.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Version 1.0.0',
                    style: AppTheme.bodyText2.copyWith(color: Colors.white.withOpacity(0.8)),
                  ),
                ],
              ),
            ),

            // About Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mission Statement
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Our Mission',
                            style: AppTheme.headline3,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'At SalonStyle, we believe everyone deserves to look and feel their best. Our mission is to connect you with the finest beauty professionals in a seamless, convenient way. We make booking appointments simple, so you can focus on what matters most - feeling confident and beautiful.',
                            style: AppTheme.bodyText2,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // What We Offer
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'What We Offer',
                            style: AppTheme.headline3,
                          ),
                          const SizedBox(height: 16),

                          _buildFeatureItem(
                            'Expert Stylists',
                            'Connect with certified professionals in hair, beauty, and wellness services.',
                          ),

                          _buildFeatureItem(
                            'Easy Booking',
                            'Book appointments anytime, anywhere with our user-friendly mobile app.',
                          ),

                          _buildFeatureItem(
                            'Flexible Scheduling',
                            'Choose from multiple time slots and reschedule with ease.',
                          ),

                          _buildFeatureItem(
                            'Quality Assurance',
                            'All our partner salons maintain the highest standards of service.',
                          ),

                          _buildFeatureItem(
                            'Loyalty Rewards',
                            'Earn points on every booking and redeem them for exclusive discounts.',
                          ),

                          _buildFeatureItem(
                            'Secure Payments',
                            'Multiple payment options with bank-grade security.',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Contact Information
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Contact Us',
                            style: AppTheme.headline3,
                          ),
                          const SizedBox(height: 16),

                          ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.location_on,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            title: Text('Address', style: AppTheme.bodyText1),
                            subtitle: const Text('123 Beauty Street, Makati City, Philippines 1223'),
                          ),

                          ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTheme.secondaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.phone,
                                color: AppTheme.secondaryColor,
                              ),
                            ),
                            title: Text('Phone', style: AppTheme.bodyText1),
                            subtitle: const Text('+63 2 1234 5678'),
                          ),

                          ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTheme.accentColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.email,
                                color: AppTheme.accentColor,
                              ),
                            ),
                            title: Text('Email', style: AppTheme.bodyText1),
                            subtitle: const Text('hello@salonstyle.ph'),
                          ),

                          ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.purple.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.language,
                                color: Colors.purple,
                              ),
                            ),
                            title: Text('Website', style: AppTheme.bodyText1),
                            subtitle: const Text('www.salonstyle.ph'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Social Media
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Follow Us',
                            style: AppTheme.headline3,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildSocialButton('Facebook', Icons.facebook, Colors.blue),
                              _buildSocialButton('Instagram', Icons.camera_alt, Colors.pink),
                              _buildSocialButton('Twitter', Icons.alternate_email, Colors.lightBlue),
                              _buildSocialButton('TikTok', Icons.music_note, Colors.black),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Copyright
                  Center(
                    child: Text(
                      '© 2024 SalonStyle. All rights reserved.',
                      style: AppTheme.caption,
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: 12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTheme.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton(String platform, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(25),
          ),
          child: IconButton(
            onPressed: () {
              // TODO: Open social media link
              // For now, just show a message
            },
            icon: Icon(icon, color: color),
            iconSize: 24,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          platform,
          style: AppTheme.caption,
        ),
      ],
    );
  }
}