import 'package:accordion/accordion.dart';
import 'package:accordion/accordion_section.dart';
import 'package:accordion/controllers.dart';
import 'package:baby_shop/services/address_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AddressScreen extends StatefulWidget {
  AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final AddressServices _addressServices = AddressServices();

  TextEditingController housecontroller = TextEditingController();
  TextEditingController streetcontroller = TextEditingController();
  TextEditingController postalcodecontroller = TextEditingController();
  TextEditingController citycontroller = TextEditingController();
  TextEditingController statecontroller = TextEditingController();
  TextEditingController addressdescriptioncontroller = TextEditingController();

  GlobalKey<FormState> _myaddressFormKey = GlobalKey<FormState>();

  submit() async {
    await _addressServices
        .addNewAddress(
          housecontroller.text,
          streetcontroller.text,
          postalcodecontroller.text,
          citycontroller.text,
          statecontroller.text,
          addressdescriptioncontroller.text,
        )
        .then((value) {
          clearfields();
          Navigator.pop(context);
          setState(() {});
        })
        .catchError((error) {
          print(error);
        });
  }

  clearfields() {
    housecontroller.clear();
    streetcontroller.clear();
    postalcodecontroller.clear();
    citycontroller.clear();
    statecontroller.clear();
    addressdescriptioncontroller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text("Your Addresses"),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        future: _addressServices.getaddressdata(
          FirebaseAuth.instance.currentUser!.uid,
        ),
        builder: (context, result) {
          if (result.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Colors.green));
          } else if (!result.hasData || result.data!.isEmpty) {
            return Center(
              child: Text(
                "No addresses found. Add one using the button below.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
            );
          } else {
            return ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: result.data!.length,
              itemBuilder: (context, index) {
                var address = result.data![index];

                return Card(
                  margin: EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                  child: Accordion(
                    maxOpenSections: 1,
                    headerBackgroundColor: Colors.green,
                    headerBackgroundColorOpened: Colors.green.shade700,
                    headerBorderRadius: 12,
                    contentBorderRadius: 12,
                    headerPadding: EdgeInsets.symmetric(
                        vertical: 16, horizontal: 16),
                    children: [
                      AccordionSection(
                        isOpen: true,
                        leftIcon: Icon(Icons.location_on, color: Colors.white),
                        header: Text(
                          'Address ${index + 1}',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        content: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildRow("State", address['state']),
                              buildRow("City", address['city']),
                              buildRow("House No", address['house']),
                              buildRow("Postal Code", address['postalcode']),
                              buildRow("Street", address['street']),
                              buildRow("Description", address['addressdescription']),
                              SizedBox(height: 15),
                              Center(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                  ),
                                  onPressed: () {
                                    showConfirmationDialogue(
                                        context, address['id']);
                                  },
                                  icon: Icon(Icons.delete),
                                  label: Text("Delete Address"),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        icon: Icon(Icons.add),
        label: Text("Add Address"),
        onPressed: () {
          showAddressDialog(context);
        },
      ),
    );
  }

  Widget buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            "$label: ",
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Colors.green[800]),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.green[700]),
            ),
          ),
        ],
      ),
    );
  }

  void showAddressDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text("Add New Address"),
          content: Form(
            key: _myaddressFormKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buildTextField(housecontroller, "House Number"),
                  buildTextField(streetcontroller, "Street",
                   keyboardType: TextInputType.number),
                  buildTextField(postalcodecontroller, "Postal Code",keyboardType: TextInputType.number),
                  buildTextField(citycontroller, "City"),
                  buildTextField(statecontroller, "State"),
                  buildTextField(addressdescriptioncontroller, "Describe your address", maxLines: 3),
                ],
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (_myaddressFormKey.currentState!.validate()) {
                  submit();
                  setState(() {});
                }
              },
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }

  Widget buildTextField(TextEditingController controller, String hint,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        validator: (input) {
          if (input!.isEmpty) {
            return "This field is required";
          } else if (hint == "Describe your address" && input.length < 10) {
            return "Description must be at least 10 characters";
          }
        },
      ),
    );
  }

  void showConfirmationDialogue(BuildContext context, String addressid) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete Address"),
        content: Text("Are you sure you want to delete this address?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: Colors.green)),
          ),
          TextButton(
            onPressed: () async {
              await _addressServices.deleteAddress(addressid);
              Navigator.pop(context);
              setState(() {});
            },
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
