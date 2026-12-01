
import 'package:flutter/material.dart';

import '../services/activity_history_service.dart';
import '../services/api_config.dart';

class ActivityHistoryPage extends StatefulWidget {
  const ActivityHistoryPage({super.key});

  @override
  State<ActivityHistoryPage> createState() =>
      _ActivityHistoryPageState();
}

class _ActivityHistoryPageState extends State<ActivityHistoryPage> {
  static const Color primaryColor = Color(0xFF08745C);

  DateTime? _selectedDate;
  String _selectedStatus = 'ALL';

  List<dynamic> _activities = [];

  bool _isLoading = true;
  bool _hasError = false;

  String _errorMessage = '';

  int _currentPage = 1;
  int _totalActivities = 0;
  int _totalPages = 1;

  final int _limit = 20;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  // =========================================================
  // LOAD DATA RIWAYAT
  // =========================================================

  Future<void> _loadActivities({
    bool showLoading = true,
  }) async {
    if (showLoading && mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final result = await ActivityHistoryService.getActivities(
        date: _selectedDate,
        status: _selectedStatus,
        page: _currentPage,
        limit: _limit,
      );

      if (!mounted) return;

      final pagination = result['pagination'];

      setState(() {
        _activities = result['data'] ?? [];

        _totalActivities =
            int.tryParse(
              pagination?['total']?.toString() ?? '0',
            ) ??
            0;

        _totalPages =
            int.tryParse(
              pagination?['total_pages']?.toString() ?? '1',
            ) ??
            1;

        if (_totalPages < 1) {
          _totalPages = 1;
        }

        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  // =========================================================
  // FILTER TANGGAL
  // =========================================================

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2020),
      lastDate: now,
      helpText: 'Pilih Tanggal Aktivitas',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _selectedDate = picked;
      _currentPage = 1;
    });

    _loadActivities();
  }

  // =========================================================
  // FILTER STATUS
  // =========================================================

  void _changeStatus(String? value) {
    if (value == null) return;

    setState(() {
      _selectedStatus = value;
      _currentPage = 1;
    });

    _loadActivities();
  }

  // =========================================================
  // RESET FILTER
  // =========================================================

  void _resetFilter() {
    setState(() {
      _selectedDate = null;
      _selectedStatus = 'ALL';
      _currentPage = 1;
    });

    _loadActivities();
  }

  // =========================================================
  // PAGINATION
  // =========================================================

  void _previousPage() {
    if (_currentPage <= 1) return;

    setState(() {
      _currentPage--;
    });

    _loadActivities();
  }

  void _nextPage() {
    if (_currentPage >= _totalPages) return;

    setState(() {
      _currentPage++;
    });

    _loadActivities();
  }

  // =========================================================
  // FORMAT TANGGAL
  // =========================================================

  String _formatDate(DateTime? date) {
    if (date == null) return 'Semua tanggal';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day/$month/$year';
  }

  // =========================================================
  // FORMAT TANGGAL DARI API
  // =========================================================

  String _formatApiDate(dynamic value) {
    if (value == null) return '-';

    final parsed = DateTime.tryParse(
      value.toString().substring(0, 10),
    );

    if (parsed == null) return value.toString();

    return _formatDate(parsed);
  }

  // =========================================================
  // FORMAT JAM
  // =========================================================

  String _formatDateTime(dynamic value) {
    if (value == null) return '-';

    final text = value.toString();

    if (text.length < 16) return text;

    return text.substring(11, 16);
  }

  // =========================================================
  // LABEL STATUS
  // =========================================================

  String _statusLabel(String status) {
    switch (status) {
      case 'SUBMITTED':
        return 'Menunggu Persetujuan';
      case 'APPROVED':
        return 'Disetujui';
      case 'REJECTED':
        return 'Ditolak';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'SUBMITTED':
        return Colors.orange;
      case 'APPROVED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // =========================================================
  // FORMAT DURASI
  // =========================================================

  String _formatDuration(dynamic value) {
    final minutes = int.tryParse(value.toString()) ?? 0;

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (hours > 0) {
      return '$hours jam $remainingMinutes menit';
    }

    return '$remainingMinutes menit';
  }


  // =========================================================
  // URL FOTO DOKUMENTASI
  // =========================================================

  String _getPhotoUrl(dynamic photo) {
    if (photo is! Map) return '';

    String filePath = (
      photo['file_path'] ??
      photo['path'] ??
      photo['url'] ??
      ''
    ).toString().trim();

    if (filePath.isEmpty) return '';

    if (filePath.startsWith('https://') ||
        filePath.startsWith('http://')) {
      return filePath;
    }

    filePath = filePath.replaceAll(r'\', '/');
    filePath = filePath.replaceFirst(RegExp(r'^/+'), '');

    final encodedPath = filePath
        .split('/')
        .map((segment) => Uri.encodeComponent(segment))
        .join('/');

    return '${ApiConfig.baseUrl}/$encodedPath';
  }

  // =========================================================
  // LIHAT FOTO UKURAN BESAR
  // =========================================================

  void _showFullPhoto(String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              InteractiveViewer(
                minScale: 0.8,
                maxScale: 4,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Text(
                        'Foto tidak dapat ditampilkan.',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  },
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(dialogContext),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // DETAIL AKTIVITAS
  // =========================================================

  void _showActivityDetail(Map<String, dynamic> activity) {
    final submissionId = int.tryParse(
      activity['submission_id']?.toString() ?? '',
    );

    if (submissionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID aktivitas tidak valid.'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: FractionallySizedBox(
            heightFactor: 0.9,
            child: FutureBuilder<Map<String, dynamic>>(
              future: ActivityHistoryService.getActivityDetail(
                submissionId,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Gagal mengambil detail aktivitas.',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close),
                            label: const Text('Tutup'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final detail = snapshot.data ?? {};
                final status = detail['status']?.toString() ?? '';
                final photos = detail['photos'] is List
                    ? List<dynamic>.from(detail['photos'])
                    : <dynamic>[];

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detail Aktivitas',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _detailItem(
                        'Tanggal',
                        _formatApiDate(detail['activity_date']),
                      ),
                      _detailItem(
                        'Jobdesk',
                        detail['jobdesk_name']?.toString() ?? '-',
                      ),
                      _detailItem(
                        'Kategori',
                        detail['category_name']?.toString() ?? '-',
                      ),
                      _detailItem(
                        'Jam Mulai',
                        _formatDateTime(detail['start_at']),
                      ),
                      _detailItem(
                        'Jam Selesai',
                        _formatDateTime(detail['end_at']),
                      ),
                      _detailItem(
                        'Durasi Kerja',
                        _formatDuration(detail['regular_minutes']),
                      ),
                      _detailItem(
                        'Durasi Lembur',
                        _formatDuration(detail['overtime_minutes']),
                      ),
                      _detailItem(
                        'Jumlah Foto',
                        '${photos.length} foto',
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Deskripsi Aktivitas',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        detail['description']?.toString().isNotEmpty == true
                            ? detail['description'].toString()
                            : 'Tidak ada deskripsi.',
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      Row(
                        children: [
                          const Icon(
                            Icons.photo_library_outlined,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Foto Dokumentasi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${photos.length} foto',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (photos.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.image_not_supported_outlined,
                                size: 40,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tidak ada foto dokumentasi.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: photos.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.85,
                          ),
                          itemBuilder: (context, index) {
                            final photo = photos[index];
                            final imageUrl = _getPhotoUrl(photo);
                            final fileName = photo is Map
                                ? photo['file_name']?.toString() ??
                                    'Foto ${index + 1}'
                                : 'Foto ${index + 1}';

                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: imageUrl.isEmpty
                                  ? null
                                  : () => _showFullPhoto(imageUrl),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: imageUrl.isEmpty
                                          ? const Center(
                                              child: Icon(
                                                Icons.broken_image,
                                                size: 40,
                                                color: Colors.grey,
                                              ),
                                            )
                                          : Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                              loadingBuilder: (
                                                context,
                                                child,
                                                loadingProgress,
                                              ) {
                                                if (loadingProgress == null) {
                                                  return child;
                                                }
                                                return const Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                );
                                              },
                                              errorBuilder: (
                                                context,
                                                error,
                                                stackTrace,
                                              ) {
                                                return const Center(
                                                  child: Padding(
                                                    padding: EdgeInsets.all(8),
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.center,
                                                      children: [
                                                        Icon(
                                                          Icons.broken_image,
                                                          size: 35,
                                                          color: Colors.red,
                                                        ),
                                                        SizedBox(height: 6),
                                                        Text(
                                                          'Foto tidak dapat ditampilkan',
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            color: Colors.red,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    fileName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const Text(
                        'Status Aktivitas',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _statusBadge(status),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // BADGE STATUS
  // =========================================================

  Widget _statusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // =========================================================
  // CARD AKTIVITAS
  // =========================================================

  Widget _activityCard(Map<String, dynamic> activity) {
    final status =
        activity['status']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showActivityDetail(activity),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      activity['jobdesk_name']?.toString() ??
                          'Aktivitas',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  _statusBadge(status),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatApiDate(
                      activity['activity_date'],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_formatDateTime(activity['start_at'])} - '
                    '${_formatDateTime(activity['end_at'])}',
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Durasi: ${_formatDuration(activity['regular_minutes'])}',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.photo_library_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${activity['photo_count'] ?? 0} foto',
                  ),

                  const Spacer(),

                  const Text(
                    'Lihat detail',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(width: 4),

                  const Icon(
                    Icons.chevron_right,
                    color: primaryColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),

      appBar: AppBar(
        title: const Text('Riwayat Aktivitas Saya'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _loadActivities(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
          ),
        ],
      ),

      body: Column(
        children: [
          // FILTER
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter Riwayat Aktivitas',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 14),

                const Text(
                  'Filter Tanggal',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(
                    Icons.calendar_month,
                  ),
                  label: Text(
                    _formatDate(_selectedDate),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(
                      double.infinity,
                      46,
                    ),
                    alignment: Alignment.centerLeft,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Status Aktivitas',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'ALL',
                      child: Text('Semua Status'),
                    ),
                    DropdownMenuItem(
                      value: 'SUBMITTED',
                      child: Text('Menunggu Persetujuan'),
                    ),
                    DropdownMenuItem(
                      value: 'APPROVED',
                      child: Text('Disetujui'),
                    ),
                    DropdownMenuItem(
                      value: 'REJECTED',
                      child: Text('Ditolak'),
                    ),
                  ],
                  onChanged: _changeStatus,
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _resetFilter,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset Filter'),
                  ),
                ),
              ],
            ),
          ),

          // TOTAL AKTIVITAS
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Row(
              children: [
                const Text(
                  'Total aktivitas: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _totalActivities.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // DAFTAR AKTIVITAS
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _hasError
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 48,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _errorMessage,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: () => _loadActivities(),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _activities.isEmpty
                        ? RefreshIndicator(
                            onRefresh: () => _loadActivities(),
                            child: ListView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(height: 100),
                                Icon(
                                  Icons.inbox_outlined,
                                  size: 55,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 12),
                                Center(
                                  child: Text(
                                    'Belum ada aktivitas yang ditemukan.',
                                    style: TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => _loadActivities(),
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              itemCount: _activities.length,
                              itemBuilder: (context, index) {
                                final activity =
                                    Map<String, dynamic>.from(
                                  _activities[index],
                                );

                                return _activityCard(activity);
                              },
                            ),
                          ),
          ),

          // PAGINATION
          if (!_isLoading &&
              !_hasError &&
              _activities.isNotEmpty)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Halaman $_currentPage dari $_totalPages',
                    style: const TextStyle(
                      fontSize: 13,
                    ),
                  ),

                  Row(
                    children: [
                      IconButton(
                        onPressed:
                            _currentPage > 1
                                ? _previousPage
                                : null,
                        icon: const Icon(
                          Icons.chevron_left,
                        ),
                      ),

                      IconButton(
                        onPressed:
                            _currentPage < _totalPages
                                ? _nextPage
                                : null,
                        icon: const Icon(
                          Icons.chevron_right,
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
}
