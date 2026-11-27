package com.fundoo.notes.service.impl;

import com.fundoo.notes.service.EmailService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/*
 * Class Name  : EmailServiceImpl
 * Description : Sends OTP and Reminder emails via JavaMailSender (Gmail SMTP).
 * Author      : Asher Mustafa
 * @author Asher
 * Date        : 27/11/2026
 */

@Service
public class EmailServiceImpl implements EmailService {

    private static final Logger logger = LoggerFactory.getLogger(EmailServiceImpl.class);

    private final JavaMailSender mailSender;

    @Value("${spring.mail.username:}")
    private String fromEmail;

    public EmailServiceImpl(JavaMailSender mailSender) {
        this.mailSender = mailSender;
    }

    @Override
    public void sendOtpEmail(String toEmail, String otp) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            if (fromEmail != null && !fromEmail.isBlank()) {
                message.setFrom(fromEmail);
            }
            message.setTo(toEmail);
            message.setSubject("Fundoo Notes - Password Reset OTP");
            message.setText(
                    "Hello,\n\n" +
                    "Your One-Time Password (OTP) for resetting your Fundoo Notes account password is:\n\n" +
                    "  " + otp + "\n\n" +
                    "This OTP is valid for 5 minutes. If you did not request this, please ignore this email.\n\n" +
                    "Best regards,\n" +
                    "Fundoo Notes Team"
            );

            mailSender.send(message);
            logger.info("Password reset OTP email sent successfully to: {}", toEmail);
        } catch (Exception e) {
            logger.error("Failed to send OTP email to {}: {}", toEmail, e.getMessage());
        }
    }

    @Override
    public void sendReminderEmail(String toEmail, String noteTitle, LocalDateTime reminderTime) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            if (fromEmail != null && !fromEmail.isBlank()) {
                message.setFrom(fromEmail);
            }
            message.setTo(toEmail);
            message.setSubject("⏰ Fundoo Notes Reminder: " + noteTitle);

            String formattedTime = reminderTime != null
                    ? reminderTime.format(DateTimeFormatter.ofPattern("MMM dd, yyyy hh:mm a"))
                    : "Scheduled Time";

            message.setText(
                    "Hello,\n\n" +
                    "This is your scheduled Fundoo Notes reminder for:\n\n" +
                    "  Note Title: " + noteTitle + "\n" +
                    "  Scheduled Time: " + formattedTime + "\n\n" +
                    "Best regards,\n" +
                    "Fundoo Notes Team"
            );

            mailSender.send(message);
            logger.info("Reminder email sent successfully to: {}", toEmail);
        } catch (Exception e) {
            logger.error("Failed to send reminder email to {}: {}", toEmail, e.getMessage());
        }
    }
}
