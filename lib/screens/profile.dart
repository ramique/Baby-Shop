import 'package:baby_shop/screens/address.dart';
import 'package:baby_shop/screens/edit_profile.dart';
import 'package:baby_shop/screens/login.dart';
import 'package:baby_shop/services/auth_services.dart';
import 'package:baby_shop/widget/cart.dart';
import 'package:baby_shop/widget/my_drawer.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AuthServices _authServices = AuthServices();

  void refreshProfile() async {
    _authServices.getCurrentuserdata();
  }

  @override
  Widget build(BuildContext context) {
    refreshProfile();

    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text(
          "Baby Shop",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.green.shade800,
          ),
        ),
        foregroundColor: Colors.green.shade800,
        elevation: 0,
        actions: [CartScreen()],
        backgroundColor: Colors.white,
      ),
      drawer: MyDrawer(),

      body: FutureBuilder(
        future: _authServices.getCurrentuserdata(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (!snapshot.hasData) {
            return Center(child: Text("Data not Found"));
          } else {
            return Padding(
              padding: const EdgeInsets.all(14),

              child: Column(
                children: [
                  //profile pic
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.green.shade700,
                    child: Text(
                      snapshot.data!['name'][0].toUpperCase(),
                      style: TextStyle(fontSize: 40, color: Colors.white),
                    ),
                  ),

                  SizedBox(height: 7),

                  //name ,email
                  Text(
                    snapshot.data!['name'],
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
                  ),

                  SizedBox(height: 3),

                  Text(
                    snapshot.data!['email'],
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),

                  //options
                  SizedBox(height: 15),

                  Text(
                    "Personal Information",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 5),

                  _buildOptionTile(
                    icon: Icons.edit,
                    title: "Edit Profile",
                    trailicons: Icons.chevron_right,
                    onpress: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditProfile(
                            existingName: snapshot.data!['name'],
                            existingEmail: snapshot.data!['email'],
                          ),
                        ),
                      ).then((value) {
                        setState(() {
                          refreshProfile();
                        });
                      });
                    },
                  ),

                  _buildOptionTile(
                    icon: Icons.location_on,
                    title: "Addresses",
                    trailicons: Icons.chevron_right,
                    onpress: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddressScreen(),
                        ),
                      );
                    },
                  ),

                  _buildOptionTile(
                    icon: Icons.payments,
                    title: "Payment Method",
                    trailicons: Icons.chevron_right,
                    onpress: () {},
                  ),

                  _buildOptionTile(
                    icon: Icons.lock,
                    title: "Change Password",
                    trailicons: Icons.chevron_right,
                    onpress: () {},
                  ),

                  _buildOptionTile(
                    icon: Icons.logout,
                    title: "Sign out",
                    trailicons: Icons.chevron_right,
                    onpress: () => showSignoutDialoge(context),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  //  logout
  showSignoutDialoge(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(25),
          ),
          title: Text("Signout"),
          content: Text("Are you sure you want to signout?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                _authServices
                    .logoutUser()
                    .then((value) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                        (route) => false,
                      );
                    })
                    .catchError((error) {
                      print(error);
                    });
              },
              child: Text("Yes"),
            ),
          ],
        );
      },
    );
  }

  //Tiles
  Widget _buildOptionTile({
    IconData? icon,
    String? title,
    IconData? trailicons,
    VoidCallback? onpress,
  }) {
    return Card(
      color: Colors.grey.shade300,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title ?? ""),
        trailing: Icon(trailicons, size: 27, color: Colors.green),
        onTap: onpress,
      ),
    );
  }
}
