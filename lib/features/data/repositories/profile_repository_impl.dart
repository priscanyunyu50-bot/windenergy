<<<<<<< HEAD
import 'package:get_it/get_it.dart';
=======
>>>>>>> c55a0da8d71f6c36ca796a952197390b4f7d3cbe
import 'package:windenergy/features/data/services/db_service.dart';
import 'package:windenergy/features/domain/entities/profile.dart';
import 'package:windenergy/features/domain/repositories/profile_repository.dart';
import 'package:windenergy/utils/exceptions.dart';
import 'package:windenergy/utils/result.dart';
<<<<<<< HEAD
import 'package:windenergy/features/data/repositories/session.dart';
=======
>>>>>>> c55a0da8d71f6c36ca796a952197390b4f7d3cbe

class ProfileRepositoryImpl extends ProfileRepository{
  final DbService dbService;

  ProfileRepositoryImpl({required this.dbService});

  @override
  FutureResult<Profile> readProfile() async {
    try{
<<<<<<< HEAD
      final session = GetIt.instance.get<Session>();
      return await dbService.readProfile(userId: session.userId);
=======
      return await dbService.readProfile();
>>>>>>> c55a0da8d71f6c36ca796a952197390b4f7d3cbe
    } on ServerException catch(e){
      return Error(reason: e.reason);
    }
  }
}