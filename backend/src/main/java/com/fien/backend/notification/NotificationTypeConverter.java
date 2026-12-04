package com.fien.backend.notification;

import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;

@Converter
public class NotificationTypeConverter
        implements AttributeConverter<NotificationType, String> {

    @Override
    public String convertToDatabaseColumn(NotificationType type) {
        if (type == null) {
            return null;
        }

        return type.name();
    }

    @Override
    public NotificationType convertToEntityAttribute(String value) {
        if (value == null) {
            return null;
        }

        return NotificationType.valueOf(value);
    }
}