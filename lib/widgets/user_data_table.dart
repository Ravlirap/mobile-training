import "package:flutter/material.dart";
import "../models/user_model.dart";
import "../models/user_sort_model.dart";

class UserDataTable extends StatelessWidget {
  final List<User> users;
  final TableSortState sortState;
  final Function(String) onSort;
  final Function(SortableUser) onRowTap;
  final bool isLoading;

  const UserDataTable({
    super.key,
    required this.users,
    required this.sortState,
    required this.onSort,
    required this.onRowTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: 400,
          maxHeight: 600,
        ),
        child: DataTable(
          headingRowHeight: 56,
          dataRowMinHeight: 64,
          dataRowMaxHeight: 80,
          columnSpacing: 12,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: Color(0x1A000000), spreadRadius: 1, blurRadius: 3, offset: Offset(0, 2)),
            ],
          ),
          columns: [
            _buildSortableColumn(label: "Nama", fieldName: "name", width: 200),
            _buildSortableColumn(label: "Email", fieldName: "email", width: 250),
            _buildSortableColumn(label: "Role", fieldName: "role", width: 120),
            _buildSortableColumn(label: "Status", fieldName: "isActive", width: 100),
            _buildSortableColumn(label: "Dibuat", fieldName: "createdAt", width: 150),
            const DataColumn(label: Text("Aksi"), numeric: false),
          ],
          rows: isLoading ? _buildLoadingRows() : users.map((user) => _buildDataRow(user)).toList(),
        ),
      ),
    );
  }

  DataColumn _buildSortableColumn({
    required String label,
    required String fieldName,
    required double width,
  }) {
    final isSorted = sortState.field == fieldName;
    final sortIcon = isSorted
        ? Icon(
            sortState.isAscending ? Icons.arrow_upward : Icons.arrow_downward,
            size: 18,
            color: Colors.blue,
          )
        : null;

    return DataColumn(
      label: Container(
        width: width,
        child: InkWell(
          onTap: () => onSort(fieldName),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(width: 4),
              sortIcon!,
            ],
          ),
        ),
      ),
    );
  }

  DataRow _buildDataRow(User user) {
    return DataRow(
      cells: [
        DataCell(_buildNameCell(user)),
        DataCell(_buildEmailCell(user)),
        DataCell(_buildRoleCell(user)),
        DataCell(_buildStatusCell(user)),
        DataCell(_buildDateCell(user)),
        DataCell(_buildActionCell(user)),
      ],
      selected: false,
      onSelectChanged: (value) {
        final sortableUser = SortableUser(user: user);
        onRowTap(sortableUser);
      },
    );
  }  Widget _buildNameCell(User user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: Colors.blue[100]!,
          child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : "?", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), overflow: TextOverflow.ellipsis),
              Text("ID: ${user.id}", style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmailCell(User user) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text(user.email, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)]);
  }

  Widget _buildRoleCell(User user) {
    final Color color = _getRoleColor(user.role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: _withOpacity(color, 0.15), borderRadius: BorderRadius.circular(16)),
      child: Text(user.role.toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _buildStatusCell(User user) {
    final Color color = user.isActive ? Colors.green : Colors.red;
    final String text = user.isActive ? "AKTIF" : "NONAKTIF";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: _withOpacity(color, 0.15), borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(user.isActive ? Icons.check_circle : Icons.block, size: 14, color: color), const SizedBox(width: 4), Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color))]),
    );
  }

  Widget _buildDateCell(User user) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text(_formatDate(user.createdAt), style: const TextStyle(fontSize: 13)), Text(_formatTime(user.createdAt), style: TextStyle(fontSize: 11, color: Colors.grey[600]))]);
  }

  Widget _buildActionCell(User user) {
    return Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.visibility, size: 20), color: Colors.blue, onPressed: () {}, tooltip: "Lihat"), IconButton(icon: const Icon(Icons.edit, size: 20), color: Colors.orange, onPressed: () {}, tooltip: "Edit"), IconButton(icon: const Icon(Icons.delete, size: 20), color: Colors.red, onPressed: () {}, tooltip: "Hapus")]);
  }

  List<DataRow> _buildLoadingRows() {
    return List.generate(5, (index) { return DataRow(cells: List.generate(6, (_) => const DataCell(SkeletonLoader())), selected: false, onSelectChanged: null); });
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case "admin": return Colors.purple;
      case "editor": return Colors.orange;
      case "user": default: return Colors.blue;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now(); final diff = now.difference(date);
    if (diff.inMinutes < 60) return "${diff.inMinutes} menit yang lalu";
    else if (diff.inHours < 24) return "${diff.inHours} jam yang lalu";
    else if (diff.inDays < 7) return "${diff.inDays} hari yang lalu";
    else return "${diff.inDays ~/ 7} minggu yang lalu";
  }

  String _formatTime(DateTime date) {
    return "${date.hour.toString().padLeft(2, "0")}:${date.minute.toString().padLeft(2, "0")}";
  }

  Color _withOpacity(Color color, double opacity) {
    return color.withValues(alpha: opacity);
  }
}

class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({super.key});
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 16, child: Container(decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(4))));
  }
}