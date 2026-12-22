package com.fien.backend.post;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import com.fien.backend.category.Category;
import com.fien.backend.category.CategoryRepository;
import com.fien.backend.location.Location;
import com.fien.backend.location.LocationRepository;
import com.fien.backend.post.dto.CreatePostRequest;
import com.fien.backend.post.dto.PostResponse;
import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

// UNIT TESTS: every repository is a Mockito mock, so nothing is saved in a real database.
// They only prove that PostService contains the right logic.
class PostServiceTest {

    private final PostRepository postRepository = mock(PostRepository.class);
    private final UserRepository userRepository = mock(UserRepository.class);
    private final CategoryRepository categoryRepository = mock(CategoryRepository.class);
    private final LocationRepository locationRepository = mock(LocationRepository.class);

    private PostService postService;

    private NormalUser owner;
    private Category category;
    private Location damanhur;
    private Location alexandria;

    @BeforeEach
    void setUp() {
        postService = new PostService(
                postRepository, userRepository, categoryRepository, locationRepository);

        owner = new NormalUser();
        owner.setEmail("sara@test.com");
        owner.setUserName("Sara");
        ReflectionTestUtils.setField(owner, "userId", 1L);

        category = new Category();
        category.setCategoryName("Phone");
        ReflectionTestUtils.setField(category, "categoryId", 2L);

        damanhur = makeLocation(10L, "البحيرة", "دمنهور");
        alexandria = makeLocation(20L, "الإسكندرية", "قسم المنتزة");

        when(userRepository.findByEmail("sara@test.com")).thenReturn(Optional.of(owner));
        when(categoryRepository.findById(2L)).thenReturn(Optional.of(category));
        when(locationRepository.findById(10L)).thenReturn(Optional.of(damanhur));
        when(locationRepository.findById(20L)).thenReturn(Optional.of(alexandria));

        // save() returns the same post that it receives
        when(postRepository.save(any(Post.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));
    }

    // ---------- helpers ----------

    private Location makeLocation(Long id, String governorate, String city) {
        Location location = new Location();
        ReflectionTestUtils.setField(location, "id", id);
        location.setGovernorate(governorate);
        location.setCity(city);
        return location;
    }

    private CreatePostRequest makeRequest(PostType type, Long locationId) {
        CreatePostRequest request = new CreatePostRequest();
        request.setType(type);
        request.setTitle("Black phone");
        request.setDescription("Black phone with a blue case");
        request.setPostDate(LocalDate.of(2026, 12, 1));
        request.setCategoryId(2L);
        request.setLocationId(locationId);
        return request;
    }

    private Post makePost(PostType type, PostStatus status, Location location) {
        Post post = new Post();
        post.setOwner(owner);
        post.setType(type);
        post.setTitle("Black phone");
        post.setPostDate(LocalDate.of(2026, 12, 1));
        post.setCategory(category);
        post.setLocation(location);
        post.setStatus(status);
        return post;
    }

    // ---------- creating posts ----------

    @Test
    void shouldCreateValidLostPost() {
        PostResponse response = postService.createPost(
                makeRequest(PostType.LOST, 10L), "sara@test.com");

        assertEquals(PostType.LOST, response.getType());
        assertEquals("Black phone", response.getTitle());
        assertEquals(PostStatus.PUBLISHED, response.getStatus()); // published directly
        assertEquals(10L, response.getLocationId());
        assertEquals("دمنهور", response.getCity());
        assertEquals("البحيرة", response.getGovernorate());
        assertEquals("Phone", response.getCategoryName());
        verify(postRepository).save(any(Post.class));
    }

    @Test
    void shouldCreateValidFoundPostInAlexandria() {
        PostResponse response = postService.createPost(
                makeRequest(PostType.FOUND, 20L), "sara@test.com");

        assertEquals(PostType.FOUND, response.getType());
        assertEquals(20L, response.getLocationId());
        assertEquals("الإسكندرية", response.getGovernorate());
    }

    @Test
    void shouldSaveThePostWithTheRightOwnerAndLocation() {
        postService.createPost(makeRequest(PostType.LOST, 10L), "sara@test.com");

        org.mockito.ArgumentCaptor<Post> captor =
                org.mockito.ArgumentCaptor.forClass(Post.class);
        verify(postRepository).save(captor.capture());

        Post savedPost = captor.getValue();
        assertEquals(owner, savedPost.getOwner());
        assertEquals(damanhur, savedPost.getLocation());
        assertEquals(category, savedPost.getCategory());
    }

    // ---------- errors ----------

    @Test
    void shouldRejectUnknownUser() {
        IllegalArgumentException error = assertThrows(IllegalArgumentException.class,
                () -> postService.createPost(makeRequest(PostType.LOST, 10L), "nobody@test.com"));

        assertEquals("User not found", error.getMessage());
        verify(postRepository, never()).save(any(Post.class));
    }

    @Test
    void shouldRejectUnknownLocation() {
        IllegalArgumentException error = assertThrows(IllegalArgumentException.class,
                () -> postService.createPost(makeRequest(PostType.LOST, 999L), "sara@test.com"));

        assertEquals("Location not found", error.getMessage());
        verify(postRepository, never()).save(any(Post.class));
    }

    @Test
    void shouldRejectUnknownCategory() {
        CreatePostRequest request = makeRequest(PostType.LOST, 10L);
        request.setCategoryId(999L);

        IllegalArgumentException error = assertThrows(IllegalArgumentException.class,
                () -> postService.createPost(request, "sara@test.com"));

        assertEquals("Category not found", error.getMessage());
    }

    @Test
    void shouldRequireDescriptionForSensitiveCategory() {
        category.setSensitive(true);
        CreatePostRequest request = makeRequest(PostType.LOST, 10L);
        request.setDescription("");

        assertThrows(IllegalArgumentException.class,
                () -> postService.createPost(request, "sara@test.com"));
        verify(postRepository, never()).save(any(Post.class));
    }

    @Test
    void shouldNotHideRepositoryFailures() {
        when(postRepository.save(any(Post.class)))
                .thenThrow(new IllegalStateException("database is down"));

        assertThrows(IllegalStateException.class,
                () -> postService.createPost(makeRequest(PostType.LOST, 10L), "sara@test.com"));
    }

    // ---------- reading posts ----------

    @Test
    void shouldReturnMyPostsWithTheirTypes() {
        when(postRepository.findAllByOwner_UserIdOrderByCreatedAtDesc(1L)).thenReturn(List.of(
                makePost(PostType.LOST, PostStatus.PUBLISHED, damanhur),
                makePost(PostType.FOUND, PostStatus.COMPLETED, alexandria)));

        List<PostResponse> posts = postService.getMyPosts("sara@test.com");

        assertEquals(2, posts.size());
        assertEquals(PostType.LOST, posts.get(0).getType());
        assertEquals(PostType.FOUND, posts.get(1).getType());
    }

    @Test
    void shouldRejectMyPostsForUnknownUser() {
        assertThrows(IllegalArgumentException.class,
                () -> postService.getMyPosts("nobody@test.com"));
    }

    @Test
    void shouldAskOnlyForPublishedAndMatchedPostsInBrowse() {
        when(postRepository.findAllByStatusInOrderByCreatedAtDesc(
                List.of(PostStatus.PUBLISHED, PostStatus.MATCHED)))
                .thenReturn(List.of(makePost(PostType.LOST, PostStatus.PUBLISHED, damanhur)));

        List<PostResponse> posts = postService.getBrowsePosts();

        assertEquals(1, posts.size());
        assertEquals(PostStatus.PUBLISHED, posts.get(0).getStatus());
    }
}
