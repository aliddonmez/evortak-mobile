import 'finance_record.dart';

// P-EV-31.3: financial commands are transactions, never offline list-save batches.
abstract interface class FinanceRepository {
  Stream<List<FinanceRecord>> watch();
  Future<List<FinanceRecord>> load();
  Future<FinanceRecord> execute(FinanceCommand command);
  void close();
}
