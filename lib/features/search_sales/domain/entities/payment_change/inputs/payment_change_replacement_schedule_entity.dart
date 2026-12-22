import 'package:equatable/equatable.dart';

class PaymentChangeReplacementScheduleEntity extends Equatable {
  final int count;
  final DateTime firstDueDate;
  final int? intervalDays;

  PaymentChangeReplacementScheduleEntity({
    required this.count,
    required DateTime firstDueDate,
    this.intervalDays,
  }) : firstDueDate = DateTime.utc(
         firstDueDate.year,
         firstDueDate.month,
         firstDueDate.day,
       );

  @override
  List<Object?> get props => [count, firstDueDate, intervalDays];
}
