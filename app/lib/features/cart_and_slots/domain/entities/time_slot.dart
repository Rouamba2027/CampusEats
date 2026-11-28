import 'package:equatable/equatable.dart';

class TimeSlot extends Equatable {
  final String id;
  final String label;
  final int capacity;
  final int reserved;
  final DateTime? date;
  final String? startTime;

  const TimeSlot({
    required this.id,
    required this.label,
    required this.capacity,
    required this.reserved,
    this.date,
    this.startTime,
  });

  int get remaining => capacity - reserved;
  bool get isFull => remaining <= 0;

  @override
  List<Object?> get props => [id, label, capacity, reserved, date, startTime];
}
