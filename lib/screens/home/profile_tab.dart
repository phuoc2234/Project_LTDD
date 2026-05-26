import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/profile_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/profile_api_service.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static const Color _primaryColor = Color(0xFF00CEA6);

  final ProfileApiService _profileApiService = ProfileApiService();
  final ImagePicker _imagePicker = ImagePicker();
  Future<ProfileModel>? _profileFuture;
  String? _currentProfileEmail;
  bool _isSubmitting = false;
  bool _isUpdatingNotification = false;

  final List<_SettingItem> _settingItems = const [
    _SettingItem(label: 'Languages', icon: Icons.language_outlined),
    _SettingItem(label: 'Payment', icon: Icons.credit_card_outlined),
    _SettingItem(label: 'Privacy & Policies', icon: Icons.lock_outline),
    _SettingItem(label: 'Feedback', icon: Icons.mail_outline),
    _SettingItem(label: 'Usage', icon: Icons.insert_chart_outlined),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProvider = context.read<AuthProvider>();
    final nextEmail = (authProvider.userProfile?.email ?? authProvider.firebaseUser?.email ?? "")
        .trim()
        .toLowerCase();
    if (nextEmail.isNotEmpty && nextEmail != _currentProfileEmail) {
      _currentProfileEmail = nextEmail;
      _profileFuture = _profileApiService.fetchProfile(nextEmail);
    }
  }

  Future<void> _reloadProfile() async {
    final email = _currentProfileEmail;
    if (email == null || email.isEmpty) return;
    setState(() {
      _profileFuture = _profileApiService.fetchProfile(email);
    });
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : _primaryColor,
      ),
    );
  }

  Future<void> _runProfileAction(
    Future<ProfileModel> Function() action, {
    required String successMessage,
    required String errorMessage,
  }) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
    });
    try {
      final updatedProfile = await action();
      if (!mounted) return;
      setState(() {
        _currentProfileEmail = updatedProfile.email.trim().toLowerCase();
        _profileFuture = Future.value(updatedProfile);
      });
      _showMessage(successMessage);
    } catch (error) {
      final detail = error.toString().replaceFirst('Exception: ', '');
      _showMessage('$errorMessage\n$detail', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  bool _isLinkOrDataImage(String source) {
    final normalized = source.trim().toLowerCase();
    return normalized.startsWith('http://') ||
        normalized.startsWith('https://') ||
        normalized.startsWith('data:image/');
  }

  Widget _buildImageWidget({
    required String source,
    required BoxFit fit,
    double? width,
    double? height,
    Widget? fallback,
  }) {
    if (_isLinkOrDataImage(source)) {
      return Image.network(
        source,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) =>
            fallback ??
            Container(
              width: width,
              height: height,
              color: const Color(0xFFC4C4C4),
            ),
      );
    }
    return Image.asset(
      source,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, __, ___) =>
          fallback ??
          Container(
            width: width,
            height: height,
            color: const Color(0xFFC4C4C4),
          ),
    );
  }

  String _guessMimeType(String fileName) {
    final normalized = fileName.toLowerCase();
    if (normalized.endsWith('.png')) return 'image/png';
    if (normalized.endsWith('.webp')) return 'image/webp';
    if (normalized.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  Future<String?> _pickImageAsDataUrl() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    final mimeType = _guessMimeType(picked.name);
    return 'data:$mimeType;base64,${base64Encode(bytes)}';
  }

  Future<void> _pickImageIntoController(TextEditingController controller) async {
    final dataUrl = await _pickImageAsDataUrl();
    if (dataUrl == null) return;
    controller.text = dataUrl;
  }

  Future<void> _openEditProfileDialog(ProfileModel profile) async {
    final fullNameController = TextEditingController(text: profile.fullName);
    final emailController = TextEditingController(text: profile.email);
    final roleController = TextEditingController(text: profile.role);
    final avatarController = TextEditingController(text: profile.avatarUrl);
    final coverController = TextEditingController(text: profile.coverUrl);

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cap nhat Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: fullNameController,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  controller: roleController,
                  decoration: const InputDecoration(labelText: 'Role'),
                ),
                TextField(
                  controller: avatarController,
                  decoration: const InputDecoration(
                    labelText: 'Avatar image url/data',
                    hintText: 'https://... or data:image/... ',
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImageIntoController(avatarController),
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Tai avatar tu may'),
                  ),
                ),
                TextField(
                  controller: coverController,
                  decoration: const InputDecoration(
                    labelText: 'Cover image url/data',
                    hintText: 'https://... or data:image/... ',
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImageIntoController(coverController),
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Tai cover tu may'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Huy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Luu'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true) return;
    await _runProfileAction(
      () => _profileApiService.updateProfile(
        email: profile.email,
        fullName: fullNameController.text.trim(),
        nextEmail: emailController.text.trim(),
        role: roleController.text.trim(),
        avatarUrl: avatarController.text.trim(),
        coverUrl: coverController.text.trim(),
      ),
      successMessage: 'Da cap nhat profile.',
      errorMessage: 'Khong cap nhat duoc profile.',
    );
  }

  Future<void> _toggleNotification(ProfileModel profile) async {
    if (_isUpdatingNotification) return;
    setState(() {
      _isUpdatingNotification = true;
    });
    try {
      final updated = await _profileApiService.updateProfile(
        email: profile.email,
        notificationsEnabled: !profile.notificationsEnabled,
      );
      if (!mounted) return;
      setState(() {
        _profileFuture = Future.value(updated);
      });
    } catch (error) {
      final detail = error.toString().replaceFirst('Exception: ', '');
      _showMessage('Khong cap nhat duoc notifications.\n$detail', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingNotification = false;
        });
      }
    }
  }

  Future<void> _likeJourney(ProfileJourneyModel journey) async {
    final email = _currentProfileEmail;
    if (email == null || email.isEmpty) return;
    await _runProfileAction(
      () => _profileApiService.likeJourney(email, journey.id, delta: 1),
      successMessage: 'Da cap nhat like.',
      errorMessage: 'Khong cap nhat duoc like.',
    );
  }

  Future<void> _openAddPhotoDialog() async {
    final imageUrlController = TextEditingController();
    final shouldAdd = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Them Photo'),
          content: TextField(
            controller: imageUrlController,
            decoration: const InputDecoration(
              labelText: 'Image url/data',
              hintText: 'https://... or data:image/... ',
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () => _pickImageIntoController(imageUrlController),
              icon: const Icon(Icons.upload_file),
              label: const Text('Tai tu may'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Huy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Them'),
            ),
          ],
        );
      },
    );
    if (shouldAdd != true || imageUrlController.text.trim().isEmpty) return;
    final email = _currentProfileEmail;
    if (email == null || email.isEmpty) return;
    await _runProfileAction(
      () => _profileApiService.addPhoto(email, imageUrlController.text.trim()),
      successMessage: 'Da them photo.',
      errorMessage: 'Khong them duoc photo.',
    );
  }

  Future<void> _openAddJourneyDialog() async {
    final titleController = TextEditingController();
    final locationController = TextEditingController();
    final dateController = TextEditingController();
    final imageUrlController = TextEditingController();

    final shouldAdd = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Them Journey'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                TextField(
                  controller: dateController,
                  decoration: const InputDecoration(labelText: 'Date'),
                ),
                TextField(
                  controller: imageUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Image url/data',
                    hintText: 'https://... or data:image/... ',
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImageIntoController(imageUrlController),
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Tai anh tu may'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Huy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Them'),
            ),
          ],
        );
      },
    );
    if (shouldAdd != true) return;
    if (titleController.text.trim().isEmpty ||
        locationController.text.trim().isEmpty ||
        dateController.text.trim().isEmpty ||
        imageUrlController.text.trim().isEmpty) {
      _showMessage('Vui long nhap day du thong tin.', isError: true);
      return;
    }
    final email = _currentProfileEmail;
    if (email == null || email.isEmpty) return;
    await _runProfileAction(
      () => _profileApiService.addJourney(
        email: email,
        title: titleController.text.trim(),
        location: locationController.text.trim(),
        date: dateController.text.trim(),
        imageUrl: imageUrlController.text.trim(),
      ),
      successMessage: 'Da them journey.',
      errorMessage: 'Khong them duoc journey.',
    );
  }

  Future<void> _deletePhoto(String photoId) async {
    final email = _currentProfileEmail;
    if (email == null || email.isEmpty) return;
    await _runProfileAction(
      () => _profileApiService.deletePhoto(email, photoId),
      successMessage: 'Da xoa photo.',
      errorMessage: 'Khong xoa duoc photo.',
    );
  }

  Future<void> _deleteJourney(String journeyId) async {
    final email = _currentProfileEmail;
    if (email == null || email.isEmpty) return;
    await _runProfileAction(
      () => _profileApiService.deleteJourney(email, journeyId),
      successMessage: 'Da xoa journey.',
      errorMessage: 'Khong xoa duoc journey.',
    );
  }

  Future<void> _confirmDelete({
    required String title,
    required Future<void> Function() onDelete,
  }) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xac nhan'),
        content: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Huy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xoa'),
          ),
        ],
      ),
    );
    if (accepted == true) {
      await onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profileFuture = _profileFuture;
    if (profileFuture == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return FutureBuilder<ProfileModel>(
      future: profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Khong tai duoc profile'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _reloadProfile,
                  child: const Text('Thu lai'),
                ),
              ],
            ),
          );
        }

        final profile = snapshot.data!;
        return RefreshIndicator(
          onRefresh: _reloadProfile,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopHeader(profile),
                const SizedBox(height: 20),
                _buildSectionHeader(
                  title: 'My Photos',
                  onAdd: _openAddPhotoDialog,
                ),
                const SizedBox(height: 12),
                _buildPhotoGrid(profile.photos),
                const SizedBox(height: 22),
                _buildSectionHeader(
                  title: 'My Journeys',
                  onAdd: _openAddJourneyDialog,
                ),
                const SizedBox(height: 12),
                ...profile.journeys.map(_buildJourneyCard),
                const SizedBox(height: 14),
                _buildSettingsBlock(
                  authProvider: authProvider,
                  profile: profile,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopHeader(ProfileModel profile) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          height: 236,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildImageWidget(
                source: profile.coverUrl,
                fit: BoxFit.cover,
              ),
              Container(color: Colors.black.withValues(alpha: 0.12)),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: 112,
          child: Container(
            height: 94,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: _primaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: ClipOval(
                    child: _buildImageWidget(
                      source: profile.avatarUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.role,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        profile.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: _isSubmitting ? null : () => _openEditProfileDialog(profile),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  child: const Text(
                    'EDIT PROFILE',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onAdd,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Color(0xFF121212),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _isSubmitting ? null : onAdd,
            icon: const Icon(Icons.add_circle_outline, color: _primaryColor),
            tooltip: 'Them',
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoGrid(List<ProfilePhotoModel> photos) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 3,
        runSpacing: 3,
        children: photos
            .take(6)
            .map(
              (photo) => SizedBox(
                width: 110,
                height: 110,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: _buildImageWidget(
                          source: photo.imageUrl,
                          width: 110,
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 4,
                      top: 4,
                      child: GestureDetector(
                        onTap: _isSubmitting
                            ? null
                            : () => _confirmDelete(
                                  title: 'Ban co chac chan muon xoa photo nay?',
                                  onDelete: () => _deletePhoto(photo.id),
                                ),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xCC000000),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildJourneyCard(ProfileJourneyModel journey) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            child: _buildImageWidget(
              source: journey.imageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: 178,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        journey.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF121212),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isSubmitting ? null : () => _likeJourney(journey),
                      icon: const Icon(
                        Icons.favorite,
                        color: _primaryColor,
                      ),
                    ),
                    IconButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => _confirmDelete(
                                title: 'Ban co chac chan muon xoa journey nay?',
                                onDelete: () => _deleteJourney(journey.id),
                              ),
                      icon: const Icon(
                        Icons.more_horiz,
                        color: Color(0xFF999999),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.location_pin, size: 16, color: _primaryColor),
                    const SizedBox(width: 4),
                    Text(
                      journey.location,
                      style: const TextStyle(
                        color: _primaryColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      journey.date,
                      style: const TextStyle(color: Color(0xFF777777), fontSize: 14),
                    ),
                    const Spacer(),
                    Text(
                      '${journey.likes} Likes',
                      style: const TextStyle(color: Color(0xFF777777), fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsBlock({
    required AuthProvider authProvider,
    required ProfileModel profile,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            ListTile(
              dense: true,
              leading: const Icon(Icons.notifications_outlined, color: Color(0xFF121212)),
              title: const Text('Notifications'),
              trailing: Switch(
                value: profile.notificationsEnabled,
                activeThumbColor: _primaryColor,
                onChanged: _isUpdatingNotification ? null : (_) => _toggleNotification(profile),
              ),
            ),
            ..._settingItems.map((item) {
              return Column(
                children: [
                  const Divider(height: 1, color: Color(0xFFE8E8E8)),
                  ListTile(
                    dense: true,
                    leading: Icon(item.icon, color: const Color(0xFF121212)),
                    title: Text(item.label),
                    trailing: const Icon(Icons.chevron_right, color: Color(0xFFAFAFAF)),
                    onTap: () {},
                  ),
                ],
              );
            }),
            const Divider(height: 1, color: Color(0xFFE8E8E8)),
            ListTile(
              dense: true,
              leading: const Icon(Icons.logout, color: Color(0xFF777777)),
              title: const Text(
                'Sign out',
                style: TextStyle(color: Color(0xFF777777)),
              ),
              onTap: () async {
                await authProvider.signOut();
                if (!mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingItem {
  final String label;
  final IconData icon;

  const _SettingItem({
    required this.label,
    required this.icon,
  });
}
