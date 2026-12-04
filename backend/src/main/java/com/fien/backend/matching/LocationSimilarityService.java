
package com.fien.backend.matching;

import org.springframework.stereotype.Service;

@Service
public class LocationSimilarityService {

    private final TextSimilarityService textSimilarityService;

    public LocationSimilarityService(
            TextSimilarityService textSimilarityService) {
        this.textSimilarityService = textSimilarityService;
    }

    public double calculateLocationSimilarity(
            String lostLocation,
            String foundLocation) {

        if (lostLocation == null || foundLocation == null) {
            return 0.0;
        }

        return textSimilarityService.calculateSimilarity(
                lostLocation,
                foundLocation
        );
    }
}
