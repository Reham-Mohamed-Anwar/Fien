package com.fien.backend.stats;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.LocalDate;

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
import com.fien.backend.post.Post;
import com.fien.backend.post.PostRepository;
import com.fien.backend.post.PostStatus;
import com.fien.backend.post.PostType;
import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

// Tests the EXISTING NearbyStatsService with a temporary in-memory H2 database.
// Test data:
//   Beheira (5)    -> Damanhur (510)
//   Alexandria (2) -> two districts: Muntazah (10222) and Al Raml (10066)
@DataJpaTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:statsdb;DB_CLOSE_DELAY=-1",
        "spring.datasource.driver-class-name=org.h2.Driver",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.jpa.hibernate.ddl-auto=create-drop",
        "spring.jpa.database-platform=org.hibernate.dialect.H2Dialect",
        "spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.H2Dialect",
        "spring.flyway.enabled=false"
})
class NearbyStatsServiceTest {

    @Autowired private PostRepository postRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private CategoryRepository categoryRepository;
    @Autowired private LocationRepository locationRepository;
    @Autowired private AdministrativeUnitRepository unitRepository;

    private NearbyStatsService statsService;
    private NormalUser user;
    private Category category;

    @BeforeEach
    void setUp() {
        statsService = new NearbyStatsService(postRepository, unitRepository);

        user = new NormalUser();
        user.setEmail("sara@test.com");
        user.setUserName("Sara");
        user.setPasswordHash("not-a-real-hash");
        user = userRepository.save(user);

        category = new Category();
        category.setCategoryName("Phone");
        category = categoryRepository.save(category);

        AdministrativeUnit beheira = saveUnit(5L, "البحيرة", "Beheira", AdministrativeUnitType.GOVERNORATE, null);
        saveUnit(510L, "دمنهور", "Damanhur", AdministrativeUnitType.MARKAZ_AND_CITY, beheira);
        AdministrativeUnit alexandria = saveUnit(2L, "الإسكندرية", "Alexandria", AdministrativeUnitType.GOVERNORATE, null);
        saveUnit(10222L, "قسم المنتزة", "Muntazah", AdministrativeUnitType.QISM, alexandria);
        saveUnit(10066L, "قسم أول الرمل", "Al Raml", AdministrativeUnitType.QISM, alexandria);
        saveUnit(7L, "القاهرة", "Cairo", AdministrativeUnitType.GOVERNORATE, null);

        // Damanhur: 1 lost + 1 found are counted, 1 completed post is NOT counted
        savePost(PostType.LOST, PostStatus.PUBLISHED, 510L);
        savePost(PostType.FOUND, PostStatus.MATCHED, 510L);
        savePost(PostType.LOST, PostStatus.COMPLETED, 510L);

        // Alexandria: 2 lost in Muntazah, 1 found in Al Raml, 1 completed (NOT counted)
        savePost(PostType.LOST, PostStatus.PUBLISHED, 10222L);
        savePost(PostType.LOST, PostStatus.PUBLISHED, 10222L);
        savePost(PostType.FOUND, PostStatus.PUBLISHED, 10066L);
        savePost(PostType.FOUND, PostStatus.COMPLETED, 10066L);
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

    private void savePost(PostType type, PostStatus status, Long unitId) {
        AdministrativeUnit unit = unitRepository.findById(unitId).orElseThrow();

        Location location = new Location();
        location.setGovernorate("test");
        location.setCity("test");
        location.setAdministrativeUnit(unit);
        location = locationRepository.save(location);

        Post post = new Post();
        post.setOwner(user);
        post.setType(type);
        post.setTitle("Test post");
        post.setPostDate(LocalDate.of(2026, 12, 1));
        post.setCategory(category);
        post.setLocation(location);
        post.setStatus(status);
        postRepository.save(post);
    }

    @Test
    void shouldCountDamanhurPosts() {
        NearbyStatsResponse result = statsService.getNearbyStats("دمنهور", "محافظة البحيرة");

        assertTrue(result.matched());
        assertEquals(2, result.total());   // the COMPLETED post is not counted
        assertEquals(1, result.lost());
        assertEquals(1, result.found());
        assertEquals(2, result.recent().size());
    }

    @Test
    void shouldCombineAllAlexandriaDistrictsIntoOneTotal() {
        NearbyStatsResponse result = statsService.getNearbyStats("الإسكندرية", "محافظة الإسكندرية");

        assertTrue(result.matched());
        assertEquals(3, result.total());   // 2 lost (Muntazah) + 1 found (Al Raml)
        assertEquals(2, result.lost());
        assertEquals(1, result.found());   // the COMPLETED post is not counted
    }

    // Open-Meteo really sends city "الإسكندرية" (with hamza) but governorate "الاسكندرية"
    // (no hamza, no "محافظة"), so different spellings of the same name must still match.
    @Test
    void shouldIgnoreHamzaAndAccentDifferencesInNames() {
        // The test data stores "الإسكندرية" (with hamza)
        assertEquals(3, statsService.getNearbyStats("الإسكندرية", "الاسكندرية").total());
        assertEquals(3, statsService.getNearbyStats("الاسكندرية", "الاسكندرية").total());
        assertEquals(3, statsService.getNearbyStats("الاسكندريه", "الإسكندرية").total());
        // English accent and capital letters are ignored too
        assertEquals(2, statsService.getNearbyStats("Damanhūr", "Beheira Governorate").total());
    }

    @Test
    void shouldMatchEnglishNamesToo() {
        assertEquals(3, statsService.getNearbyStats("Alexandria", "Alexandria Governorate").total());
        assertEquals(2, statsService.getNearbyStats("damanhur", "Beheira Governorate").total());
    }

    @Test
    void shouldCountASingleDistrictOnlyForThatDistrict() {
        NearbyStatsResponse result = statsService.getNearbyStats("قسم المنتزة", "محافظة الإسكندرية");

        assertTrue(result.matched());
        assertEquals(2, result.total());
    }

    @Test
    void shouldReturnMatchedWithZeroForGovernorateWithoutPosts() {
        NearbyStatsResponse result = statsService.getNearbyStats("القاهرة", "محافظة القاهرة");

        assertTrue(result.matched());   // the place exists, there are just no reports yet
        assertEquals(0, result.total());
    }

    @Test
    void shouldNotMatchUnknownCity() {
        assertFalse(statsService.getNearbyStats("مدينة غير موجودة", "محافظة البحيرة").matched());
    }

    @Test
    void shouldNotMatchCityInTheWrongGovernorate() {
        // Damanhur is in Beheira, not in Alexandria
        assertFalse(statsService.getNearbyStats("دمنهور", "محافظة الإسكندرية").matched());
    }

    @Test
    void shouldNotMatchUnknownGovernorate() {
        assertFalse(statsService.getNearbyStats("دمنهور", "محافظة وهمية").matched());
    }

    @Test
    void shouldNotMatchEmptyNames() {
        assertFalse(statsService.getNearbyStats("  ", "محافظة البحيرة").matched());
    }

    @Test
    void shouldNotExposePrivateData() {
        NearbyStatsResponse result = statsService.getNearbyStats("دمنهور", "البحيرة");

        // RecentReport only has type, categoryName and postDate (no title, owner, street...)
        assertEquals("Phone", result.recent().get(0).categoryName());
        assertEquals(3, NearbyStatsResponse.RecentReport.class.getRecordComponents().length);
    }
}
