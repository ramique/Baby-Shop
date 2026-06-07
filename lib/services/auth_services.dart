import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthServices {
  //object
  FirebaseAuth _auth = FirebaseAuth.instance;
  FirebaseFirestore _database = FirebaseFirestore.instance;

  //register
  Future registerUser(String name, userEmail, userPassword) async {
    try {
      //For Create Account
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: userEmail,
        password: userPassword,
      );

      //For Save Data in Database
      await _database.collection('users').doc(result.user!.uid).set({
        "id": result.user!.uid,
        "name": name,
        "email": userEmail,
        "userType": 0,
      });

      await _auth.signOut();
    } catch (e) {
      print(e.toString());
      throw e.toString();
    }
  }

  //login
  Future<int> loginUser(String userEmail, userPassword) async {
    try {
      //For login Account
      await _auth.signInWithEmailAndPassword(
        email: userEmail,
        password: userPassword,
      );

      //get user data from database
      var data = await _database
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .get();

      var userType = data['userType'];
      return userType;
    } on FirebaseAuthException catch (error) {
      throw getMessageFromErrorCode(error.code);
    }
  }

  //logout
  Future logoutUser() async {
    _auth.signOut();
  }

  //forget password
  Future forgetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw e.toString();
    }
  }

  //Get Current user data
  Future<Map<String, dynamic>?> getCurrentuserdata() async {
    try {
      var uid = _auth.currentUser!.uid;

      var result = await _database.collection('users').doc(uid).get();

      return result.data();
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> updateProfile(String newName) async {
    try {
      var uid = _auth.currentUser!.uid;

      await _database.collection('users').doc(uid).update({"name": newName});

      getCurrentuserdata();
    } catch (e) {
      throw e.toString();
    }
  }

  //get user all data
  Stream<List<Map>> getUsers() {
    return _database.collection('users').snapshots().map((snapshot) {

      return snapshot.docs.map((doc){
        return doc.data();
      }).toList();
    });
  }
}

String getMessageFromErrorCode(String code) {
  switch (code) {
    case "ERROR_EMAIL_ALREADY_IN_USE":
    case "account-exists-with-different-credential":
    case "email-already-in-use":
      return "Email already used. Go to login page.";
      break;

    case "invalid-credential":
      return "Invalid Password or Email. Please enter correct Email or Password.";
      break;

    case "ERROR_WRONG_PASSWORD":
    case "wrong-password":
      return "Wrong email/password combination.";
      break;
    case "ERROR_USER_NOT_FOUND":
    case "user-not-found":
      return "No user found with this email.";
      break;
    case "ERROR_USER_DISABLED":
    case "user-disabled":
      return "User disabled.";
      break;
    case "ERROR_TOO_MANY_REQUESTS":
    case "operation-not-allowed":
      return "Too many requests to log into this account.";
      break;
    case "ERROR_OPERATION_NOT_ALLOWED":
    case "operation-not-allowed":
      return "Server error, please try again later.";
      break;
    case "ERROR_INVALID_EMAIL":
    case "invalid-email":
      return "Email address is invalid.";
      break;
    default:
      return "Login failed. Please try again.";
      break;
  }
}
