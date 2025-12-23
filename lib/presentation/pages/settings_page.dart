import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_language_scanner/core/constants.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _darkMode = false;
  bool _notifications = true;
  bool _autoSave = true;
  bool _soundEffects = true;
  bool _vibration = true;
  double _speechRate = 0.4;
  double _speechVolume = 1.0;
  String _selectedLanguage = 'id-ID';
  String _selectedTheme = 'system';

  final List<Map<String, dynamic>> _languages = [
    {'code': 'id-ID', 'name': 'Bahasa Indonesia'},
    {'code': 'en-US', 'name': 'English (US)'},
    {'code': 'en-GB', 'name': 'English (UK)'},
    {'code': 'es-ES', 'name': 'Español'},
  ];

  final List<Map<String, dynamic>> _themes = [
    {'value': 'system', 'label': 'Ikuti Sistem'},
    {'value': 'light', 'label': 'Terang'},
    {'value': 'dark', 'label': 'Gelap'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Section
            _buildProfileSection(),
            const SizedBox(height: AppConstants.spacingXL),

            // App Settings
            _buildSettingsSection(
              'Pengaturan Aplikasi',
              Icons.settings_rounded,
              AppConstants.primaryColor,
              [
                _buildSettingSwitch(
                  'Mode Gelap',
                  'Aktifkan tema gelap',
                  _darkMode,
                      (value) => setState(() => _darkMode = value),
                  Icons.dark_mode_rounded,
                ),
                _buildSettingDropdown(
                  'Tema',
                  'Pilih tema aplikasi',
                  _selectedTheme,
                  _themes,
                      (value) => setState(() => _selectedTheme = value),
                  Icons.palette_rounded,
                ),
                _buildSettingDropdown(
                  'Bahasa',
                  'Pilih bahasa aplikasi',
                  _selectedLanguage,
                  _languages,
                      (value) => setState(() => _selectedLanguage = value),
                  Icons.language_rounded,
                ),
                _buildSettingSwitch(
                  'Notifikasi',
                  'Terima notifikasi',
                  _notifications,
                      (value) => setState(() => _notifications = value),
                  Icons.notifications_rounded,
                ),
                _buildSettingSwitch(
                  'Simpan Otomatis',
                  'Simpan riwayat otomatis',
                  _autoSave,
                      (value) => setState(() => _autoSave = value),
                  Icons.save_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingXL),

            // Speech Settings
            _buildSettingsSection(
              'Pengaturan Suara',
              Icons.volume_up_rounded,
              AppConstants.secondaryColor,
              [
                _buildSettingSlider(
                  'Kecepatan Bicara',
                  'Atur kecepatan text-to-speech',
                  _speechRate,
                      (value) => setState(() => _speechRate = value),
                  0.1,
                  1.0,
                  Icons.speed_rounded,
                ),
                _buildSettingSlider(
                  'Volume Suara',
                  'Atur volume output suara',
                  _speechVolume,
                      (value) => setState(() => _speechVolume = value),
                  0.0,
                  1.0,
                  Icons.volume_up_rounded,
                ),
                _buildSettingSwitch(
                  'Efek Suara',
                  'Aktifkan efek suara',
                  _soundEffects,
                      (value) => setState(() => _soundEffects = value),
                  Icons.music_note_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingXL),

            // Other Settings
            _buildSettingsSection(
              'Lainnya',
              Icons.more_horiz_rounded,
              const Color(0xFF8B5CF6),
              [
                _buildSettingSwitch(
                  'Getar',
                  'Aktifkan getaran',
                  _vibration,
                      (value) => setState(() => _vibration = value),
                  Icons.vibration_rounded,
                ),
                _buildSettingButton(
                  'Bersihkan Cache',
                  'Hapus file sementara',
                      () => _clearCache(),
                  Icons.cleaning_services_rounded,
                ),
                _buildSettingButton(
                  'Ekspor Data',
                  'Backup semua data',
                      () => _exportData(),
                  Icons.backup_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingXL),

            // About Section
            _buildAboutSection(),
            const SizedBox(height: AppConstants.spacingXL),

            // Action Buttons
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
        boxShadow: AppConstants.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppConstants.primaryColor.withOpacity(0.1),
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 32,
              color: AppConstants.primaryColor,
            ),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengguna SignAI',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppConstants.spacingXS),
                Text(
                  'user@signai.com',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppConstants.textSecondary,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingS),
                TextButton(
                  onPressed: () {
                    // Navigate to profile page
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Edit Profil'),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // Logout
              _showLogoutDialog();
            },
            icon: const Icon(Icons.logout_rounded),
            color: AppConstants.errorColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(
      String title,
      IconData icon,
      Color color,
      List<Widget> children,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingS),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppConstants.spacingS),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingM),
        ...children,
      ],
    );
  }

  Widget _buildSettingSwitch(
      String title,
      String subtitle,
      bool value,
      ValueChanged<bool> onChanged,
      IconData icon,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            decoration: BoxDecoration(
              color: AppConstants.backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20),
          ),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppConstants.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingDropdown(
      String title,
      String subtitle,
      String value,
      List<Map<String, dynamic>> options,
      ValueChanged<String> onChanged,
      IconData icon,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            decoration: BoxDecoration(
              color: AppConstants.backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20),
          ),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: value,
            onChanged: (newValue) => onChanged(newValue!),
            items: options.map((option) {
              return DropdownMenuItem<String>(
                value: option['value'] ?? option['code'],
                child: Text(option['label'] ?? option['name']),
              );
            }).toList(),
            underline: Container(),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingSlider(
      String title,
      String subtitle,
      double value,
      ValueChanged<double> onChanged,
      double min,
      double max,
      IconData icon,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: AppConstants.backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(value * 100).toInt()}%',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppConstants.primaryColor,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
            activeColor: AppConstants.primaryColor,
            inactiveColor: AppConstants.backgroundColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingButton(
      String title,
      String subtitle,
      VoidCallback onPressed,
      IconData icon,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingM),
              decoration: BoxDecoration(
                color: AppConstants.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppConstants.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
        boxShadow: AppConstants.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang Aplikasi',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.spacingM),
          _buildAboutItem(
            'Versi',
            '1.0.0 (Build 1001)',
            Icons.info_rounded,
          ),
          _buildAboutItem(
            'Pengembang',
            'SignAI Team',
            Icons.code_rounded,
          ),
          _buildAboutItem(
            'Kebijakan Privasi',
            'Baca kebijakan privasi kami',
            Icons.privacy_tip_rounded,
          ),
          _buildAboutItem(
            'Syarat & Ketentuan',
            'Baca syarat penggunaan',
            Icons.description_rounded,
          ),
          TextButton(
            onPressed: () {
              // Show licenses
            },
            child: const Text('Lisensi'),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutItem(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppConstants.textSecondary),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton(
          onPressed: _saveSettings,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            backgroundColor: AppConstants.primaryColor,
          ),
          child: const Text(
            'Simpan Pengaturan',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        OutlinedButton(
          onPressed: _resetSettings,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            side: const BorderSide(color: AppConstants.errorColor),
          ),
          child: const Text(
            'Reset ke Default',
            style: TextStyle(color: AppConstants.errorColor),
          ),
        ),
      ],
    );
  }

  void _saveSettings() {
    // Implement save settings logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Pengaturan berhasil disimpan'),
        backgroundColor: AppConstants.successColor,
      ),
    );
  }

  void _resetSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Pengaturan'),
        content: const Text('Apakah Anda yakin ingin mengembalikan semua pengaturan ke nilai default?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _darkMode = false;
                _notifications = true;
                _autoSave = true;
                _soundEffects = true;
                _vibration = true;
                _speechRate = 0.4;
                _speechVolume = 1.0;
                _selectedLanguage = 'id-ID';
                _selectedTheme = 'system';
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pengaturan telah direset')),
              );
            },
            child: const Text(
              'Reset',
              style: TextStyle(color: AppConstants.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  void _clearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bersihkan Cache'),
        content: const Text('Apakah Anda yakin ingin membersihkan semua file cache?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              // Implement clear cache logic
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache berhasil dibersihkan')),
              );
            },
            child: const Text('Bersihkan'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    // Implement export data logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Data berhasil diekspor'),
        backgroundColor: AppConstants.successColor,
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              // Implement logout logic
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/home',
                    (route) => false,
              );
            },
            child: const Text(
              'Keluar',
              style: TextStyle(color: AppConstants.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}