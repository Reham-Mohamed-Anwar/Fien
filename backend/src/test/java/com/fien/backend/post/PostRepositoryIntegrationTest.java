package com.fien.backend.post;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.test.util.ReflectionTestUtils;

import com.fien.backend.category.Category;
import com.fien.backend.category.CategoryRepository;
import com.fien.backend.location.AdministrativeUnit;
import com.fien.backend.location.AdministrativeUnitRepository;
import com.fien.backend.location.AdministrativeUnitType;
import com.fien.backend.location.Location;
import com.fien.backend.location.LocationRepository;
import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import jakarta.persistence.EntityManager;

// REPOSITORY INTEGRATION TESTS: these really save rows and read them back,
// but only in a temporary in-memory H2 database that disappears after the test.
// The real PostgreSQL database is never used.
@DataJpaTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:postdb;DB_CLOSE_DELAY=-1",
        "spring.datasource.driver-class-name=org.h2.Driver",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.jpa.hibernate.ddl-auto=create-drop",
        "spring.jpa.database-platform=org.hibernate.dialect.H2Dialect",
        "spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.H2Dialect",
        "spring.flyway.enabled=false"
})
class PostRepositoryIntegrationTest {

    @Autowired private PostRepository postRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private CategoryRepository categoryRepository;
    @Autowired private LocationRepository locationRepository;
    @Autowired private AdministrativeUnitRepository unitRepository;
    @Autowired private EntityManager entityManager;

    private NormalUser sara;
    private NormalUser omar;
    private Category phone;
    private Location damanhur;   // belongs to unit 510
    private Location alexandria; // belongs to unit 10222 (a district of governorate 2)

    @BeforeEach
    void setUp() {
        sara = saveUser("sara@test.com", "Sara");
        omar = saveUser("omar@test.com", "Omar");

        phone = new Category();
        phone.setCategoryName("Phone");
        phone = categoryRepository.save(phone);

        // Test hierarchy: governorate 5 -> Damanhur 510, governorate 2 -> district 10222
        AdministrativeUnit beheira = saveUnit(5L, "البحيرة", "Beheira", AdministrativeUnitType.GOVERNORATE, null);
        AdministrativeUnit damanhurUnit = saveUnit(510L, "دمنهور", "Damanhur", AdministrativeUnitType.MARKAZ_AND_CITY, beheira);
        AdministrativeUnit alexandriaGov = saveUnit(2L, "الإسكندرية", "Alexandria", AdministrativeUnitType.GOVERNORATE, null);
        AdministrativeUnit muntazah = saveUnit(10222L, "قسم المنتزة", "Muntazah", AdministrativeUnitType.QISM, alexandriaGov);

        damanhur = saveLocation("البحيرة", "دمنهور", damanhurUnit);
        alexandria = saveLocation("الإسكندرية", "قسم المنتزة", muntazah);
    }

    // ---------- helpers ----------

    private NormalUser saveUser(String email, String name) {
        NormalUser user = new NormalUser();
        user.setEmail(email);
        user.setUserName(name);
        user.setPasswordHash("not-a-real-hash");
        return userRepository.save(user);
    }

    // AdministrativeUnit has no setters (it is read-only data),
    // so the tests fill its private fields with ReflectionTestUtils.
    private AdministrativeUnit saveUnit(
            Long id, String nameAr, String nameEn, AdministrativeUnitType type, AdministrativeUnit parent) {
        AdministrativeUnit unit = new AdministrativeUnit();
        ReflectionTestUtils.setField(unit, "id", id);
        ReflectionTestUtils.setField(unit, "nameAr", nameAr);
        ReflectionTestUtils.setField(unit, "nameEn", nameEn);
        ReflectionTestUtils.setField(unit, "unitType", type);
        ReflectionTestUtils.setField(unit, "parent", parent);
        return unitRepository.save(unit);
    }

    private Location saveLocation(String governorate, String city, AdministrativeUnit unit) {
        Location location = new Location();
        location.setGovernorate(governorate);
        location.setCity(city);
        location.setAdministrativeUnit(unit);
        return locationRepository.save(location);
    }

    private Post savePost(NormalUser owner, PostType type, PostStatus status, Location location) {
        Post post = new Post();
        post.setOwner(owner);
        post.setType(type);
        post.setTitle("Black phone");
        post.setPostDate(LocalDate.of(2026, 12, 1));
        post.setCategory(phone);
        post.setLocation(location);
        post.setStatus(status);
        return postRepository.save(post);
    }

    // ---------- tests ----------

    @Test
    void shouldSaveAndFindPostById() {
        Post saved = savePost(sara, PostType.LOST, PostStatus.PUBLISHED, damanhur);

        entityManager.flush();
        entityManager.clear(); // forget the object, so the next find really reads the database

        Optional<Post> found = postRepository.findById(saved.getPostId());

        assertTrue(found.isPresent());
        assertEquals(PostType.LOST, found.get().getType());
        assertEquals("Black phone", found.get().getTitle());
        assertEquals(sara.getUserId(), found.get().getOwner().getUserId());
        assertEquals(damanhur.getId(), found.get().getLocation().getId());
        assertEquals(510L, found.get().getLocation().getAdministrativeUnit().getId());
    }

    @Test
    void shouldReturnNothingForUnknownPostId() {
        assertTrue(postRepository.findById(9999L).isEmpty());
    }

    @Test
    void shouldCountLostAndFoundPostsSeparately() {
        savePost(sara, PostType.LOST, PostStatus.PUBLISHED, damanhur);
        savePost(sara, PostType.LOST, PostStatus.PUBLISHED, damanhur);
        savePost(omar, PostType.FOUND, PostStatus.PUBLISHED, damanhur);

        assertEquals(2, postRepository.countByType(PostType.LOST));
        assertEquals(1, postRepository.countByType(PostType.FOUND));
    }

    @Test
    void shouldReturnOnlyPostsOfTheOwner() {
        savePost(sara, PostType.LOST, PostStatus.PUBLISHED, damanhur);
        savePost(omar, PostType.FOUND, PostStatus.PUBLISHED, damanhur);

        List<Post> saraPosts =
                postRepository.findAllByOwner_UserIdOrderByCreatedAtDesc(sara.getUserId());

        assertEquals(1, saraPosts.size());
        assertEquals(PostType.LOST, saraPosts.get(0).getType());
    }

    @Test
    void shouldFindPostByIdOnlyForItsOwner() {
        Post saved = savePost(sara, PostType.LOST, PostStatus.PUBLISHED, damanhur);

        assertTrue(postRepository
                .findByPostIdAndOwner_UserId(saved.getPostId(), sara.getUserId()).isPresent());
        assertTrue(postRepository
                .findByPostIdAndOwner_UserId(saved.getPostId(), omar.getUserId()).isEmpty());
    }

    @Test
    void shouldFilterPostsByStatus() {
        savePost(sara, PostType.LOST, PostStatus.COMPLETED, damanhur);
        savePost(sara, PostType.LOST, PostStatus.PUBLISHED, damanhur);
        savePost(sara, PostType.FOUND, PostStatus.MATCHED, damanhur);
        savePost(sara, PostType.FOUND, PostStatus.COMPLETED, damanhur);

        List<Post> browse = postRepository.findAllByStatusInOrderByCreatedAtDesc(
                List.of(PostStatus.PUBLISHED, PostStatus.MATCHED));

        assertEquals(2, browse.size());
        assertEquals(2, postRepository.countByStatus(PostStatus.COMPLETED));
    }

    @Test
    void shouldFilterPostsByLocationUnit() {
        savePost(sara, PostType.LOST, PostStatus.PUBLISHED, damanhur);
        savePost(omar, PostType.FOUND, PostStatus.PUBLISHED, alexandria);

        List<PostStatus> visible = List.of(PostStatus.PUBLISHED, PostStatus.MATCHED);

        // only Damanhur's unit id (510)
        assertEquals(1, postRepository.countByLocation_AdministrativeUnit_IdInAndTypeAndStatusIn(
                List.of(510L), PostType.LOST, visible));
        assertEquals(0, postRepository.countByLocation_AdministrativeUnit_IdInAndTypeAndStatusIn(
                List.of(510L), PostType.FOUND, visible));

        // only the Alexandria district (10222)
        assertEquals(1, postRepository.countByLocation_AdministrativeUnit_IdInAndTypeAndStatusIn(
                List.of(10222L), PostType.FOUND, visible));
    }

    @Test
    void shouldReturnOnlyTheFiveNewestPostsOfAnArea() {
        for (int i = 0; i < 7; i++) {
            savePost(sara, PostType.LOST, PostStatus.PUBLISHED, damanhur);
        }

        List<Post> recent = postRepository
                .findTop5ByLocation_AdministrativeUnit_IdInAndStatusInOrderByCreatedAtDesc(
                        List.of(510L), List.of(PostStatus.PUBLISHED));

        assertEquals(5, recent.size());
    }
}
