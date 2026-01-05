# Gmail SMTP Configuration Guide for My Legal Advisor

## ⚠️ Important Notice for Flutter Web Applications

**Gmail SMTP uses raw TCP sockets which are NOT supported in Flutter Web.** The mailer package will work for:
- ✅ Android apps
- ✅ iOS apps  
- ✅ Windows desktop apps
- ✅ macOS desktop apps
- ✅ Linux desktop apps
- ❌ Web applications (will fail with socket errors)

For Flutter Web apps, you need to use one of these alternatives:
1. **EmailJS** (HTTP-based, free tier available) - Already configured in your previous setup
2. **SendGrid API** (HTTP-based, free tier available)
3. **Firebase Cloud Functions** (Serverless email sending)
4. **Your own backend API** (e.g., Node.js, PHP server that sends emails)

---

## Gmail SMTP Setup (For Mobile/Desktop Apps Only)

### Step 1: Enable 2-Factor Authentication

1. Go to your Google Account: https://myaccount.google.com/
2. Navigate to **Security**
3. Under "Signing in to Google", click **2-Step Verification**
4. Follow the prompts to enable 2FA (you'll need your phone)

### Step 2: Generate App Password

1. After enabling 2FA, go back to **Security** settings
2. Under "Signing in to Google", click **App passwords**
   - If you don't see this option, make sure 2FA is enabled first
3. At the bottom, click **Select app** → Choose **Mail**
4. Click **Select device** → Choose **Other (Custom name)**
5. Enter a name like "My Legal Advisor App"
6. Click **Generate**
7. **Copy the 16-character password** (it looks like: `abcd efgh ijkl mnop`)
8. Store this password securely - you won't be able to see it again!

### Step 3: Update Your Flutter App

The email service is already configured in `lib/services/email_service.dart`:

```dart
class EmailService {
  // Gmail SMTP configuration
  static const String _username = 'montasir.masrol@gmail.com';
  static const String _password = 'idcw tqov akda eqhd'; // App password
  // ... rest of the code
}
```

**Security Note:** Never commit sensitive credentials to GitHub. Use environment variables or Flutter's `--dart-define` instead:

```yaml
# .env file (add to .gitignore)
GMAIL_USERNAME=your-email@gmail.com
GMAIL_APP_PASSWORD=your-app-password
```

### Step 4: Test Email Sending

Run your app on a **non-web platform** (Android, iOS, Windows, macOS, or Linux):

```bash
flutter run -d windows  # For Windows
flutter run -d android  # For Android
flutter run -d ios      # For iOS
```

Try triggering an email action (like accepting an appointment) and check the console for:
- ✅ "Email sent successfully" 
- ❌ Error messages if something went wrong

---

## Alternative Solutions for Flutter Web

### Option 1: EmailJS (Recommended for Web)

EmailJS is a free service that sends emails via HTTP API (works on web):

1. Sign up at https://www.emailjs.com/ (free tier: 200 emails/month)
2. Add your Gmail account as an email service
3. Create email templates for:
   - Appointment acceptance
   - Appointment rejection
   - Contact form submission
4. Get your Service ID, Template IDs, and Public Key
5. Use the HTTP package (already in your dependencies)

**Your previous EmailJS setup was:**
- Service ID: `service_8vlbvni`
- Public Key: `rY3Xo1hUFqmR2kP9g`

### Option 2: Firebase Cloud Functions

Create a serverless function that sends emails on your behalf:

```bash
firebase init functions
```

Then create a function like:

```javascript
// functions/index.js
const functions = require('firebase-functions');
const nodemailer = require('nodemailer');

exports.sendEmail = functions.https.onCall(async (data, context) => {
  const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
      user: 'your-email@gmail.com',
      pass: 'your-app-password'
    }
  });

  await transporter.sendMail({
    from: 'your-email@gmail.com',
    to: data.toEmail,
    subject: data.subject,
    html: data.htmlBody
  });

  return { success: true };
});
```

Then call it from Flutter:

```dart
final callable = FirebaseFunctions.instance.httpsCallable('sendEmail');
await callable.call({
  'toEmail': 'user@example.com',
  'subject': 'Appointment Confirmed',
  'htmlBody': '<h1>Your appointment is confirmed!</h1>'
});
```

### Option 3: SendGrid HTTP API

SendGrid offers a REST API (web-compatible):

1. Sign up at https://sendgrid.com/ (free tier: 100 emails/day)
2. Create an API key
3. Use Flutter's `http` package to send emails:

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> sendEmailViaSendGrid({
  required String toEmail,
  required String subject,
  required String htmlContent,
}) async {
  const apiKey = 'YOUR_SENDGRID_API_KEY';
  
  final response = await http.post(
    Uri.parse('https://api.sendgrid.com/v3/mail/send'),
    headers: {
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'personalizations': [
        {
          'to': [{'email': toEmail}]
        }
      ],
      'from': {'email': 'your-email@gmail.com'},
      'subject': subject,
      'content': [
        {'type': 'text/html', 'value': htmlContent}
      ]
    }),
  );
  
  if (response.statusCode == 202) {
    print('Email sent successfully!');
  }
}
```

---

## Troubleshooting

### "SocketException: Connection failed" on Web
- **Cause:** Flutter Web doesn't support raw sockets
- **Solution:** Use EmailJS, Firebase Functions, or SendGrid instead

### "Authentication failed" Error
- **Cause:** Wrong app password or 2FA not enabled
- **Solution:** Generate a new app password and double-check it

### Emails Not Arriving
1. Check your spam/junk folder
2. Verify the recipient email address is correct
3. Check Gmail's "Sent" folder to confirm it was sent
4. Review console logs for error messages

### "Less secure app access" Error
- **Old method (no longer works):** Gmail removed "less secure apps" option
- **New method:** Must use app passwords with 2FA enabled

---

## Current Configuration Status

✅ **Gmail Account:** montasir.masrol@gmail.com  
✅ **App Password:** idcw tqov akda eqhd (configured in email_service.dart)  
✅ **Mailer Package:** Added to pubspec.yaml  
⚠️ **Platform Support:** Mobile/Desktop only (NOT web)  

If you want to support web, consider using EmailJS or Firebase Cloud Functions as described above.

---

## Security Best Practices

1. **Never commit credentials to GitHub**
   - Add sensitive files to `.gitignore`
   - Use environment variables or Flutter's `--dart-define`

2. **Rotate app passwords regularly**
   - Generate new app passwords every 6-12 months
   - Revoke old passwords you're no longer using

3. **Limit app password scope**
   - Only use app passwords for automated systems
   - Don't use your main Google password in code

4. **Monitor email activity**
   - Check Gmail's security activity regularly
   - Watch for suspicious login attempts

---

## Need Help?

- **Gmail Help:** https://support.google.com/mail/answer/185833
- **Mailer Package Docs:** https://pub.dev/packages/mailer
- **EmailJS Docs:** https://www.emailjs.com/docs/
- **Firebase Functions:** https://firebase.google.com/docs/functions

---

## Summary

For your Flutter **web app**, Gmail SMTP won't work. You have two options:

1. **Continue with EmailJS** (already set up, works on web)
2. **Build Firebase Cloud Functions** (requires backend setup)

For **mobile/desktop apps**, the current Gmail SMTP setup will work perfectly once you build for those platforms.
