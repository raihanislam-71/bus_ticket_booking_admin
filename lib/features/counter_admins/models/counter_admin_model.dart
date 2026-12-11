// ignore_for_file: deprecated_member_use
class CounterAdminModel {
  CounterAdminModel({
    required this.id,
    required this.counterName,
    required this.email,
    required this.password,
    this.phoneNumber = '',
    this.isActive = true,
  });

  final String id;
  String counterName;
  String email;
  String password;
  String phoneNumber;
  bool isActive;
}
