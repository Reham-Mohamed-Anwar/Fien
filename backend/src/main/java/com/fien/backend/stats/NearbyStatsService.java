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

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.List;

@Service
@Transactional(readOnly = true)
public class NearbyStatsService {

    // Only approved posts are counted (the same ones the app shows in Browse)
    private static final List<PostStatus> COUNTED_STATUSES =
        List.of(PostStatus.PUBLISHED, PostStatus.MATCHED);

    // Open-Meteo writes "محافظة البحيرة" (Arabic) or "Beheira Governorate" (English),
    // but our database stores just "البحيرة" / "Beheira"
    private static final String ARABIC_GOVERNORATE_PREFIX = "محافظة ";
    private static final String ENGLISH_GOVERNORATE_SUFFIX = " Governorate";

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

        // Step 1: find the governorate in our data
        AdministrativeUnit governorateUnit = findGovernorate(cleanGovernorate);
        if (governorateUnit == null) {
            return NearbyStatsResponse.notMatched(cleanCity, cleanGovernorate);
        }

        // Step 2: find the place the user chose.
        // It is either the governorate itself (e.g. Alexandria) or a city inside it.
        AdministrativeUnit selectedUnit = findSelectedUnit(cleanCity, governorateUnit);
        if (selectedUnit == null) {
            return NearbyStatsResponse.notMatched(cleanCity, cleanGovernorate);
        }

        // Step 3: the selected unit AND everything below it
        // (for a governorate: all its districts) are counted as ONE total
        List<Long> unitIds = collectUnitAndDescendantIds(selectedUnit);

        long lost = postRepository
            .countByLocation_AdministrativeUnit_IdInAndTypeAndStatusIn(
                unitIds, PostType.LOST, COUNTED_STATUSES
            );

        long found = postRepository
            .countByLocation_AdministrativeUnit_IdInAndTypeAndStatusIn(
                unitIds, PostType.FOUND, COUNTED_STATUSES
            );

        // Step 4: the 5 newest posts (only safe fields are copied)
        List<NearbyStatsResponse.RecentReport> recent = postRepository
            .findTop5ByLocation_AdministrativeUnit_IdInAndStatusInOrderByCreatedAtDesc(
                unitIds, COUNTED_STATUSES
            )
            .stream()
            .map(this::toRecentReport)
            .toList();

        return new NearbyStatsResponse(
            true, cleanCity, cleanGovernorate, lost + found, lost, found, recent
        );
    }

    // Removes "محافظة " or " Governorate" from the governorate name
    private String cleanGovernorateName(String governorate) {
        String name = governorate.trim();

        if (name.startsWith(ARABIC_GOVERNORATE_PREFIX)) {
            name = name.substring(ARABIC_GOVERNORATE_PREFIX.length()).trim();
        }

        if (name.toLowerCase().endsWith(ENGLISH_GOVERNORATE_SUFFIX.toLowerCase())) {
            int newLength = name.length() - ENGLISH_GOVERNORATE_SUFFIX.length();
            name = name.substring(0, newLength).trim();
        }

        return name;
    }

    // Looks for a governorate with this Arabic or English name
    private AdministrativeUnit findGovernorate(String governorateName) {
        List<AdministrativeUnit> governorates = unitRepository
            .findByUnitTypeAndActiveTrueOrderByNameArAsc(AdministrativeUnitType.GOVERNORATE);

        for (AdministrativeUnit governorate : governorates) {
            if (hasName(governorate, governorateName)) {
                return governorate;
            }
        }

        return null;
    }

    // Returns the governorate itself if the city name is the governorate name,
    // otherwise a city / markaz / qism with that name inside the governorate.
    private AdministrativeUnit findSelectedUnit(String cityName, AdministrativeUnit governorate) {

        if (hasName(governorate, cityName)) {
            return governorate;
        }

        // We look only inside the chosen governorate (its children and grandchildren,
        // e.g. governorate -> markaz -> qism). We do NOT use a database "LIKE" search,
        // because it would not treat "الإسكندرية" and "الاسكندرية" as the same word.
        List<AdministrativeUnit> children =
            unitRepository.findByParent_IdAndActiveTrueOrderByNameArAsc(governorate.getId());

        List<AdministrativeUnit> candidates = new ArrayList<>(children);
        for (AdministrativeUnit child : children) {
            candidates.addAll(
                unitRepository.findByParent_IdAndActiveTrueOrderByNameArAsc(child.getId())
            );
        }

        for (AdministrativeUnit unit : candidates) {
            if (isSelectableCityType(unit.getUnitType()) && hasName(unit, cityName)) {
                return unit;
            }
        }

        return null;
    }

    // True if the Arabic or the English name matches.
    // Both names are "normalized" first, so small spelling differences do not matter.
    private boolean hasName(AdministrativeUnit unit, String name) {
        String wanted = normalizeName(name);
        boolean sameArabic = wanted.equals(normalizeName(unit.getNameAr()));
        boolean sameEnglish = unit.getNameEn() != null
            && wanted.equals(normalizeName(unit.getNameEn()));
        return sameArabic || sameEnglish;
    }

    // Makes different spellings of the same name look the same:
    //   "الإسكندرية" and "الاسكندرية" -> same (hamza on alef is removed)
    //   "Damanhūr" and "damanhur"     -> same (accents and capital letters are ignored)
    private String normalizeName(String name) {
        if (name == null) {
            return "";
        }

        // Split letters from their marks (أ becomes ا + hamza mark), then drop all marks
        // (Arabic hamza/diacritics and English accents)
        String result = Normalizer.normalize(name.trim(), Normalizer.Form.NFD)
            .replaceAll("\\p{M}+", "");

        result = result
            .replace('ٱ', 'ا')      // alef wasla
            .replace('ى', 'ي')      // alef maksura -> ya
            .replace('ة', 'ه')      // ta marbuta -> ha
            .replace("ـ", "")       // tatweel (the stretching line)
            .toLowerCase();

        // Several spaces become one space
        return result.replaceAll("\\s+", " ");
    }

    // These are the same types the app lets users choose when creating a post
    private boolean isSelectableCityType(AdministrativeUnitType type) {
        return type == AdministrativeUnitType.CITY
            || type == AdministrativeUnitType.MARKAZ
            || type == AdministrativeUnitType.MARKAZ_AND_CITY
            || type == AdministrativeUnitType.QISM;
    }

    // Collects the id of the unit and the ids of all units below it.
    // Example: Alexandria -> all its qisms (and anything below them).
    private List<Long> collectUnitAndDescendantIds(AdministrativeUnit unit) {
        List<Long> ids = new ArrayList<>();
        List<Long> toVisit = new ArrayList<>();
        toVisit.add(unit.getId());

        while (!toVisit.isEmpty()) {
            Long currentId = toVisit.remove(0);
            ids.add(currentId);

            List<AdministrativeUnit> children =
                unitRepository.findByParent_IdAndActiveTrueOrderByNameArAsc(currentId);

            for (AdministrativeUnit child : children) {
                toVisit.add(child.getId());
            }
        }

        return ids;
    }

    private NearbyStatsResponse.RecentReport toRecentReport(Post post) {
        return new NearbyStatsResponse.RecentReport(
            post.getType().name(),
            post.getCategory().getCategoryName(),
            post.getPostDate()
        );
    }
}
