import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/theme.dart';
import '../../utils/cloudinary_service.dart';
import '../../providers/auth_provider.dart';
import '../../core/di/injection_container.dart';
import '../../features/user/presentation/user_profile_view_model.dart';

class EditProfileScreen extends StatefulWidget {
	const EditProfileScreen({super.key});

	@override
	State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
	final _formKey = GlobalKey<FormState>();
	final _nameController = TextEditingController();
	final _emailController = TextEditingController();
	final _phoneController = TextEditingController();
	final _addressController = TextEditingController();
	final _bioController = TextEditingController();

	final ImagePicker _imagePicker = ImagePicker();
	final CloudinaryService _cloudinaryService = CloudinaryService();
	late UserProfileViewModel _userProfileViewModel;

	@override
	void initState() {
		super.initState();
		_userProfileViewModel = getIt<UserProfileViewModel>();
		final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
		if (user != null) {
			_nameController.text = user.name;
			_emailController.text = user.email;
			_phoneController.text = user.phone;
		}
	}

	@override
	void dispose() {
		_nameController.dispose();
		_emailController.dispose();
		_phoneController.dispose();
		_addressController.dispose();
		_bioController.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: Text('Edit Profile', style: AppTheme.headline3),
				backgroundColor: Colors.white,
				foregroundColor: AppTheme.textPrimary,
				elevation: 0,
				actions: [
					TextButton(
						onPressed: _saveProfile,
						child: Text(
							'Save',
							style: TextStyle(
								color: AppTheme.primaryColor,
								fontWeight: FontWeight.w600,
							),
						),
					),
				],
			),
			body: SingleChildScrollView(
				padding: const EdgeInsets.all(16),
				child: Form(
					key: _formKey,
					child: Column(
						crossAxisAlignment: CrossAxisAlignment.start,
						children: [
							Center(
								child: Column(
									children: [
																				Container(
																						width: 100,
																						height: 100,
																						decoration: BoxDecoration(
																								color: AppTheme.primaryColor.withOpacity(0.1),
																								borderRadius: BorderRadius.circular(50),
																						),
																						child: Builder(builder: (context) {
																							final user = Provider.of<AuthProvider>(context).currentUser;
																							if (user?.profileImage != null && user!.profileImage!.isNotEmpty) {
																								return ClipRRect(
																									borderRadius: BorderRadius.circular(50),
																									child: Image.network(
																										user.profileImage!,
																										fit: BoxFit.cover,
																										width: 100,
																										height: 100,
																										errorBuilder: (c, e, s) => const Icon(Icons.person, size: 50, color: AppTheme.primaryColor),
																									),
																								);
																							}
																							return const Icon(
																								Icons.person,
																								size: 50,
																								color: AppTheme.primaryColor,
																							);
																						}),
																				),
										const SizedBox(height: 12),
										ElevatedButton(
											onPressed: _changePhoto,
											child: const Text('Change Photo'),
										),
									],
								),
							),

							const SizedBox(height: 32),

							Text('Personal Information', style: AppTheme.headline3),
							const SizedBox(height: 16),

							TextFormField(
								controller: _nameController,
								decoration: InputDecoration(
									labelText: 'Full Name',
									prefixIcon: const Icon(Icons.person),
									border: OutlineInputBorder(
										borderRadius: BorderRadius.circular(AppTheme.borderRadius),
									),
								),
								validator: (value) {
									if (value == null || value.isEmpty) return 'Please enter your name';
									return null;
								},
							),
							const SizedBox(height: 16),

							TextFormField(
								controller: _emailController,
								decoration: InputDecoration(
									labelText: 'Email',
									prefixIcon: const Icon(Icons.email),
									border: OutlineInputBorder(
										borderRadius: BorderRadius.circular(AppTheme.borderRadius),
									),
								),
								validator: (value) {
									if (value == null || value.isEmpty) return 'Please enter your email';
									if (!value.contains('@')) return 'Please enter a valid email';
									return null;
								},
							),
							const SizedBox(height: 16),

							TextFormField(
								controller: _phoneController,
								decoration: InputDecoration(
									labelText: 'Phone Number',
									prefixIcon: const Icon(Icons.phone),
									border: OutlineInputBorder(
										borderRadius: BorderRadius.circular(AppTheme.borderRadius),
									),
								),
								validator: (value) {
									if (value == null || value.isEmpty) return 'Please enter your phone number';
									return null;
								},
							),
							const SizedBox(height: 16),

							TextFormField(
								controller: _addressController,
								maxLines: 3,
								decoration: InputDecoration(
									labelText: 'Address',
									prefixIcon: const Icon(Icons.location_on),
									border: OutlineInputBorder(
										borderRadius: BorderRadius.circular(AppTheme.borderRadius),
									),
								),
							),
							const SizedBox(height: 16),

							TextFormField(
								controller: _bioController,
								maxLines: 4,
								decoration: InputDecoration(
									labelText: 'Bio',
									hintText: 'Tell us about yourself...',
									prefixIcon: const Icon(Icons.description),
									border: OutlineInputBorder(
										borderRadius: BorderRadius.circular(AppTheme.borderRadius),
									),
								),
							),

							const SizedBox(height: 32),

							Text('Preferences', style: AppTheme.headline3),
							const SizedBox(height: 16),

							_buildPreferenceTile('Email Notifications', 'Receive booking confirmations and updates', true, (v) {}),
							_buildPreferenceTile('SMS Notifications', 'Receive appointment reminders via SMS', true, (v) {}),
							_buildPreferenceTile('Marketing Emails', 'Receive offers and promotions', false, (v) {}),

							const SizedBox(height: 32),

							SizedBox(
								width: double.infinity,
								child: ElevatedButton(
									onPressed: _saveProfile,
									style: ElevatedButton.styleFrom(
										padding: const EdgeInsets.symmetric(vertical: 16),
										shape: RoundedRectangleBorder(
											borderRadius: BorderRadius.circular(AppTheme.borderRadius),
										),
									),
									child: const Text('Save Changes'),
								),
							),
						],
					),
				),
			),
		);
	}

	Widget _buildPreferenceTile(String title, String subtitle, bool initialValue, Function(bool) onChanged) {
		return Card(
			margin: const EdgeInsets.only(bottom: 8),
			shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.borderRadius)),
			child: SwitchListTile(
				title: Text(title, style: AppTheme.bodyText1),
				subtitle: Text(subtitle, style: AppTheme.caption),
				value: initialValue,
				onChanged: onChanged,
				activeColor: AppTheme.primaryColor,
			),
		);
	}

		void _saveProfile() async {
			if (!_formKey.currentState!.validate()) return;

			final authProvider = Provider.of<AuthProvider>(context, listen: false);
			final current = authProvider.currentUser;
			if (current == null) return;

			final updatedUser = current.copyWith(
				name: _nameController.text.trim(),
				email: _emailController.text.trim(),
				phone: _phoneController.text.trim(),
			);

			final success = await _userProfileViewModel.updateProfile(updatedUser);
			if (success && mounted) {
				// Sync in-memory auth provider user so UI reflects changes
				authProvider.setCurrentUser(updatedUser);
				ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully!')));
				Navigator.of(context).pop();
			} else {
				if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update profile')));
			}
		}

	void _changePhoto() async {
		final source = await showDialog<ImageSource>(
			context: context,
			builder: (context) => AlertDialog(
				title: const Text('Select Image Source'),
				content: Column(
					mainAxisSize: MainAxisSize.min,
					children: [
						ListTile(
							leading: const Icon(Icons.camera),
							title: const Text('Camera'),
							onTap: () => Navigator.of(context).pop(ImageSource.camera),
						),
						ListTile(
							leading: const Icon(Icons.photo_library),
							title: const Text('Gallery'),
							onTap: () => Navigator.of(context).pop(ImageSource.gallery),
						),
					],
				),
			),
		);

		if (source != null) {
			try {
				final picked = await _imagePicker.pickImage(source: source);
				if (picked != null) {
					final imageUrl = await _cloudinaryService.uploadXFile(picked);
					if (imageUrl != null) {
						final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
						if (user != null) {
							final updatedUser = user.copyWith(profileImage: imageUrl);
							final success = await _userProfileViewModel.updateProfile(updatedUser);
							if (success && mounted) {
								// Update auth provider in-memory user so profile screen refreshes
								final authProvider = Provider.of<AuthProvider>(context, listen: false);
								authProvider.setCurrentUser(updatedUser);
								ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile photo updated')));
								Navigator.of(context).pop();
							}
						}
					} else {
						if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to upload photo')));
					}
				}
			} catch (e) {
				if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
			}
		}
	}
}