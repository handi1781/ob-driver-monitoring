
import 'package:flutter/material.dart';

import '../services/work_order_service.dart';
import 'work_order_detail_page.dart';

class WorkOrderAssignedListPage extends StatefulWidget {
  const WorkOrderAssignedListPage({super.key});

  @override
  State<WorkOrderAssignedListPage> createState() =>
      _WorkOrderAssignedListPageState();
}

class _WorkOrderAssignedListPageState
    extends State<WorkOrderAssignedListPage> {
  static const Color primaryColor = Color(0xFF08745C);
  static const Color darkColor = Color(0xFF173B45);
  static const Color backgroundColor = Color(0xFFF4F7F8);

  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> workOrders = [];

  @override
  void initState() {
    super.initState();
    loadAssignedWorkOrders();
  }

  Future<void> loadAssignedWorkOrders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data =
          await WorkOrderService.getAssignedWorkOrders();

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
      final year = date.year;

      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$day-$month-$year $hour:$minute';
    } catch (_) {
      return value.toString();
    }
  }

  String statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'ASSIGNED':
        return 'Belum Selesai';
      case 'COMPLETED':
        return 'Selesai';
      case 'CANCELLED':
        return 'Dibatalkan';
      case 'APPROVED':
        return 'Disetujui';
      default:
        return status.isEmpty ? '-' : status;
    }
  }

  Color statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      case 'ASSIGNED':
        return Colors.orange;
      case 'APPROVED':
        return Colors.blue;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Daftar Penugasan',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: loadAssignedWorkOrders,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadAssignedWorkOrders,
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
            'Gagal mengambil daftar penugasan',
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
              onPressed: loadAssignedWorkOrders,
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
            Icons.assignment_outlined,
            size: 65,
            color: Colors.grey,
          ),
          SizedBox(height: 15),
          Text(
            'Belum Ada Penugasan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: darkColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Penugasan yang sudah disetujui SPV akan muncul di sini.',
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
                Icons.assignment_turned_in_outlined,
                color: primaryColor,
                size: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Penugasan Saya',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${workOrders.length} penugasan tersedia',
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

  Widget buildWorkOrderCard(Map<String, dynamic> item) {
    final title = item['title']?.toString() ?? '-';
    final location = item['location']?.toString() ?? '-';
    final priority = item['priority']?.toString() ?? 'NORMAL';

    final status = item['assignee_status']?.toString() ??
        item['assignment_status']?.toString() ??
        item['status']?.toString() ??
        '';

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () async {
        final id = int.tryParse(item['id'].toString());

        if (id == null) return;

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WorkOrderDetailPage(
              workOrderId: id,
            ),
          ),
        );

        if (!mounted) return;

        loadAssignedWorkOrders();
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
                    color: statusColor(status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel(status),
                    style: TextStyle(
                      color: statusColor(status),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            buildInfoRow(
              Icons.location_on_outlined,
              'Lokasi',
              location,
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
            const SizedBox(height: 10),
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
