import "../models/user_model.dart";

enum SortDirection { ascending, descending }

class UserSortOptions {
  static const List<String> availableFields = ["name", "email", "role", "createdAt"];
}

class SortableUser {
  final User user;
  final bool isSorted;

  SortableUser({required this.user, this.isSorted = false});

  User get _user => user;

  Comparable? getValue(String field) {
    switch (field) {
      case "name":
        return _user.name.toLowerCase();
      case "email":
        return _user.email.toLowerCase();
      case "role":
        return _user.role.toLowerCase();
      case "createdAt":
        return _user.createdAt;
      case "isActive":
        return _user.isActive ? 1 : 0;
      default:
        return null;
    }
  }
}

class TableSortState {
  final String field;
  final SortDirection direction;

  TableSortState({required this.field, required this.direction});

  TableSortState copyWith({String? field, SortDirection? direction}) {
    return TableSortState(
      field: field ?? this.field,
      direction: direction ?? this.direction,
    );
  }

  bool get isAscending => direction == SortDirection.ascending;
}