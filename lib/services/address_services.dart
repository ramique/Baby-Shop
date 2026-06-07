import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class AddressServices {
  //object
  FirebaseAuth _auth = FirebaseAuth.instance;
  FirebaseFirestore _database = FirebaseFirestore.instance;

  //add address
  Future<void> addNewAddress(
    String houseNumber,
    street,
    postalCode,
    city,
    state,
    addressdescription,
  ) async {
    try {
      Uuid uuid = Uuid();
      var userId = _auth.currentUser!.uid;
      var addressId = uuid.v1();

      await _database
          .collection('users')
          .doc(userId)
          .collection('address')
          .doc(addressId)
          .set({
            "id": addressId,
            "house": houseNumber,
            "street": street,
            "postalcode": postalCode,
            "city": city,
            "state": state,
            "addressdescription": addressdescription,
          });
    } catch (e) {
      throw e.toString();
    }
  }

  //Get Address data
  Future<List> getaddressdata(String addressid) async {
    try {
      var result = await _database
          .collection('users')
          .doc(addressid)
          .collection('address')
          .get();

      return result.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw e.toString();
    }
  }

  //delete
  Future deleteAddress(String addressid) async {
    try {
      await _database
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .collection('address')
          .doc(addressid)
          .delete();
    } catch (e) {
      throw e.toString();
    }
  }

  //get address for checkout
  Stream<List<Map<String, dynamic>>> getUserAddresses() {
    final uid = _auth.currentUser!.uid;

    return _database
        .collection('users')
        .doc(uid)
        .collection('address')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
