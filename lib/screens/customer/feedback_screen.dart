import 'package:flutter/material.dart';
import '../../utils/theme.dart';

class FeedbackScreen extends StatefulWidget {
  final String type; // 'service' or 'app'

  const FeedbackScreen({super.key, required this.type});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  int _rating = 0;
  final _feedbackController = TextEditingController();
  bool _wouldRecommend = true;
  String _selectedImprovement = '';

  final List<String> _improvementAreas = [
    'User Interface',
    'Booking Process',
    'Payment System',
    'Customer Service',
    'App Performance',
    'Service Quality',
    'Staff Professionalism',
    'Price/Value',
    'Other',
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.type == 'service' ? 'Service Feedback' : 'App Feedback',
          style: AppTheme.headline3,
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Rating Section
              Text(
                'How would you rate your experience?',
                style: AppTheme.headline3,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    onPressed: () {
                      setState(() {
                        _rating = index + 1;
                      });
                    },
                    icon: Icon(
                      index < _rating ? Icons.star : Icons.star_border,
                      size: 40,
                      color: index < _rating ? Colors.amber : Colors.grey,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  _getRatingText(),
                  style: AppTheme.bodyText2,
                ),
              ),

              const SizedBox(height: 32),

              // Feedback Text
              Text(
                'Tell us more about your experience',
                style: AppTheme.headline3,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _feedbackController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: widget.type == 'service'
                      ? 'How was your service? What did you like or dislike?'
                      : 'What do you think about the app? Any suggestions?',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please share your feedback';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Would Recommend
              Text(
                'Would you recommend us to others?',
                style: AppTheme.headline3,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<bool>(
                      title: const Text('Yes'),
                      value: true,
                      groupValue: _wouldRecommend,
                      onChanged: (value) {
                        setState(() {
                          _wouldRecommend = value!;
                        });
                      },
                      activeColor: AppTheme.primaryColor,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<bool>(
                      title: const Text('No'),
                      value: false,
                      groupValue: _wouldRecommend,
                      onChanged: (value) {
                        setState(() {
                          _wouldRecommend = value!;
                        });
                      },
                      activeColor: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Areas for Improvement
              Text(
                'What can we improve?',
                style: AppTheme.headline3,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _improvementAreas.map((area) {
                  final isSelected = _selectedImprovement == area;
                  return FilterChip(
                    label: Text(area),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedImprovement = selected ? area : '';
                      });
                    },
                    backgroundColor: AppTheme.surfaceColor,
                    selectedColor: AppTheme.primaryColor.withOpacity(0.1),
                    checkmarkColor: AppTheme.primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitFeedback,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    ),
                  ),
                  child: const Text('Submit Feedback'),
                ),
              ),

              const SizedBox(height: 16),

              // Additional Info
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your feedback matters!',
                        style: AppTheme.headline3,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'We use your feedback to improve our services and app experience. Thank you for taking the time to share your thoughts with us.',
                        style: AppTheme.bodyText2,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRatingText() {
    switch (_rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return 'Tap to rate';
    }
  }

  void _submitFeedback() {
    if (_formKey.currentState!.validate() && _rating > 0) {
      // TODO: Submit feedback to backend
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Thank You!'),
          content: const Text(
            'Your feedback has been submitted successfully. We appreciate you taking the time to share your experience with us.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to help screen
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a rating')),
      );
    }
  }
}