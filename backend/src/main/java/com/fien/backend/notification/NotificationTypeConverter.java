package com.fien.backend.notification;

import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;

@Converter
public class NotificationTypeConverter implements AttributeConverter<NotificationType, String> {

    @Override
    public String convertToDatabaseColumn(NotificationType type) {
        if (type == null) {
            return null;
        }

        return switch (type) {
            case CHAT_MESSAGE -> "NEW_MESSAGE";
            case AI_MATCH -> "AI_MATCH";
            case POST_UPDATE -> "POST_UPDATE";
            case SYSTEM -> "GENERAL";
        };
    }

    @Override
    public NotificationType convertToEntityAttribute(String value) {
        if (value == null) {
            return null;
        }

        return switch (value) {
            case "NEW_MESSAGE" -> NotificationType.CHAT_MESSAGE;
            case "AI_MATCH" -> NotificationType.AI_MATCH;
            case "POST_UPDATE" -> NotificationType.POST_UPDATE;
            case "GENERAL" -> NotificationType.SYSTEM;
            default -> throw new IllegalArgumentException("Unknown notification type: " + value);
        };
    }
}