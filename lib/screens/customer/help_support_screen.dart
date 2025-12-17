import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/theme.dart';
import 'report_problem_screen.dart';
import 'feedback_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Help & Support', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact Information
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.support_agent,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Need Help?',
                    style: AppTheme.headline2.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Our support team is here to help you',
                    style: AppTheme.bodyText2.copyWith(color: Colors.white.withOpacity(0.8)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildContactButton(context, 'Call', Icons.phone),
                      _buildContactButton(context, 'Chat', Icons.chat),
                      _buildContactButton(context, 'Email', Icons.email),
                    ],
                  ),
                ],
              ),
            ),

            // FAQ Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Frequently Asked Questions',
                    style: AppTheme.headline3,
                  ),
                  const SizedBox(height: 16),

                  _buildFAQItem(
                    'How do I book an appointment?',
                    'Tap the "Book Now" button on the home screen, select your preferred service, choose a stylist, and pick a time that works for you.',
                  ),

                  _buildFAQItem(
                    'Can I reschedule my appointment?',
                    'Yes, you can reschedule up to 24 hours before your appointment through the app. Go to your appointments and tap "Reschedule".',
                  ),

                  _buildFAQItem(
                    'What payment methods do you accept?',
                    'We accept credit/debit cards, GCash, Maya, and cash payments at the salon.',
                  ),

                  _buildFAQItem(
                    'How do I cancel my appointment?',
                    'You can cancel your appointment up to 2 hours before the scheduled time through the app. Cancellations are free within this window.',
                  ),

                  _buildFAQItem(
                    'Do you offer loyalty points?',
                    'Yes! Earn 10 points for every ₱100 spent. Redeem points for discounts on future services.',
                  ),

                  _buildFAQItem(
                    'What should I do if I\'m running late?',
                    'Please call the salon directly if you\'re running more than 15 minutes late. We appreciate your consideration.',
                  ),
                ],
              ),
            ),

            // Quick Actions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Actions',
                    style: AppTheme.headline3,
                  ),
                  const SizedBox(height: 16),

                  _buildQuickAction(
                    'Report a Problem',
                    'Let us know about any issues you encountered',
                    Icons.report_problem,
                    () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ReportProblemScreen()),
                      );
                    },
                  ),

                  _buildQuickAction(
                    'Service Feedback',
                    'Share your experience with our services',
                    Icons.feedback,
                    () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FeedbackScreen(type: 'service')),
                      );
                    },
                  ),

                  _buildQuickAction(
                    'App Feedback',
                    'Help us improve the app',
                    Icons.thumb_up,
                    () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FeedbackScreen(type: 'app')),
                      );
                    },
                  ),
                ],
              ),
            ),

            // App Information
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'App Information',
                    style: AppTheme.headline3,
                  ),
                  const SizedBox(height: 16),

                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.info),
                          title: Text('Version', style: AppTheme.bodyText1),
                          subtitle: const Text('1.0.0'),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.business),
                          title: Text('Developer', style: AppTheme.bodyText1),
                          subtitle: const Text('SalonStyle Team'),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.privacy_tip),
                          title: Text('Privacy Policy', style: AppTheme.bodyText1),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            _showPrivacyPolicy(context);
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.description),
                          title: Text('Terms of Service', style: AppTheme.bodyText1),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            _showTermsOfService(context);
                          },
                        ),
                      ],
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

  Widget _buildContactButton(BuildContext context, String label, IconData icon) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(30),
          ),
          child: IconButton(
            onPressed: () async {
              if (label == 'Call') {
                final Uri phoneUri = Uri(scheme: 'tel', path: '+63212345678');
                if (await canLaunchUrl(phoneUri)) {
                  await launchUrl(phoneUri);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Unable to make phone call')),
                  );
                }
              } else if (label == 'Chat') {
                // TODO: Open chat application or web chat
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Live chat feature coming soon!')),
                );
              } else if (label == 'Email') {
                final Uri emailUri = Uri(
                  scheme: 'mailto',
                  path: 'hello@salonstyle.ph',
                  queryParameters: {'subject': 'Support Request'},
                );
                if (await canLaunchUrl(emailUri)) {
                  await launchUrl(emailUri);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Unable to open email client')),
                  );
                }
              }
            },
            icon: Icon(icon, color: Colors.white),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTheme.caption.copyWith(color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: AppTheme.bodyText2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(String title, String subtitle, IconData icon, VoidCallback onPressed) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.primaryColor),
        ),
        title: Text(title, style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: AppTheme.caption),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onPressed,
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'SalonStyle Privacy Policy\n\n'
            'Last updated: January 2024\n\n'
            'This Privacy Policy describes how SalonStyle ("we", "us", or "our") collects, uses, and protects your personal information when you use our mobile application.\n\n'
            'Information We Collect:\n'
            '• Personal information (name, email, phone number)\n'
            '• Appointment booking details\n'
            '• Payment information\n'
            '• Device information and usage data\n\n'
            'How We Use Your Information:\n'
            '• To provide and manage our services\n'
            '• To process payments and bookings\n'
            '• To communicate with you about appointments\n'
            '• To improve our services and app functionality\n\n'
            'Information Sharing:\n'
            'We do not sell, trade, or rent your personal information to third parties. We may share information only in limited circumstances as described in this policy.\n\n'
            'Data Security:\n'
            'We implement appropriate security measures to protect your personal information against unauthorized access, alteration, disclosure, or destruction.\n\n'
            'Contact Us:\n'
            'If you have questions about this Privacy Policy, please contact us at privacy@salonstyle.ph',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'SalonStyle Terms of Service\n\n'
            'Last updated: January 2024\n\n'
            'Welcome to SalonStyle! These Terms of Service ("Terms") govern your use of our mobile application and services.\n\n'
            'Acceptance of Terms:\n'
            'By accessing and using SalonStyle, you accept and agree to be bound by the terms and provision of this agreement.\n\n'
            'Services:\n'
            'SalonStyle provides a platform for booking salon and barber services. We connect customers with licensed professionals.\n\n'
            'User Responsibilities:\n'
            '• Provide accurate information when booking\n'
            '• Arrive on time for appointments\n'
            '• Respect salon staff and property\n'
            '• Cancel or reschedule with appropriate notice\n\n'
            'Booking and Cancellation:\n'
            '• Appointments can be cancelled up to 2 hours before the scheduled time\n'
            '• Late cancellations may incur fees\n'
            '• No-shows may result in booking restrictions\n\n'
            'Payments:\n'
            '• All prices are displayed in Philippine Pesos\n'
            '• Payment is due at the time of service unless otherwise arranged\n'
            '• We accept various payment methods as indicated in the app\n\n'
            'Limitation of Liability:\n'
            'SalonStyle is not responsible for the quality of services provided by individual stylists or salons.\n\n'
            'Contact Information:\n'
            'For questions about these Terms, please contact us at legal@salonstyle.ph',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}