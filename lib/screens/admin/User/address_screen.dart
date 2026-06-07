import 'package:baby_shop/services/address_services.dart';
import 'package:flutter/material.dart';

class AddressAdminScreen extends StatefulWidget {
  const AddressAdminScreen({super.key, required this.addressid});
  final String addressid;

  @override
  State<AddressAdminScreen> createState() => _AddressAdminScreenState();
}

class _AddressAdminScreenState extends State<AddressAdminScreen> {
  final AddressServices _addressServices = AddressServices();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text("Addresses"),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        future: _addressServices.getaddressdata(widget.addressid),
        builder: (context, result) {
          if (result.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (!result.hasData || result.data!.isEmpty) {
            return Center(
              child: Text(
                "Address not Found",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          } else {
            return ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: result.data!.length,
              itemBuilder: (context, index) {
                var address = result.data![index];

                return Card(
                  margin: EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_pin, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              address['city'],
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text("State: ${address['state']}"),
                        Text("House No: ${address['house']}"),
                        Text("Postal Code: ${address['postalcode']}"),
                        Text("Street: ${address['street']}"),
                        SizedBox(height: 5),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Text(
                            "Address Description: ${address['addressdescription']}",
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
