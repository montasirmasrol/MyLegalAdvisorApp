import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:intl/intl.dart';

class EmailService {
  // Gmail SMTP configuration
  static const String _username = 'montasir.masrol@gmail.com';
  static const String _password = 'idcw tqov akda eqhd'; // App password

  // Format DateTime to readable string
  static String _formatDate(DateTime date) {
    return DateFormat('MMMM dd, yyyy at hh:mm a').format(date);
  }

  static Future<bool> sendOnlineAppointmentEmail({
    required String userEmail,
    required String userName,
    required String lawyerName,
    required DateTime scheduledDate,
    required String googleMeetLink,
  }) async {
    try {
      final smtpServer = gmail(_username, _password);
      
      final message = Message()
        ..from = const Address(_username, 'My Legal Advisor')
        ..recipients.add(userEmail)
        ..subject = 'Online Appointment Confirmed - My Legal Advisor'
        ..html = '''
          <h2>Online Appointment Confirmed</h2>
          <p>Dear $userName,</p>
          <p>Your online appointment has been <strong>accepted</strong> by $lawyerName.</p>
          <p><strong>Details:</strong></p>
          <ul>
            <li>Lawyer: $lawyerName</li>
            <li>Date & Time: ${_formatDate(scheduledDate)}</li>
            <li>Type: Online Consultation</li>
          </ul>
          <p><strong>Google Meet Link:</strong><br>
          <a href="$googleMeetLink">$googleMeetLink</a></p>
          <p>Please join the meeting at the scheduled time using the link above.</p>
          <p>Best regards,<br>My Legal Advisor Team</p>
        ''';

      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('Error sending online appointment email: $e');
      return false;
    }
  }

  static Future<bool> sendOfflineAppointmentEmail({
    required String userEmail,
    required String userName,
    required String lawyerName,
    required DateTime scheduledDate,
    required String location,
  }) async {
    try {
      final smtpServer = gmail(_username, _password);
      
      final message = Message()
        ..from = const Address(_username, 'My Legal Advisor')
        ..recipients.add(userEmail)
        ..subject = 'Appointment Confirmed - My Legal Advisor'
        ..html = '''
          <h2>Appointment Confirmed</h2>
          <p>Dear $userName,</p>
          <p>Your appointment has been <strong>accepted</strong> by $lawyerName.</p>
          <p><strong>Details:</strong></p>
          <ul>
            <li>Lawyer: $lawyerName</li>
            <li>Date & Time: ${_formatDate(scheduledDate)}</li>
            <li>Type: In-Person Meeting</li>
            <li>Location: $location</li>
          </ul>
          <p>Please arrive on time at the specified location.</p>
          <p>Best regards,<br>My Legal Advisor Team</p>
        ''';

      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('Error sending offline appointment email: $e');
      return false;
    }
  }

  static Future<bool> sendAppointmentRejectedEmail({
    required String userEmail,
    required String userName,
    required String lawyerName,
  }) async {
    try {
      final smtpServer = gmail(_username, _password);
      
      final message = Message()
        ..from = const Address(_username, 'My Legal Advisor')
        ..recipients.add(userEmail)
        ..subject = 'Appointment Update - My Legal Advisor'
        ..html = '''
          <h2>Appointment Update</h2>
          <p>Dear $userName,</p>
          <p>Unfortunately, your appointment request has been <strong>declined</strong> by $lawyerName.</p>
          <p>Please feel free to book another appointment or contact another lawyer.</p>
          <p>Best regards,<br>My Legal Advisor Team</p>
        ''';

      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('Error sending rejection email: $e');
      return false;
    }
  }

  static Future<bool> sendContactFormEmail({
    required String senderName,
    required String senderEmail,
    required String subject,
    required String messageContent,
  }) async {
    try {
      final smtpServer = gmail(_username, _password);
      
      final emailMessage = Message()
        ..from = const Address(_username, 'My Legal Advisor')
        ..recipients.add(_username) // Send to admin
        ..subject = 'Contact Form: $subject'
        ..html = '''
          <h2>New Contact Form Message</h2>
          <p><strong>From:</strong> $senderName</p>
          <p><strong>Email:</strong> $senderEmail</p>
          <p><strong>Subject:</strong> $subject</p>
          <p><strong>Message:</strong></p>
          <p>$messageContent</p>
        ''';

      await send(emailMessage, smtpServer);
      return true;
    } catch (e) {
      print('Error sending contact form email: $e');
      return false;
    }
  }
}
