import 'package:flutter/material.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {
        'question': 'How do I find a lawyer?',
        'answer':
            'You can browse all available lawyers on the home page. Click on any lawyer to see their details and contact them.',
      },
      {
        'question': 'How do I request an appointment?',
        'answer':
            'After logging in as a user, you can view lawyer profiles and click "Request Appointment". Choose between online or offline consultation.',
      },
      {
        'question': 'What is the difference between online and offline appointments?',
        'answer':
            'Online appointments are conducted via Google Meet video call. Offline appointments require you to visit the lawyer\'s office at the specified location.',
      },
      {
        'question': 'How do I message a lawyer?',
        'answer':
            'After logging in, you can click on a lawyer\'s profile and select "Message" to start a conversation. You can also share files like images, PDFs, and videos.',
      },
      {
        'question': 'Can I update my profile?',
        'answer':
            'Yes, you can update your profile information and profile picture from the profile section after logging in.',
      },
      {
        'question': 'What should I do if my account is suspended?',
        'answer':
            'If your account is suspended, please contact the admin through the Contact Us form. The admin can unsuspend your account.',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('FAQ')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          return ExpansionTile(
            title: Text(
              faqs[index]['question']!,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(faqs[index]['answer']!),
              ),
            ],
          );
        },
      ),
    );
  }
}

