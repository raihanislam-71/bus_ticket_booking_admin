class CounterSupportModel {
  const CounterSupportModel({
    required this.counterId,
    required this.counterName,
    required this.supportName,
    required this.phoneNumber,
    required this.email,
  });

  final String counterId;
  final String counterName;
  final String supportName;
  final String phoneNumber;
  final String email;

  factory CounterSupportModel.fromMap(Map<String, dynamic> map) {
    final counterName = (map['counterName'] as String?)?.trim() ?? '';
    final supportName = (map['supportName'] as String?)?.trim() ?? '';
    return CounterSupportModel(
      counterId: (map['counterId'] as String?) ?? '',
      counterName: counterName,
      supportName: supportName.isNotEmpty
          ? supportName
          : (counterName.isNotEmpty ? '$counterName Support' : 'Counter Support'),
      phoneNumber: (map['phoneNumber'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
    );
  }
}
