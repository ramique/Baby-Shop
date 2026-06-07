import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class FeedbackServices {
  //object
  FirebaseAuth _auth = FirebaseAuth.instance;
  FirebaseFirestore _database = FirebaseFirestore.instance;

  //add feedback
  Future<void> addNewFeedback(String subject, detailedmessage) async{
    try {
      Uuid uuid = Uuid();
      var userId = _auth.currentUser!.uid;
      var feedbackId = uuid.v1();

      await _database
          .collection('users')
          .doc(userId)
          .collection('feedback')
          .doc(feedbackId)
          .set({
            "id": feedbackId,
            "subject": subject,
            "detailedmessage": detailedmessage,
          });
    } catch (e) {
      throw e.toString();
    }
  }

  //get feedback data

  Future<List> getfeedbackdata(String feedbackid) async {
    try {
      var result = await _database
          .collection('users')
          .doc(feedbackid)
          .collection('feedback')
          .get();

      return result.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw e.toString();
    }
  }
}
