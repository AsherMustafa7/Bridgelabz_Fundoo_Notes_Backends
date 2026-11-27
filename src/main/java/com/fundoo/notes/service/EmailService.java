package com.fundoo.notes.service;

import java.time.LocalDateTime;

/*
 * Interface Name : EmailService
 * Description    : Defines methods for sending notification emails.
 * Author         : Asher Mustafa
 * @author Asher
 * Date           : 27/11/2026
 */

public interface EmailService {

    void sendOtpEmail(String toEmail, String otp);

    void sendReminderEmail(String toEmail, String noteTitle, LocalDateTime reminderTime);

}
