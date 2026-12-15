import 'package:crayon_assesment/model/test_drive_model.dart';
import 'package:flutter/material.dart';

class PreviewScreen extends StatelessWidget {
  final TestDriveModel data;

  const PreviewScreen({super.key, required this.data});

  Widget detail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Drive Details'),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Submission Successful!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 8),

            const Text('Here are your submitted details.'),

            const SizedBox(height: 25),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    detail('Name', data.name),
                    const Divider(),
                    detail('Email', data.email),
                    const Divider(),
                    detail('Phone Number', data.phone),
                    const Divider(),
                    detail('Preferred Date', data.date),
                    const Divider(),
                    detail('Latitude', data.latitude.toString()),
                    const Divider(),
                    detail('Longitude', data.longitude.toString()),
                  ],
                ),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Back to Product'),
              ),
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
