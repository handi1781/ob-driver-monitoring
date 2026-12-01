
import 'package:flutter/material.dart';

import '../services/activity_approval_service.dart';
import '../services/api_config.dart';

class ActivityApprovalPage extends StatefulWidget {
  const ActivityApprovalPage({super.key});

  @override
  State<ActivityApprovalPage> createState() =>
      _ActivityApprovalPageState();
}

class _ActivityApprovalPageState
    extends State<ActivityApprovalPage> {
  static const Color primaryColor = Color(0xFF08745C);
  static const Color darkColor = Color(0xFF173B45);
  static const Color backgroundColor = Color(0xFFF4F7F8);

  bool _isLoading = true;
  String? _errorMessage;
  String _employeeType = 'ALL';

  List<dynamic> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result =
          await ActivityApprovalService.getPendingActivities(
        employeeType: _employeeType,
      );

      if (!mounted) return;

      setState(() {
        _activities = result['data'] as List<dynamic>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    return '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.year}';
  }

  String _formatTime(dynamic value) {
    if (value == null) return '-';

    final text = value.toString();
    if (text.length >= 16) {
      return text.substring(11, 16);
    }

    return text;
  }

  String _formatDuration(dynamic value) {
    final minutes = int.tryParse(value.toString()) ?? 0;
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (hours > 0) {
      return '$hours jam $remainingMinutes menit';
    }

    return '$remainingMinutes menit';
  }

  Future<void> _showDetail(int submissionId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    Map<String, dynamic>? detail;

    try {
      detail = await ActivityApprovalService.getActivityDetail(
        submissionId,
      );
    } catch (e) {
      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
      return;
    }

    if (!mounted) return;

    Navigator.pop(context);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _buildDetailSheet(detail!),
    );
  }

  Widget _buildDetailSheet(Map<String, dynamic> detail) {
    final photos = detail['photos'] is List
        ? detail['photos'] as List<dynamic>
        : <dynamic>[];

    final status = detail['status']?.toString() ?? '-';

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(22),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Detail Aktivitas',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _detailItem(
                  'Nama Karyawan',
                  detail['employee_name'],
                ),
                _detailItem(
                  'Kode Karyawan',
                  detail['employee_code'],
                ),
                _detailItem(
                  'Jenis Karyawan',
                  detail['employee_type'],
                ),
                _detailItem(
                  'Kategori',
                  detail['category_name'],
                ),
                _detailItem(
                  'Jobdesk',
                  detail['jobdesk_name'],
                ),
                _detailItem(
                  'Tanggal Aktivitas',
                  _formatDate(detail['activity_date']),
                ),
                _detailItem(
                  'Waktu Mulai',
                  _formatTime(detail['start_at']),
                ),
                _detailItem(
                  'Waktu Selesai',
                  _formatTime(detail['end_at']),
                ),
                _detailItem(
                  'Durasi Reguler',
                  _formatDuration(detail['regular_minutes']),
                ),
                _detailItem(
                  'Durasi Lembur',
                  _formatDuration(detail['overtime_minutes']),
                ),
                _detailItem(
                  'Deskripsi',
                  detail['description'] ?? '-',
                ),
                _detailItem(
                  'Status',
                  status,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Foto Bukti Aktivitas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 12),
                if (photos.isEmpty)
                  const Text('Tidak ada foto.')
                else
                  ...photos.map((photo) {
                    final filePath =
                        photo['file_path']?.toString() ?? '';

                    final imageUrl =
                        '${ApiConfig.baseUrl}/'
                        '${filePath.replaceFirst(RegExp(r'^/'), '')}';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          loadingBuilder:
                              (context, child, progress) {
                            if (progress == null) return child;

                            return const SizedBox(
                              height: 180,
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stack) {
                            return Container(
                              height: 150,
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: Text(
                                  'Foto tidak dapat dimuat.',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 20),
                if (status == 'SUBMITTED')
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _rejectActivity(
                              int.parse(
                                detail['submission_id'].toString(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.close),
                          label: const Text('Tolak'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _approveActivity(
                              int.parse(
                                detail['submission_id'].toString(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Setujui'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                        ),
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

  Widget _detailItem(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value?.toString() ?? '-',
              style: const TextStyle(
                color: darkColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _approveActivity(int submissionId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Setujui Aktivitas?'),
        content: const Text(
          'Apakah Anda yakin ingin menyetujui aktivitas ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Setujui'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final result =
          await ActivityApprovalService.approveActivity(
        submissionId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Aktivitas berhasil disetujui.',
          ),
          backgroundColor: primaryColor,
        ),
      );

      await _loadActivities();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _rejectActivity(int submissionId) async {
    final controller = TextEditingController();

    final remarks = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak Aktivitas'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Alasan Penolakan',
            hintText: 'Tuliskan alasan penolakan...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = controller.text.trim();

              if (value.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Alasan penolakan wajib diisi.',
                    ),
                  ),
                );
                return;
              }

              Navigator.pop(context, value);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tolak Aktivitas'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (remarks == null || !mounted) return;

    try {
      final result =
          await ActivityApprovalService.rejectActivity(
        submissionId: submissionId,
        remarks: remarks,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Aktivitas berhasil ditolak.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      await _loadActivities();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildActivityCard(Map<String, dynamic> activity) {
    final submissionId =
        int.tryParse(activity['submission_id'].toString()) ?? 0;

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: submissionId > 0
            ? () => _showDetail(submissionId)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      activity['employee_name']?.toString() ?? '-',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'MENUNGGU',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${activity['employee_type'] ?? '-'}'
                ' • ${activity['employee_code'] ?? '-'}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const Divider(height: 22),
              _cardInfo(
                Icons.work_outline,
                activity['jobdesk_name']?.toString() ?? '-',
              ),
              _cardInfo(
                Icons.calendar_today_outlined,
                _formatDate(activity['activity_date']),
              ),
              _cardInfo(
                Icons.access_time,
                '${_formatTime(activity['start_at'])} - '
                '${_formatTime(activity['end_at'])}',
              ),
              _cardInfo(
                Icons.photo_library_outlined,
                '${activity['photo_count'] ?? 0} foto bukti',
              ),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Lihat Detail  →',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardInfo(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: primaryColor,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: darkColor,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Persetujuan Aktivitas',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadActivities,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter Jenis Karyawan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _filterButton('ALL', 'Semua'),
                    const SizedBox(width: 8),
                    _filterButton('OB', 'OB'),
                    const SizedBox(width: 8),
                    _filterButton('DRIVER', 'Driver'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _filterButton(String value, String label) {
    final selected = _employeeType == value;

    return Expanded(
      child: OutlinedButton(
        onPressed: () {
          if (_employeeType == value) return;

          setState(() {
            _employeeType = value;
          });

          _loadActivities();
        },
        style: OutlinedButton.styleFrom(
          backgroundColor:
              selected ? primaryColor : Colors.white,
          foregroundColor:
              selected ? Colors.white : primaryColor,
          side: const BorderSide(color: primaryColor),
          padding: const EdgeInsets.symmetric(vertical: 11),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryColor,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 45,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: _loadActivities,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_activities.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadActivities,
        child: ListView(
          children: const [
            SizedBox(height: 110),
            Icon(
              Icons.task_alt,
              size: 65,
              color: Colors.grey,
            ),
            SizedBox(height: 15),
            Center(
              child: Text(
                'Tidak ada aktivitas yang menunggu persetujuan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadActivities,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _activities.length,
        itemBuilder: (context, index) {
          final activity = Map<String, dynamic>.from(
            _activities[index] as Map,
          );

          return _buildActivityCard(activity);
        },
      ),
    );
  }
}
