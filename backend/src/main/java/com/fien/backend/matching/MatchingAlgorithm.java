
package com.fien.backend.matching;

import org.springframework.stereotype.Component;
import java.time.LocalDate;

@Component
public class MatchingAlgorithm {

    private static final double TITLE_WEIGHT = 0.35;
    private static final double DESCRIPTION_WEIGHT = 0.30;
    private static final double LOCATION_WEIGHT = 0.25;
    private static final double DATE_WEIGHT = 0.10;

    private final TextSimilarityService textSimilarityService;
    private final LocationSimilarityService locationSimilarityService;
    private final DateSimilarityService dateSimilarityService;

    public MatchingAlgorithm(
            TextSimilarityService textSimilarityService,
            LocationSimilarityService locationSimilarityService,
            DateSimilarityService dateSimilarityService) {

        this.textSimilarityService = textSimilarityService;
        this.locationSimilarityService = locationSimilarityService;
        this.dateSimilarityService = dateSimilarityService;
    }

    public double calculateScore(
            double titleSimilarity,
            double descriptionSimilarity,
            double locationSimilarity,
            double dateSimilarity) {

        validateSimilarity(titleSimilarity);
        validateSimilarity(descriptionSimilarity);
        validateSimilarity(locationSimilarity);
        validateSimilarity(dateSimilarity);

        double score =
                (titleSimilarity * TITLE_WEIGHT)
                + (descriptionSimilarity * DESCRIPTION_WEIGHT)
                + (locationSimilarity * LOCATION_WEIGHT)
                + (dateSimilarity * DATE_WEIGHT);

        return score * 100;
    }

    public double calculateTextScore(
            String lostTitle,
            String foundTitle,
            String lostDescription,
            String foundDescription,
            double locationSimilarity,
            double dateSimilarity) {

        double titleSimilarity =
                textSimilarityService.calculateSimilarity(lostTitle, foundTitle);

        double descriptionSimilarity =
                textSimilarityService.calculateSimilarity(
                        lostDescription, foundDescription);

        return calculateScore(
                titleSimilarity,
                descriptionSimilarity,
                locationSimilarity,
                dateSimilarity);
    }

    public double calculateMatchScore(
            String lostTitle,
            String foundTitle,
            String lostDescription,
            String foundDescription,
            String lostLocation,
            String foundLocation,
            LocalDate lostDate,
            LocalDate foundDate) {

        double titleSimilarity =
                textSimilarityService.calculateSimilarity(lostTitle, foundTitle);

        double descriptionSimilarity =
                textSimilarityService.calculateSimilarity(
                        lostDescription, foundDescription);

        double locationSimilarity =
                locationSimilarityService.calculateLocationSimilarity(
                        lostLocation, foundLocation);

        double dateSimilarity =
                dateSimilarityService.calculateDateSimilarity(
                        lostDate, foundDate);

        return calculateScore(
                titleSimilarity,
                descriptionSimilarity,
                locationSimilarity,
                dateSimilarity);
    }

    private void validateSimilarity(double similarity) {
        if (!Double.isFinite(similarity) || similarity < 0 || similarity > 1) {
            throw new IllegalArgumentException(
                    "Similarity must be between 0 and 1");
        }
    }

public double calculateMatchScoreWithCategory(
        String lostCategory,
        String foundCategory,
        String lostTitle,
        String foundTitle,
        String lostDescription,
        String foundDescription,
        String lostLocation,
        String foundLocation,
        LocalDate lostDate,
        LocalDate foundDate) {

    if (lostCategory == null || foundCategory == null
            || !lostCategory.trim().equalsIgnoreCase(foundCategory.trim())) {
        return 0.0;
    }

    return calculateMatchScore(
            lostTitle,
            foundTitle,
            lostDescription,
            foundDescription,
            lostLocation,
            foundLocation,
            lostDate,
            foundDate
    );
}

}
