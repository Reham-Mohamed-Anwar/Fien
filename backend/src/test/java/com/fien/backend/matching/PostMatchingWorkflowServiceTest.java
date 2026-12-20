
package com.fien.backend.matching;

import com.fien.backend.category.Category;
import com.fien.backend.location.Location;
import com.fien.backend.notification.NotificationService;
import com.fien.backend.notification.NotificationType;
import com.fien.backend.post.Post;
import com.fien.backend.post.PostRepository;
import com.fien.backend.post.PostStatus;
import com.fien.backend.post.PostType;
import com.fien.backend.user.NormalUser;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import org.springframework.test.util.ReflectionTestUtils;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class PostMatchingWorkflowServiceTest {

    @Mock
    private PostRepository postRepository;

    @Mock
    private AIMatchRepository aiMatchRepository;

    @Mock
    private MatchingService matchingService;

    @Mock
    private NotificationService notificationService;

    @InjectMocks
    private PostMatchingWorkflowService workflowService;

    private Post lostPost;
    private Post foundPost;

    @BeforeEach
    void setUp() {
        lostPost = createPost(
                1L, 10L, PostType.LOST, "Lost Phone"
        );

        foundPost = createPost(
                2L, 20L, PostType.FOUND, "Found Phone"
        );
    }

    // 1. Null post must be rejected.

    @Test
    void processNewPost_nullPost_throwsException() {

        assertThrows(
                IllegalArgumentException.class,
                () -> workflowService.processNewPost(null)
        );

        verifyNoInteractions(postRepository);
    }

    // 2. Post without ID must be rejected.

    @Test
    void processNewPost_unsavedPost_throwsException() {

        Post post = createPost(
                null, 10L, PostType.LOST, "Lost Phone"
        );

        assertThrows(
                IllegalArgumentException.class,
                () -> workflowService.processNewPost(post)
        );

        verifyNoInteractions(postRepository);
    }

    // 3. No candidates: the new post should be published.

    @Test
    void processNewPost_noCandidates_publishesNewPost() {

        when(postRepository
                .findAllByTypeAndStatusInAndPostIdNotOrderByCreatedAtDesc(
                        eq(PostType.FOUND),
                        anyList(),
                        eq(1L)
                ))
                .thenReturn(List.of());

        workflowService.processNewPost(lostPost);

        assertEquals(
                PostStatus.PUBLISHED,
                lostPost.getStatus()
        );

        verify(postRepository).save(lostPost);

        verifyNoInteractions(aiMatchRepository);
        verifyNoInteractions(matchingService);
        verifyNoInteractions(notificationService);
    }

    // 4. Posts belonging to the same owner must be ignored.

    @Test
    void processNewPost_sameOwnerCandidate_isIgnored() {

        foundPost = createPost(
                2L, 10L, PostType.FOUND, "Found Phone"
        );

        when(postRepository
                .findAllByTypeAndStatusInAndPostIdNotOrderByCreatedAtDesc(
                        eq(PostType.FOUND),
                        anyList(),
                        eq(1L)
                ))
                .thenReturn(List.of(foundPost));

        workflowService.processNewPost(lostPost);

        assertEquals(
                PostStatus.PUBLISHED,
                lostPost.getStatus()
        );

        verifyNoInteractions(aiMatchRepository);
        verifyNoInteractions(matchingService);
        verifyNoInteractions(notificationService);
    }

    // 5. Existing pending match keeps the new post published.

    @Test
    void processNewPost_existingPendingMatch_keepsPostPublished() {

        AIMatch existingMatch = new AIMatch();
        existingMatch.setStatus(MatchStatus.PENDING);

        when(postRepository
                .findAllByTypeAndStatusInAndPostIdNotOrderByCreatedAtDesc(
                        eq(PostType.FOUND),
                        anyList(),
                        eq(1L)
                ))
                .thenReturn(List.of(foundPost));

        when(aiMatchRepository.findByLostPostIdAndFoundPostId(
                1L, 2L
        )).thenReturn(Optional.of(existingMatch));

        workflowService.processNewPost(lostPost);

        assertEquals(
                PostStatus.PUBLISHED,
                lostPost.getStatus()
        );

        assertEquals(
                PostStatus.PUBLISHED,
                foundPost.getStatus()
        );

        verifyNoInteractions(matchingService);
        verifyNoInteractions(notificationService);
    }

    // 6. A qualified match keeps both posts published and sends notifications.

    @Test
    void processNewPost_qualifiedMatch_keepsPostsPublishedAndNotifiesOwners() {

        AIMatch newMatch = new AIMatch();
        newMatch.setId(30L);

        when(postRepository
                .findAllByTypeAndStatusInAndPostIdNotOrderByCreatedAtDesc(
                        eq(PostType.FOUND),
                        anyList(),
                        eq(1L)
                ))
                .thenReturn(List.of(foundPost));

        when(aiMatchRepository.findByLostPostIdAndFoundPostId(
                1L, 2L
        )).thenReturn(Optional.empty());

        when(matchingService.calculateMatchScore(
                anyString(),
                anyString(),
                anyString(),
                anyString(),
                any(),
                any(),
                anyString(),
                anyString(),
                any(LocalDate.class),
                any(LocalDate.class)
        )).thenReturn(0.95);

        when(matchingService.saveMatchIfQualified(
                eq(1L),
                eq(2L),
                eq(0.95)
        )).thenReturn(Optional.of(newMatch));

        workflowService.processNewPost(lostPost);

        assertEquals(
                PostStatus.PUBLISHED,
                lostPost.getStatus()
        );

        assertEquals(
                PostStatus.PUBLISHED,
                foundPost.getStatus()
        );

        assertEquals(
                MatchStatus.NOTIFIED,
                newMatch.getStatus()
        );

        verify(notificationService).createNotification(
                eq(10L),
                eq(1L),
                eq(30L),
                anyString(),
                eq(NotificationType.AI_MATCH)
        );

        verify(notificationService).createNotification(
                eq(20L),
                eq(2L),
                eq(30L),
                anyString(),
                eq(NotificationType.AI_MATCH)
        );

        verify(aiMatchRepository).save(newMatch);
        verify(postRepository).save(lostPost);
    }

    // 7. Rejected existing matches are not recreated.

    @Test
    void processNewPost_existingRejectedMatch_publishesNewPost() {

        AIMatch rejectedMatch = new AIMatch();
        rejectedMatch.setStatus(MatchStatus.REJECTED);

        when(postRepository
                .findAllByTypeAndStatusInAndPostIdNotOrderByCreatedAtDesc(
                        eq(PostType.FOUND),
                        anyList(),
                        eq(1L)
                ))
                .thenReturn(List.of(foundPost));

        when(aiMatchRepository.findByLostPostIdAndFoundPostId(
                1L, 2L
        )).thenReturn(Optional.of(rejectedMatch));

        workflowService.processNewPost(lostPost);

        assertEquals(
                PostStatus.PUBLISHED,
                lostPost.getStatus()
        );

        verifyNoInteractions(matchingService);
        verifyNoInteractions(notificationService);
    }

    // Helper methods

    private Post createPost(
            Long postId,
            Long userId,
            PostType type,
            String title
    ) {

        NormalUser owner = new NormalUser();

        ReflectionTestUtils.setField(
                owner, "userId", userId
        );

        Category category = new Category();
        category.setCategoryName("Electronics");

        Location location = new Location();
        location.setGovernorate("Beheira");
        location.setCity("Damanhur");
        location.setStreet("Main Street");
        location.setLandmark("University");

        Post post = new Post();

        ReflectionTestUtils.setField(
                post, "postId", postId
        );

        post.setOwner(owner);
        post.setType(type);
        post.setTitle(title);
        post.setDescription("Test description");
        post.setCategory(category);
        post.setLocation(location);
        post.setPostDate(LocalDate.now());
        post.setStatus(PostStatus.PUBLISHED);

        return post;
    }
}
