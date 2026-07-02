import "package:flutter/material.dart";
import "../models/user_model.dart";
import "../models/user_sort_model.dart";
import "../services/user_service.dart";
import "../widgets/user_data_table.dart";

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final UserService _userService = UserService();
  List<User> _users = [];
  bool _isLoading = true;
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;
  final TextEditingController _searchController = TextEditingController();
  String? _selectedRole;
  bool? _selectedStatus;
  TableSortState _sortState = TableSortState(field: "createdAt", direction: SortDirection.descending);

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers({int page = 1}) async {
    setState(() { _isLoading = true; });
    try {
      final result = await _userService.getUsers(
        page: page,
        limit: 10,
        search: _searchController.text.isNotEmpty ? _searchController.text : null,
        role: _selectedRole,
        isActive: _selectedStatus,
      );
      if (mounted) {
        final List<dynamic> list = result["data"] ?? [];
        _users = list.map((e) => User.fromJson(e)).toList();
        final meta = result["meta"] ?? {};
        _currentPage = meta["page"] ?? 1;
        _totalPages = meta["totalPages"] ?? 1;
        _totalItems = meta["totalItems"] ?? 0;
        _applySort();
      }
    } catch (e) {
      if (mounted) { _showSnackBar("Error: $e", backgroundColor: Colors.red); }
    } finally {
      if (mounted) { setState(() { _isLoading = false; }); }
    }
  }

  void _applySort() {
    final field = _sortState.field;
    final isAscending = _sortState.isAscending;
    _users.sort((a, b) {
      Comparable? valueA = SortableUser(user: a).getValue(field);
      Comparable? valueB = SortableUser(user: b).getValue(field);
      if (valueA == null || valueB == null) return 0;
      final result = valueA.compareTo(valueB);
      return isAscending ? result : -result;
    });
    setState(() {});
  }

  void _handleSort(String field) {
    if (_sortState.field == field) {
      final newDirection = _sortState.direction == SortDirection.ascending ? SortDirection.descending : SortDirection.ascending;
      setState(() { _sortState = _sortState.copyWith(direction: newDirection); });
    } else {
      setState(() { _sortState = TableSortState(field: field, direction: SortDirection.ascending); });
    }
    _applySort();
  }

  void _handleRowTap(SortableUser sortableUser) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(sortableUser.user.name),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [_buildDetailRow("ID", "#${sortableUser.user.id}"), _buildDetailRow("Email", sortableUser.user.email), _buildDetailRow("Role", sortableUser.user.role), _buildDetailRow("Status", sortableUser.user.isActive ? "Aktif" : "Nonaktif"), _buildDetailRow("Dibuat", sortableUser.user.createdAt.toString())]),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Tutup"))],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 80, child: Text("$label:", style: const TextStyle(fontWeight: FontWeight.w600))), Expanded(child: Text(value))]));
  }

  void _showSnackBar(String message, {Color backgroundColor = Colors.green}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: backgroundColor, duration: const Duration(seconds: 3)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Monitoring User", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue[800],
        elevation: 2,
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: () => _fetchUsers(), tooltip: "Refresh")],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Cari user...",
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    suffixIcon: _searchController.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, size: 20), onPressed: () { _searchController.clear(); _fetchUsers(); }) : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  ),
                  onChanged: (value) => _debounceSearch(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(30)),
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedRole,
                          decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none),
                          hint: const Text("Role"),
                          items: const [DropdownMenuItem(value: null, child: Text("Semua Role")), DropdownMenuItem(value: "admin", child: Text("Admin")), DropdownMenuItem(value: "editor", child: Text("Editor")), DropdownMenuItem(value: "user", child: Text("User"))],
                          onChanged: (value) { _selectedRole = value; _fetchUsers(); },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(30)),
                        child: DropdownButtonFormField<bool?>(
                          initialValue: _selectedStatus,
                          decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none),
                          hint: const Text("Status"),
                          items: const [DropdownMenuItem(value: null, child: Text("Semua Status")), DropdownMenuItem(value: true, child: Text("Aktif")), DropdownMenuItem(value: false, child: Text("Nonaktif"))],
                          onChanged: (value) { _selectedStatus = value; _fetchUsers(); },
                        ),
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.filter_list), onPressed: () { _resetFilters(); }, tooltip: "Reset Filter"),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text("Menampilkan ${_users.length} dari $_totalItems user", style: TextStyle(fontSize: 12, color: Colors.grey[600])))]),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Color(0x1A000000), spreadRadius: 1, blurRadius: 3, offset: Offset(0, 2))],
              ),
              child: _isLoading
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: const [CircularProgressIndicator(), SizedBox(height: 16), Text("Memuat data...")]))
                  : _users.isEmpty
                      ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.search_off, size: 64, color: Colors.grey[400]!), const SizedBox(height: 16), Text("Tidak ada user ditemukan", style: TextStyle(fontSize: 18, color: Colors.grey[600])), const SizedBox(height: 8), TextButton(onPressed: () { _resetFilters(); _fetchUsers(); }, child: const Text("Reset Filter"))]))
                      : UserDataTable(users: _users, sortState: _sortState, onSort: _handleSort, onRowTap: _handleRowTap, isLoading: false),
            ),
          ),
          if (!_isLoading && _totalPages > 1)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(icon: const Icon(Icons.chevron_left), onPressed: _currentPage > 1 ? _prevPage : null, color: _currentPage > 1 ? Colors.blue[700] : Colors.grey[400]),
                Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: Colors.blue[100]!, borderRadius: BorderRadius.circular(8)), child: Text("$_currentPage / $_totalPages", style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blue))),
                IconButton(icon: const Icon(Icons.chevron_right), onPressed: _currentPage < _totalPages ? _nextPage : null, color: _currentPage < _totalPages ? Colors.blue[700] : Colors.grey[400]),
              ]),
            ),
        ],
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedRole = null;
      _selectedStatus = null;
      _searchController.clear();
    });
  }

  void _nextPage() {
    if (_currentPage < _totalPages) {
      _fetchUsers(page: _currentPage + 1);
    }
  }

  void _prevPage() {
    if (_currentPage > 1) {
      _fetchUsers(page: _currentPage - 1);
    }
  }

  void _debounceSearch() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _fetchUsers();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}