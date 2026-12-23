
package com.fien.backend.matching;

import org.springframework.stereotype.Component;
import java.time.LocalDate;

@Component
public class MatchingAlgorithm {

    private static final double TITLE_WEIGHT = 0.35;
    private static final double DESCRIPTION_WEIGHT = 0.30;
    private static final double LOCATION_WEIGHT = 0.25;
    private static final double DATE_WEIGHT = 0.10;

    private static final String OTHER_CATEGORY = "Other";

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

    // "Other" means the user could not classify the item, so it is compared with
    // every category and the remaining details decide.
    private boolean areCategoriesCompatible(String lost, String found) {
        if (lost == null || found == null) {
            return false;
        }

        String lostName = lost.trim();
        String foundName = found.trim();

        return lostName.equalsIgnoreCase(foundName)
                || lostName.equalsIgnoreCase(OTHER_CATEGORY)
                || foundName.equalsIgnoreCase(OTHER_CATEGORY);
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

    if (!areCategoriesCompatible(lostCategory, foundCategory)) {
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
