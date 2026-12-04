
package com.fien.backend.matching;

import org.springframework.stereotype.Service;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

@Service
public class DateSimilarityService {

    public double calculateDateSimilarity(
            LocalDate lostDate,
            LocalDate foundDate) {

        if (lostDate == null || foundDate == null) {
            return 0.0;
        }

        if (foundDate.isBefore(lostDate)) {
            return 0.0;
        }

        long daysDifference = ChronoUnit.DAYS.between(
                lostDate,
                foundDate
        );

        if (daysDifference == 0) {
            return 1.0;
        } else if (daysDifference <= 1) {
            return 0.9;
        } else if (daysDifference <= 3) {
            return 0.7;
        } else if (daysDifference <= 7) {
            return 0.3;
        } else {
            return 0.0;
        }
    }
}
