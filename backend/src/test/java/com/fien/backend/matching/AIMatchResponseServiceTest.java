package com.fien.backend.matching;
import com.fien.backend.notification.NotificationService;

import com.fien.backend.post.Post;
import com.fien.backend.post.PostRepository;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class AIMatchResponseServiceTest {

    private AIMatchRepository matchRepository;
    private AIMatchResponseRepository responseRepository;
    private PostRepository postRepository;
    private AIMatchResponseService service;

    private AIMatch match;

    @BeforeEach
    void setUp() {
        matchRepository = mock(AIMatchRepository.class);
        responseRepository = mock(AIMatchResponseRepository.class);
        postRepository = mock(PostRepository.class);

        service = new AIMatchResponseService(
                matchRepository,
                responseRepository,
                postRepository,
                mock(NotificationService.class)
        );

        match = new AIMatch();
        match.setId(100L);
        match.setLostPostId(1L);
        match.setFoundPostId(2L);
        match.setStatus(MatchStatus.NOTIFIED);

        when(matchRepository.findByIdForUpdate(100L))
                .thenReturn(Optional.of(match));

        when(postRepository.findByPostIdAndOwner_UserId(1L, 10L))
                .thenReturn(Optional.of(mock(Post.class)));

        when(postRepository.findByPostIdAndOwner_UserId(2L, 20L))
                .thenReturn(Optional.of(mock(Post.class)));

        when(responseRepository.findByMatchIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.empty());

        when(responseRepository.saveAndFlush(any(AIMatchResponse.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        when(matchRepository.save(any(AIMatch.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));
    }

    @Test
    void firstConfirmationKeepsMatchNotified() {
        when(responseRepository.countByMatchIdAndResponse(
                100L, AIMatchResponse.ResponseValue.REJECTED
        )).thenReturn(0L);

        when(responseRepository.countByMatchIdAndResponse(
                100L, AIMatchResponse.ResponseValue.CONFIRMED
        )).thenReturn(1L);

        AIMatch result = service.respond(
                100L, 10L, AIMatchResponse.ResponseValue.CONFIRMED
        );

        assertEquals(MatchStatus.NOTIFIED, result.getStatus());
        verify(responseRepository).saveAndFlush(any(AIMatchResponse.class));
        verify(matchRepository).save(match);
    }

    @Test
    void bothConfirmationsSetMatchConfirmed() {
        when(responseRepository.countByMatchIdAndResponse(
                100L, AIMatchResponse.ResponseValue.REJECTED
        )).thenReturn(0L);

        when(responseRepository.countByMatchIdAndResponse(
                100L, AIMatchResponse.ResponseValue.CONFIRMED
        )).thenReturn(2L);

        AIMatch result = service.respond(
                100L, 10L, AIMatchResponse.ResponseValue.CONFIRMED
        );

        assertEquals(MatchStatus.CONFIRMED, result.getStatus());
    }

    @Test
    void oneRejectionSetsMatchRejected() {
        when(responseRepository.countByMatchIdAndResponse(
                100L, AIMatchResponse.ResponseValue.REJECTED
        )).thenReturn(1L);

        when(responseRepository.countByMatchIdAndResponse(
                100L, AIMatchResponse.ResponseValue.CONFIRMED
        )).thenReturn(0L);

        AIMatch result = service.respond(
                100L, 10L, AIMatchResponse.ResponseValue.REJECTED
        );

        assertEquals(MatchStatus.REJECTED, result.getStatus());
    }

    @Test
    void userWhoOwnsNeitherPostCannotRespond() {
        when(postRepository.findByPostIdAndOwner_UserId(1L, 99L))
                .thenReturn(Optional.empty());

        when(postRepository.findByPostIdAndOwner_UserId(2L, 99L))
                .thenReturn(Optional.empty());

        assertThrows(
                SecurityException.class,
                () -> service.respond(
                        100L, 99L, AIMatchResponse.ResponseValue.CONFIRMED
                )
        );

        verify(responseRepository, never()).saveAndFlush(any());
    }

    @Test
    void sameResponseIsIdempotent() {
        AIMatchResponse existing = new AIMatchResponse();
        existing.setMatchId(100L);
        existing.setUserId(10L);
        existing.setResponse(AIMatchResponse.ResponseValue.CONFIRMED);

        when(responseRepository.findByMatchIdAndUserId(100L, 10L))
                .thenReturn(Optional.of(existing));

        AIMatch result = service.respond(
                100L, 10L, AIMatchResponse.ResponseValue.CONFIRMED
        );

        assertEquals(MatchStatus.NOTIFIED, result.getStatus());
        verify(responseRepository, never()).saveAndFlush(any());
    }

    @Test
    void changingPreviouslySubmittedResponseIsRejected() {
        AIMatchResponse existing = new AIMatchResponse();
        existing.setMatchId(100L);
        existing.setUserId(10L);
        existing.setResponse(AIMatchResponse.ResponseValue.CONFIRMED);

        when(responseRepository.findByMatchIdAndUserId(100L, 10L))
                .thenReturn(Optional.of(existing));

        assertThrows(
                IllegalStateException.class,
                () -> service.respond(
                        100L, 10L, AIMatchResponse.ResponseValue.REJECTED
                )
        );

        verify(responseRepository, never()).saveAndFlush(any());
    }

    @Test
    void missingMatchIsRejected() {
        when(matchRepository.findByIdForUpdate(999L)).thenReturn(Optional.empty());

        assertThrows(
                IllegalArgumentException.class,
                () -> service.respond(
                        999L, 10L, AIMatchResponse.ResponseValue.CONFIRMED
                )
        );
    }
}
