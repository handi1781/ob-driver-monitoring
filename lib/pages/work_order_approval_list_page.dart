
import 'package:flutter/material.dart';
import '../services/work_order_service.dart';
import 'work_order_approval_detail_page.dart';

class WorkOrderApprovalListPage extends StatefulWidget {
  const WorkOrderApprovalListPage({super.key});

  @override
  State<WorkOrderApprovalListPage> createState() =>
      _WorkOrderApprovalListPageState();
}

class _WorkOrderApprovalListPageState
    extends State<WorkOrderApprovalListPage> {
  static const Color primaryColor = Color(0xFF08745C);
  static const Color darkColor = Color(0xFF173B45);
  static const Color backgroundColor = Color(0xFFF4F7F8);

  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> workOrders = [];

  @override
  void initState() {
    super.initState();
    loadPendingWorkOrders();
  }

  Future<void> loadPendingWorkOrders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await WorkOrderService.getPendingWorkOrders();

      if (!mounted) return;

      setState(() {
        workOrders = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();

      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$day-$month-$year $hour:$minute';
    } catch (_) {
      return value.toString();
    }
  }

  Color priorityColor(String priority) {
    switch (priority.toUpperCase()) {
      case 'URGENT':
        return Colors.red;
      case 'HIGH':
        return Colors.orange;
      case 'NORMAL':
        return Colors.blue;
      case 'LOW':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String priorityLabel(String priority) {
    switch (priority.toUpperCase()) {
      case 'URGENT':
        return 'Sangat Mendesak';
      case 'HIGH':
        return 'Tinggi';
      case 'NORMAL':
        return 'Normal';
      case 'LOW':
        return 'Rendah';
      default:
        return priority;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Approval Penugasan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: loadPendingWorkOrders,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadPendingWorkOrders,
        child: buildBody(),
      ),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryColor,
        ),
      );
    }

    if (errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(25),
        children: [
          const SizedBox(height: 100),
          const Icon(
            Icons.error_outline,
            size: 55,
            color: Colors.red,
          ),
          const SizedBox(height: 15),
          const Text(
            'Gagal mengambil data penugasan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: darkColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              onPressed: loadPendingWorkOrders,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      );
    }

    if (workOrders.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 130),
          Icon(
            Icons.assignment_turned_in_outlined,
            size: 65,
            color: Colors.grey,
          ),
          SizedBox(height: 15),
          Text(
            'Tidak Ada Penugasan Menunggu Approval',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: darkColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Penugasan baru dari USER akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.pending_actions,
                color: primaryColor,
                size: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Menunggu Persetujuan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${workOrders.length} penugasan menunggu keputusan Anda',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...workOrders.map(buildWorkOrderCard),
      ],
    );
  }

  // =========================================================
  // KARTU PENUGASAN
  // =========================================================

  Widget buildWorkOrderCard(Map<String, dynamic> item) {
    final title = item['title']?.toString() ?? '-';
    final location = item['location']?.toString() ?? '-';
    final creator = item['creator_name']?.toString() ?? '-';
    final priority = item['priority']?.toString() ?? 'NORMAL';
    final employeeCount =
        item['total_assignees']?.toString() ?? '0';

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () async {
        final id = int.tryParse(item['id'].toString());

        if (id == null) return;

        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WorkOrderApprovalDetailPage(
              workOrderId: id,
            ),
          ),
        );

        if (!mounted) return;

        if (result == true) {
          loadPendingWorkOrders();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: darkColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'PENDING',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            buildInfoRow(
              Icons.person_outline,
              'Dibuat oleh',
              creator,
            ),
            buildInfoRow(
              Icons.location_on_outlined,
              'Lokasi',
              location,
            ),
            buildInfoRow(
              Icons.groups_outlined,
              'Jumlah petugas',
              '$employeeCount orang',
            ),
            buildInfoRow(
              Icons.calendar_today_outlined,
              'Mulai',
              formatDate(item['start_at']),
            ),
            buildInfoRow(
              Icons.event_outlined,
              'Selesai',
              formatDate(item['end_at']),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Prioritas: ',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  priorityLabel(priority),
                  style: TextStyle(
                    color: priorityColor(priority),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Lihat Detail',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 5),
                Icon(
                  Icons.arrow_forward,
                  color: primaryColor,
                  size: 16,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // INFORMASI PENUGASAN
  // =========================================================

  Widget buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: primaryColor,
          ),
          const SizedBox(width: 9),
          Text(
            '$label: ',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: darkColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
