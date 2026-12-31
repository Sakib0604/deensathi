package com.studio71.deensathi.jobs.banner;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;

class BannerCheckTest {
    static final LocalDate TODAY = LocalDate.of(2027, 1, 20);

    static Map<String, Object> request(Map<String, Object> changes) {
        var request = new HashMap<String, Object>(Map.of("bn", "ঈদ মোবারক", "en", " Eid ", "until", "2027-01-20"));
        request.putAll(changes);
        return request;
    }

    @Test
    void goodOnesPass() {
        var checked = BannerCheck.check(request(Map.of()), TODAY);
        assertThat(checked.problem()).isEmpty();
        assertThat(checked.value()).isEqualTo(Map.of("bn", "ঈদ মোবারক", "en", "Eid", "until", "2027-01-20"));
        for (var good : List.<Map<String, Object>>of(
                Map.of("en", ""), Map.of("until", ""), Map.of("bn", "আ".repeat(200)), Map.of("until", "2027-02-20"))) {
            assertThat(BannerCheck.check(request(good), TODAY).problem()).as("%s", good).isEmpty();
        }
        assertThat(BannerCheck.check(request(Map.of("bn", " ", "en", "")), TODAY).value()).isEmpty();
    }

    @Test
    void anythingElseIsRefused() {
        for (var bad : List.<Map<String, Object>>of(
                Map.of("bn", ""), Map.of("bn", 1), Map.of("bn", "আ".repeat(201)), Map.of("en", "x".repeat(201)),
                Map.of("until", "2027-01-19"), Map.of("until", "2027-02-21"), Map.of("until", "2027-02-31"),
                Map.of("until", "soon"), Map.of("until", 3))) {
            assertThat(BannerCheck.check(request(bad), TODAY).problem()).as("%s", bad).isPresent();
        }
        assertThat(BannerCheck.check(Map.of(), TODAY).problem()).isPresent();
    }
}
