import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class ImportStatementScreen extends StatefulWidget {
  const ImportStatementScreen({super.key});

  @override
  State<ImportStatementScreen> createState() => _ImportStatementScreenState();
}

class _ImportStatementScreenState extends State<ImportStatementScreen> {
  String? _selectedFile;
  bool _selecting = false;

  Future<void> _chooseFile() async {
    setState(() => _selecting = true);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xls', 'xlsx'],
      );
      if (!mounted) return;
      if (result.isNotEmpty) {
        setState(() => _selectedFile = result.single.name);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'File selected. Parsing will be added in Milestone 2.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _selecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2F205A)),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Import statement',
          style: TextStyle(
            color: Color(0xFF2F205A),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 176,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE2D7FF), Color(0xFFF6E9FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 92,
                      height: 122,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .8),
                        borderRadius: BorderRadius.circular(11),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF693CC2)
                                .withValues(alpha: .18),
                            blurRadius: 20,
                            offset: const Offset(6, 9),
                          ),
                        ],
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(17),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.receipt_long_rounded,
                              color: Color(0xFF9B68E5),
                              size: 28,
                            ),
                            SizedBox(height: 12),
                            _Line(width: 55),
                            SizedBox(height: 8),
                            _Line(width: 42),
                            SizedBox(height: 8),
                            _Line(width: 27),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Find out what’s in your report',
                style: TextStyle(
                  color: Color(0xFF2B1E59),
                  fontSize: 32,
                  height: 1.08,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.8,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Upload your transaction history to understand your spending patterns and see your financial year in review.',
                style: TextStyle(
                  color: Color(0xFF70668B),
                  fontSize: 16,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Supported formats',
                style: TextStyle(
                  color: Color(0xFF332650),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _formatChip('CSV'),
                  _formatChip('XLS'),
                  _formatChip('XLSX'),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .78),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE6DDF7)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What happens next?',
                      style: TextStyle(
                        color: Color(0xFF332650),
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 10),
                    _Step(
                      icon: Icons.upload_file_rounded,
                      text: 'Choose a statement file from your device.',
                    ),
                    _Step(
                      icon: Icons.tune_rounded,
                      text: 'We identify dates, merchants, amounts and categories.',
                    ),
                    _Step(
                      icon: Icons.insights_rounded,
                      text:
                          'Your dashboard updates with your spending patterns.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (_selectedFile != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE5FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        color: Color(0xFF7041C8),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedFile!,
                          style: const TextStyle(
                            color: Color(0xFF382464),
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _selecting ? null : _chooseFile,
                  icon: _selecting
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.add_rounded),
                  label: Text(
                    _selectedFile == null
                        ? 'Choose a file'
                        : 'Choose another file',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9677E5),
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: const Color(0xFF3A246D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    color: Color(0xFF7B6B98),
                    size: 19,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your file stays on this device. SpendLens processes the data locally and never uploads your statement.',
                      style: TextStyle(
                        color: Color(0xFF7B6B98),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formatChip(String label) => Container(
    margin: const EdgeInsets.only(right: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFECE3FF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF6740B2),
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
    ),
  );
}

class _Line extends StatelessWidget {
  final double width;
  const _Line({required this.width});
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 5,
    decoration: BoxDecoration(
      color: const Color(0xFFD4C3F4),
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

class _Step extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Step({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        Icon(icon, color: const Color(0xFF8B61D4), size: 18),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF746889),
              fontSize: 13,
              height: 1.3,
            ),
          ),
        ),
      ],
    ),
  );
}
