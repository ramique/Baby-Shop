import 'package:baby_shop/services/feedback_services.dart';
import 'package:flutter/material.dart';

class FeedbackAdminScreen extends StatefulWidget {
  const FeedbackAdminScreen({super.key, required this.feedbackid});
  final String feedbackid;

  @override
  State<FeedbackAdminScreen> createState() => FeedbackAdminScreenState();
}

class FeedbackAdminScreenState extends State<FeedbackAdminScreen> {
  final FeedbackServices _feedbackServices = FeedbackServices();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text("Feedbacks"),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        future: _feedbackServices.getfeedbackdata(widget.feedbackid),
        builder: (context, result) {
          if (result.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (!result.hasData || result.data!.isEmpty) {
            return Center(
              child: Text(
                "Feedback not Found",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          } else {
            return ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: result.data!.length,
              itemBuilder: (context, index) {
                var feedback = result.data![index];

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
                            Icon(Icons.feedback, color: Colors.green),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                feedback["subject"],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          feedback["detailedmessage"],
                          style: TextStyle(fontSize: 14, color: Colors.grey[800]),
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
