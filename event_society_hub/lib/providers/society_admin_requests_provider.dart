
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/society_admin_request.dart';
import '../data/repositories/society_admin_requests_repository.dart';

final societyAdminRequestsRepositoryProvider =
    Provider<SocietyAdminRequestsRepository>((ref) {
  return SocietyAdminRequestsRepository();
});

final mySocietyRequestsProvider =
    StreamProvider<List<SocietyAdminRequest>>((ref) {
  return ref
      .watch(societyAdminRequestsRepositoryProvider)
      .watchMyRequests();
});

final allSocietyRequestsProvider =
    StreamProvider<List<SocietyAdminRequest>>((ref) {
  return ref
      .watch(societyAdminRequestsRepositoryProvider)
      .watchAllRequests();
});
