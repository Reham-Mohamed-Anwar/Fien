
package com.fien.backend.matching;

import org.springframework.stereotype.Service;

import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;

@Service
public class TextSimilarityService {

    public double calculateSimilarity(String text1, String text2) {

        if (text1 == null || text2 == null) {
            return 0.0;
        }

        Set<String> words1 = tokenize(text1);
        Set<String> words2 = tokenize(text2);

        if (words1.isEmpty() || words2.isEmpty()) {
            return 0.0;
        }

        Set<String> intersection = new HashSet<>(words1);
        intersection.retainAll(words2);

        Set<String> union = new HashSet<>(words1);
        union.addAll(words2);

        return (double) intersection.size() / union.size();
    }

    private Set<String> tokenize(String text) {

        String normalized = text
                .toLowerCase(Locale.ROOT)
                .replaceAll("[^\\p{L}\\p{N}]+", " ")
                .trim();

        if (normalized.isEmpty()) {
            return new HashSet<>();
        }

        return new HashSet<>(
                Arrays.asList(normalized.split("\\s+"))
        );
    }
}
