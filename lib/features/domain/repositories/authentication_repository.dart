import 'package:windenergy/utils/result.dart';

abstract class AuthenticationRepository {
  FutureResult signIn({String email, String password});
  FutureResult signUp({String fullName, String email, String password});
  FutureResult signOut();
<<<<<<< HEAD
  FutureResult<bool> isSignedIn();
=======
>>>>>>> c55a0da8d71f6c36ca796a952197390b4f7d3cbe
}