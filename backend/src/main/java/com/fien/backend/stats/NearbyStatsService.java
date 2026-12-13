package com.fien.backend.stats;

import com.fien.backend.location.AdministrativeUnit;
import com.fien.backend.location.AdministrativeUnitRepository;
import com.fien.backend.location.AdministrativeUnitType;
import com.fien.backend.post.Post;
import com.fien.backend.post.PostRepository;
import com.fien.backend.post.PostStatus;
import com.fien.backend.post.PostType;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Transactional(readOnly = true)
public class NearbyStatsService {

    // Only approved posts are counted (the same ones the app shows in Browse)
    private static final List<PostStatus> COUNTED_STATUSES =
        List.of(PostStatus.PUBLISHED, PostStatus.MATCHED);

    // Open-Meteo writes the governorate as "محافظة البحيرة",
    // but our database stores just "البحيرة"
    private static final String GOVERNORATE_PREFIX = "محافظة ";

    private static final int MAX_NAME_LENGTH = 100;

    private final PostRepository postRepository;
    private final AdministrativeUnitRepository unitRepository;

    public NearbyStatsService(
        PostRepository postRepository,
        AdministrativeUnitRepository unitRepository
    ) {
        this.postRepository = postRepository;
        this.unitRepository = unitRepository;
    }

    public NearbyStatsResponse getNearbyStats(String city, String governorate) {

        String cleanCity = city.trim();
        String cleanGovernorate = cleanGovernorateName(governorate);

        // Empty or very long values cannot be matched
        if (cleanCity.isEmpty()
                || cleanGovernorate.isEmpty()
                || cleanCity.length() > MAX_NAME_LENGTH
                || cleanGovernorate.length() > MAX_NAME_LENGTH) {
            return NearbyStatsResponse.notMatched(cleanCity, cleanGovernorate);
        }

        // Step 1: does this city really exist in this governorate in our data?
        if (!cityExists(cleanCity, cleanGovernorate)) {
            return NearbyStatsResponse.notMatched(cleanCity, cleanGovernorate);
        }

        // Step 2: count the posts of this city
        long lost = postRepository
            .countByLocation_CityAndLocation_GovernorateAndTypeAndStatusIn(
                cleanCity, cleanGovernorate, PostType.LOST, COUNTED_STATUSES
            );

        long found = postRepository
            .countByLocation_CityAndLocation_GovernorateAndTypeAndStatusIn(
                cleanCity, cleanGovernorate, PostType.FOUND, COUNTED_STATUSES
            );

        // Step 3: the 5 newest posts (only safe fields are copied)
        List<NearbyStatsResponse.RecentReport> recent = postRepository
            .findTop5ByLocation_CityAndLocation_GovernorateAndStatusInOrderByCreatedAtDesc(
                cleanCity, cleanGovernorate, COUNTED_STATUSES
            )
            .stream()
            .map(this::toRecentReport)
            .toList();

        return new NearbyStatsResponse(
            true, cleanCity, cleanGovernorate, lost + found, lost, found, recent
        );
    }

    // Removes the word "محافظة " from the start of the name
    private String cleanGovernorateName(String governorate) {
        String name = governorate.trim();

        if (name.startsWith(GOVERNORATE_PREFIX)) {
            name = name.substring(GOVERNORATE_PREFIX.length()).trim();
        }

        return name;
    }

    // True if a city / markaz / qism with this Arabic name exists inside this governorate
    private boolean cityExists(String cityName, String governorateName) {

        List<AdministrativeUnit> candidates =
            unitRepository.findByNameArContainingIgnoreCaseAndActiveTrue(cityName);

        for (AdministrativeUnit unit : candidates) {
            boolean sameName = unit.getNameAr().equals(cityName);

            if (sameName
                    && isSelectableCityType(unit.getUnitType())
                    && isInsideGovernorate(unit, governorateName)) {
                return true;
            }
        }

        return false;
    }

    // These are the same types the app lets users choose when creating a post
    private boolean isSelectableCityType(AdministrativeUnitType type) {
        return type == AdministrativeUnitType.CITY
            || type == AdministrativeUnitType.MARKAZ
            || type == AdministrativeUnitType.MARKAZ_AND_CITY
            || type == AdministrativeUnitType.QISM;
    }

    // Walks up the parents until it finds the governorate
    private boolean isInsideGovernorate(AdministrativeUnit unit, String governorateName) {
        AdministrativeUnit current = unit;

        while (current != null) {
            if (current.getUnitType() == AdministrativeUnitType.GOVERNORATE
                    && current.getNameAr().equals(governorateName)) {
                return true;
            }
            current = current.getParent();
        }

        return false;
    }

    private NearbyStatsResponse.RecentReport toRecentReport(Post post) {
        return new NearbyStatsResponse.RecentReport(
            post.getType().name(),
            post.getCategory().getCategoryName(),
            post.getPostDate()
        );
    }
}
