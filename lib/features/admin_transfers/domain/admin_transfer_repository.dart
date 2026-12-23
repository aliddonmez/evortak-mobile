import 'admin_transfer.dart';

abstract interface class AdminTransferRepository {
  Stream<AdminTransferFeed> watch();
  Future<AdminTransferFeed> load({String? requestId});
  Future<void> offer(String id, String target);
  Future<void> decide(AdminTransfer request, String status);
  void close();
}
