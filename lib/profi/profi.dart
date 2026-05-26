import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1_fellow4u_1/models/profile_model.dart';
import 'package:flutter_application_1_fellow4u_1/providers/auth_provider.dart';
import 'package:flutter_application_1_fellow4u_1/services/profile_api_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProPage extends StatefulWidget {
  const ProPage({super.key});

  @override
  State<ProPage> createState() => _ProPageState();
}

class _ProPageState extends State<ProPage> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: ProPageContent()),
    );
  }
}

class ProPageContent extends StatefulWidget {
  const ProPageContent({super.key});

  @override
  State<ProPageContent> createState() => _ProPageContentState();
}

class _ProPageContentState extends State<ProPageContent> {
  final ProfileApiService _profileApiService = ProfileApiService();
  final ImagePicker _imagePicker = ImagePicker();
  Future<ProfileModel>? _profileFuture;
  String? _currentProfileEmail;
  bool _isUpdatingNotification = false;
  bool _isSubmitting = false;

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
      setState(() {
        _currentProfileEmail = updated.email.trim().toLowerCase();
        _profileFuture = Future.value(updated);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingNotification = false;
        });
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF00CEA6),
      ),
    );
  }

  Future<void> _runProfileAction(
    Future<ProfileModel> Function() action, {
    required String successMessage,
    String errorMessage = 'Thuc hien that bai.',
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

  Future<void> _likeJourney(ProfileJourneyModel journey) async {
    final email = _currentProfileEmail;
    if (email == null || email.isEmpty) return;
    await _runProfileAction(
      () => _profileApiService.likeJourney(email, journey.id, delta: 1),
      successMessage: 'Da cap nhat like.',
      errorMessage: 'Khong cap nhat duoc like.',
    );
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
    if (picked == null) {
      return null;
    }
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

  @override
  Widget build(BuildContext context) {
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
          child: ListView(
            children: [
              _buildHeader(profile),
              const SizedBox(height: 20),
              _buildSectionHeader(
                title: 'My Photos',
                onAdd: _openAddPhotoDialog,
              ),
              const SizedBox(height: 10),
              _buildPhotosGrid(profile.photos),
              const SizedBox(height: 20),
              _buildSectionHeader(
                title: 'My Journeys',
                onAdd: _openAddJourneyDialog,
              ),
              const SizedBox(height: 12),
              ...profile.journeys.map(
                (journey) => _buildJourneyCard(journey),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(ProfileModel profile) {
    return SizedBox(
      height: 300,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            width: double.infinity,
            height: 156,
            child: _buildImageWidget(
              source: profile.coverUrl,
              fit: BoxFit.cover,
              fallback: Container(
                color: const Color(0xFFC4C4C4),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 112,
            child: Container(
              height: 94,
              decoration: BoxDecoration(
                color: const Color(0xFF00CEA6),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Positioned(
            left: 34,
            top: 129,
            child: SizedBox(
              width: 60,
              height: 60,
              child: ClipOval(
                child: _buildImageWidget(
                  source: profile.avatarUrl,
                  fit: BoxFit.cover,
                  fallback: Container(color: const Color(0xFFC4C4C4)),
                ),
              ),
            ),
          ),
          Positioned(
            left: 110,
            top: 132,
            child: Text(
              profile.fullName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            left: 111,
            top: 164,
            child: Text(
              profile.role,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            right: 20,
            top: 143,
            child: GestureDetector(
              onTap: () => _openEditProfileDialog(profile),
              child: const _OutlineButton(label: 'EDIT PROFILE'),
            ),
          ),
          Positioned(
            top: 224,
            left: 16,
            right: 16,
            child: _buildSettingsCard(profile),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(ProfileModel profile) {
    const items = <String>[
      'Notifications',
      'Languages',
      'Payment',
      'Privacy & Policies',
      'Feedback',
      'Usage',
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isFirst = index == 0;
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            minTileHeight: 48,
            leading: const Icon(Icons.settings_outlined, size: 20),
            title: Text(
              item,
              style: const TextStyle(fontSize: 16, color: Color(0xFF121212)),
            ),
            trailing: isFirst
                ? Switch(
                    value: profile.notificationsEnabled,
                    onChanged: _isUpdatingNotification
                        ? null
                        : (_) => _toggleNotification(profile),
                    activeThumbColor: const Color(0xFF00CEA6),
                  )
                : const Icon(Icons.chevron_right, color: Color(0xFFAFAFAF)),
          );
        }),
      ),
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
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF00CEA6)),
            tooltip: 'Them',
          ),
        ],
      ),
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

  Widget _buildPhotoTile(ProfilePhotoModel photo) {
    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: _buildImageWidget(
                source: photo.imageUrl,
                fit: BoxFit.cover,
                fallback: Container(
                  color: const Color(0xFFC4C4C4),
                ),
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
    );
  }

  Widget _buildPhotosGrid(List<ProfilePhotoModel> photos) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 3,
        runSpacing: 3,
        children: photos.take(9).map(_buildPhotoTile).toList(),
      ),
    );
  }

  Widget _buildJourneyCard(ProfileJourneyModel journey) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 10,
              offset: Offset(0, 2),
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
                height: 178,
                width: double.infinity,
                fit: BoxFit.cover,
                fallback: Container(
                  height: 178,
                  color: const Color(0xFFC4C4C4),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                        onPressed: _isSubmitting
                            ? null
                            : () => _confirmDelete(
                                  title: 'Ban co chac chan muon xoa journey nay?',
                                  onDelete: () => _deleteJourney(journey.id),
                                ),
                        icon: const Icon(
                          Icons.more_horiz,
                          size: 20,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Color(0xFF00CEA6)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          journey.location,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF00CEA6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        journey.date,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF777777)),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _isSubmitting ? null : () => _likeJourney(journey),
                        icon: const Icon(
                          Icons.favorite,
                          size: 18,
                          color: Color(0xFF00CEA6),
                        ),
                      ),
                      Text(
                        '${journey.likes} Likes',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF777777)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String label;

  const _OutlineButton({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 106,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}
