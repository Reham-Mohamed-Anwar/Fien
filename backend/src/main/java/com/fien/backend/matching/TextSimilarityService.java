
package com.fien.backend.matching;

import org.springframework.stereotype.Service;

import java.text.Normalizer;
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

        Set<String> words1 = tokenize(normalize(text1));
        Set<String> words2 = tokenize(normalize(text2));

        if (words1.isEmpty() || words2.isEmpty()) {
            return 0.0;
        }

        Set<String> intersection = new HashSet<>(words1);
        intersection.retainAll(words2);

        if (intersection.isEmpty()) {
            return 0.0;
        }

        Set<String> union = new HashSet<>(words1);
        union.addAll(words2);

        return (double) intersection.size() / union.size();
    }

    private String normalize(String text) {

        String normalized = Normalizer.normalize(
                text.toLowerCase(Locale.ROOT),
                Normalizer.Form.NFKC
        );

        normalized = normalized
                .replace('أ', 'ا')
                .replace('إ', 'ا')
                .replace('آ', 'ا')
                .replace('ى', 'ي')
                .replace('ة', 'ه');

        normalized = normalized.replaceAll(
                "[\\u064B-\\u065F\\u0670]",
                ""
        );

        return normalized
                .replaceAll("[^\\p{L}\\p{N}]+", " ")
                .trim()
                .replaceAll("\\s+", " ");
    }

    private Set<String> tokenize(String text) {

        if (text.isEmpty()) {
            return new HashSet<>();
        }

        return new HashSet<>(
                Arrays.asList(text.split("\\s+"))
        );
    }
}
