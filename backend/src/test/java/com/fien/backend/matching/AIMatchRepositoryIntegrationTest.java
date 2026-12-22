
package com.fien.backend.matching;

import static org.junit.jupiter.api.Assertions.*;

import java.util.Optional;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;

import org.springframework.dao.DataIntegrityViolationException;

@DataJpaTest(properties = {
    "spring.datasource.url=jdbc:h2:mem:aimatchdb;DB_CLOSE_DELAY=-1",
    "spring.datasource.driver-class-name=org.h2.Driver",
    "spring.datasource.username=sa",
    "spring.datasource.password=", 
    "spring.flyway.enabled=false",

    "spring.jpa.hibernate.ddl-auto=create-drop",
    "spring.jpa.database-platform=org.hibernate.dialect.H2Dialect",

    "spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.H2Dialect",
    "spring.jpa.properties.hibernate.default_schema=PUBLIC"
})
class AIMatchRepositoryIntegrationTest {

    @Autowired
    private AIMatchRepository aiMatchRepository;

    @Test
    void shouldSaveAndFindMatchByLostAndFoundPostIds() {

        AIMatch match = new AIMatch();
        match.setLostPostId(1L);
        match.setFoundPostId(2L);
        match.setConfidenceScore(85.0);
        match.setStrength(MatchStrength.STRONG);
        match.setStatus(MatchStatus.PENDING);

        AIMatch savedMatch = aiMatchRepository.saveAndFlush(match);

        Optional<AIMatch> result =
                aiMatchRepository.findByLostPostIdAndFoundPostId(1L, 2L);

        assertTrue(result.isPresent());
        assertEquals(savedMatch.getId(), result.get().getId());
        assertEquals(85.0, result.get().getConfidenceScore());
        assertEquals(MatchStrength.STRONG, result.get().getStrength());
        assertEquals(MatchStatus.PENDING, result.get().getStatus());
    }

    @Test
    void shouldPreventDuplicateMatchForSamePosts() {

        AIMatch firstMatch = new AIMatch();
        firstMatch.setLostPostId(10L);
        firstMatch.setFoundPostId(20L);
        firstMatch.setConfidenceScore(90.0);
        firstMatch.setStrength(MatchStrength.STRONG);
        firstMatch.setStatus(MatchStatus.PENDING);

        aiMatchRepository.saveAndFlush(firstMatch);

        AIMatch duplicateMatch = new AIMatch();
        duplicateMatch.setLostPostId(10L);
        duplicateMatch.setFoundPostId(20L);
        duplicateMatch.setConfidenceScore(75.0);
        duplicateMatch.setStrength(MatchStrength.POSSIBLE);
        duplicateMatch.setStatus(MatchStatus.PENDING);

        assertThrows(
                DataIntegrityViolationException.class,
                () -> aiMatchRepository.saveAndFlush(duplicateMatch)
        );
    }
}
