package com.fien.backend.user;

/** One written form per phone number, so the same number always matches. */
final class PhoneNumbers {

    // An Egyptian mobile number, or an international number with its code.
    private static final String VALID = "01[0125]\\d{8}|\\+[1-9]\\d{7,14}";

    private PhoneNumbers() {
    }

    /** Returns the number without separators, or null when there is none. */
    static String normalize(String input) {

        if (input == null || input.isBlank()) {
            return null;
        }

        StringBuilder digits = new StringBuilder();

        for (char c : input.trim().toCharArray()) {
            if (Character.isDigit(c)) {
                // Also turns Arabic digits into 0-9.
                digits.append(Character.digit(c, 10));
            } else if (" -().".indexOf(c) < 0) {
                digits.append(c);
            }
        }

        return digits.toString()
                .replaceFirst("^00", "+")
                .replaceFirst("^\\+?20(?=1\\d{9}$)", "0");
    }

    static String requireValid(String input) {

        String phone = normalize(input);

        if (phone != null && !phone.matches(VALID)) {
            throw new IllegalArgumentException(
                    "Please provide a valid phone number");
        }

        return phone;
    }
}
