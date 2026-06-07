import 'package:baby_shop/services/feedback_services.dart';
import 'package:baby_shop/widget/cart.dart';
import 'package:baby_shop/widget/my_drawer.dart';
import 'package:flutter/material.dart';

class FeedbackScreens extends StatelessWidget {
  FeedbackScreens({super.key});

  final FeedbackServices _feedbackServices = FeedbackServices();
  final GlobalKey<FormState> _myFormfeedbackKey = GlobalKey<FormState>();
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController detailedmessageController =
      TextEditingController();

  submit(BuildContext context) async {
    await _feedbackServices
        .addNewFeedback(subjectController.text, detailedmessageController.text)
        .then((value) {
      clearFeilds();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Thank you! Your feedback has been submitted."),
          backgroundColor: Colors.green,
        ),
      );
    });
  }

  clearFeilds() {
    subjectController.clear();
    detailedmessageController.clear();
  }

  @override
  Widget build(BuildContext context) {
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              Text(
                "Feedback",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                "We value your thoughts. Share your feedback with us.",
                style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
              ),
              SizedBox(height: 25),

              
              Form(
                key: _myFormfeedbackKey,
                child: Column(
                  children: [
                    
                    TextFormField(
                      controller: subjectController,
                      decoration: InputDecoration(
                        hintText: "Subject",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      validator: (input) {
                        if (input!.isEmpty) {
                          return "This field is required";
                        }
                      },
                    ),
                    SizedBox(height: 20),

                    
                    TextFormField(
                      controller: detailedmessageController,
                      decoration: InputDecoration(
                        hintText: "Your Detailed Message...",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      maxLines: 6,
                      validator: (input) {
                        if (input!.isEmpty) {
                          return "This field is required";
                        } else if (input.length < 10) {
                          return "Message must be at least 10 characters long";
                        }
                      },
                    ),
                    SizedBox(height: 30),

                    
                    Center(
                      child: SizedBox(
                        width: 180,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            if (_myFormfeedbackKey.currentState!.validate()) {
                              submit(context);
                            }
                          },
                          child: Text(
                            "Send Feedback",
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
