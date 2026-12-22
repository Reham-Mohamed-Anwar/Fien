package com.fien.backend.stats;

import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.LocalDate;
import java.util.List;

import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

// API (controller) test: checks the HTTP answer and the JSON field names the website reads.
// The service is a mock, so this test does not touch any database.
class NearbyStatsControllerTest {

    private final NearbyStatsService statsService = mock(NearbyStatsService.class);

    private final MockMvc mockMvc = MockMvcBuilders
            .standaloneSetup(new NearbyStatsController(statsService))
            .build();

    @Test
    void shouldReturnStatisticsWithTheFieldsTheWebsiteExpects() throws Exception {
        NearbyStatsResponse response = new NearbyStatsResponse(
                true, "الإسكندرية", "الإسكندرية", 3, 2, 1,
                List.of(new NearbyStatsResponse.RecentReport(
                        "LOST", "Phone", LocalDate.of(2026, 12, 1))));

        when(statsService.getNearbyStats("الإسكندرية", "محافظة الإسكندرية")).thenReturn(response);

        mockMvc.perform(get("/api/public/stats/nearby")
                .param("city", "الإسكندرية")
                .param("governorate", "محافظة الإسكندرية"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.matched").value(true))
                .andExpect(jsonPath("$.total").value(3))
                .andExpect(jsonPath("$.lost").value(2))
                .andExpect(jsonPath("$.found").value(1))
                .andExpect(jsonPath("$.city").value("الإسكندرية"))
                .andExpect(jsonPath("$.governorate").value("الإسكندرية"))
                .andExpect(jsonPath("$.recent[0].type").value("LOST"))
                .andExpect(jsonPath("$.recent[0].categoryName").value("Phone"))
                .andExpect(jsonPath("$.recent[0].postDate").exists());
    }

    @Test
    void shouldAnswerOkWithMatchedFalseWhenCityIsUnknown() throws Exception {
        when(statsService.getNearbyStats("x", "y"))
                .thenReturn(NearbyStatsResponse.notMatched("x", "y"));

        mockMvc.perform(get("/api/public/stats/nearby")
                .param("city", "x")
                .param("governorate", "y"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.matched").value(false))
                .andExpect(jsonPath("$.total").value(0));
    }

    @Test
    void shouldReturn400WhenParametersAreMissing() throws Exception {
        mockMvc.perform(get("/api/public/stats/nearby").param("city", "دمنهور"))
                .andExpect(status().isBadRequest());
    }
}
