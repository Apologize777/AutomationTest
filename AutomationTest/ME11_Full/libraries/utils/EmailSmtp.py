
# email_alert.py
import smtplib
from email.mime.text import MIMEText
from email.header import Header
import time

class EmailSmtp:
    def __init__(self, smtp_server = "smtp.126.com" , smtp_port = 465, username= 'manuall@126.com'):
        self.smtp_server = smtp_server
        self.smtp_port = smtp_port
        self.username = username
        self.auth_code= 'KMdwP38FwWFE8aE4'
        self.sender= 'manuall@126.com'
        self.recipient = 'gmn_sxd8nedsz@dingtalk.com'
   # email_alert_126.py

    def send_email(self, subject='',body=''):
        msg = MIMEText(body, 'plain', 'utf-8')
        msg['From'] = self.sender
        msg['To'] = self.recipient
        msg['Subject'] = subject
        
        with smtplib.SMTP_SSL("smtp.126.com", 465) as server:
            server.login(self.sender, self.auth_code)
            time.sleep(2)
            server.sendmail(self.sender, [self.recipient], msg.as_string())
            print("Email sent successfully.")
if __name__ == "__main__":
    email = EmailSmtp()
    print(email.send_email("Test Subject", "This is a test email body."))
    print("Email sent successfully.")