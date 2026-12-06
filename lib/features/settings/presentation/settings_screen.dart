import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _currency = 'INR - Indian Rupee';
  String _monthFormat = 'MMMM yyyy';
  final _categories = <String>{
    'Home',
    'Food & drinks',
    'Subscriptions',
    'Transport',
  };

  void _notice(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2F205A)),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Settings & privacy',
          style: TextStyle(
            color: Color(0xFF2F205A),
            fontSize: 23,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _sectionTitle('Preferences'),
          _dropdownTile(
            label: 'Currency',
            value: _currency,
            items: const [
              'INR - Indian Rupee',
              'USD - US Dollar',
              'EUR - Euro',
            ],
            onChanged: (value) => setState(() => _currency = value!),
          ),
          _dropdownTile(
            label: 'Preferred month format',
            value: _monthFormat,
            items: const ['MMMM yyyy', 'MMM yyyy', 'MM / yyyy'],
            onChanged: (value) => setState(() => _monthFormat = value!),
          ),
          const SizedBox(height: 8),
          _sectionTitle('Categories'),
          _settingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Show these categories in your summaries',
                  style: TextStyle(color: Color(0xFF5F5269), fontSize: 13),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'Home',
                    'Food & drinks',
                    'Subscriptions',
                    'Transport',
                    'Shopping',
                    'Bills',
                  ].map(_categoryChip).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle('Security & privacy'),
          _settingsCard(
            child: Column(
              children: [
                _actionRow(
                  Icons.lock_outline_rounded,
                  'App lock',
                  'Fingerprint or passcode protection',
                  trailing: Switch(
                    value: false,
                    onChanged: null,
                    activeThumbColor: const Color(0xFF8D6ADB),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE9E0EE)),
                _actionRow(
                  Icons.privacy_tip_outlined,
                  'Privacy information',
                  'How SpendLens handles your data',
                  onTap: () => _showPrivacyInfo(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle('Your data'),
          _settingsCard(
            child: Column(
              children: [
                _actionRow(
                  Icons.ios_share_rounded,
                  'Export your data',
                  'Available when export is enabled',
                  onTap: () =>
                      _notice('Export will be available in a future update.'),
                ),
                const Divider(height: 1, color: Color(0xFFE9E0EE)),
                _actionRow(
                  Icons.delete_outline_rounded,
                  'Delete all data',
                  'Permanently remove imported transactions',
                  destructive: true,
                  onTap: () => _notice(
                    'Data deletion will be enabled once the recovery flow is ready.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Center(
            child: Text(
              'SpendLens · Your data stays yours',
              style: TextStyle(color: Color(0xFF988CA4), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      title,
      style: const TextStyle(
        color: Color(0xFF3B275A),
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _dropdownTile({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: _settingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF8A7C98), fontSize: 12),
          ),
          const SizedBox(height: 3),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF6C4CA5),
              ),
              style: const TextStyle(
                color: Color(0xFF2D2238),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              items: items
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _categoryChip(String label) => FilterChip(
    label: Text(label),
    selected: _categories.contains(label),
    onSelected: (selected) => setState(
      () => selected ? _categories.add(label) : _categories.remove(label),
    ),
    selectedColor: const Color(0xFFE6D9FC),
    checkmarkColor: const Color(0xFF7044C0),
    labelStyle: const TextStyle(
      color: Color(0xFF4E3B68),
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
    side: const BorderSide(color: Color(0xFFE2D5F2)),
    backgroundColor: Colors.white,
  );

  Widget _settingsCard({required Widget child}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFEEE5F2)),
    ),
    child: child,
  );

  Widget _defaultTrailing(bool hasTap) => hasTap
      ? const Icon(Icons.chevron_right_rounded, color: Color(0xFF9B8CA8))
      : const Icon(
          Icons.lock_outline_rounded,
          color: Color(0xFFB9AFC1),
          size: 18,
        );

  Widget _actionRow(
    IconData icon,
    String title,
    String subtitle, {
    Widget? trailing,
    VoidCallback? onTap,
    bool destructive = false,
  }) => ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: onTap,
    leading: Icon(
      icon,
      color: destructive ? const Color(0xFFD85555) : const Color(0xFF7952B5),
      size: 23,
    ),
    title: Text(
      title,
      style: TextStyle(
        color: destructive ? const Color(0xFFD85555) : const Color(0xFF2D2238),
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(color: Color(0xFF998DA3), fontSize: 12),
    ),
    trailing: trailing ?? _defaultTrailing(onTap != null),
  );

  void _showPrivacyInfo() => showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Icon(
              Icons.drag_handle_rounded,
              color: Color(0xFFB9ACBF),
              size: 30,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Privacy information',
            style: TextStyle(
              color: Color(0xFF2F205A),
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'SpendLens is designed to process your financial data locally on your device. Imported statements are used to create your transactions, categories and insights. Cloud backup and AI explanations are not active in this milestone.',
            style: TextStyle(
              color: Color(0xFF71647C),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    ),
  );
}
