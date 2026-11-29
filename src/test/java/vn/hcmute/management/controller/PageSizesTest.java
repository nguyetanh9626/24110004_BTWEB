package vn.hcmute.management.controller;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class PageSizesTest {

    @ParameterizedTest
    @ValueSource(ints = { 3, 5, 10, 15, 20 })
    void allowedSizesAreKept(int size) {
        assertThat(PageSizes.normalize(size, 3)).isEqualTo(size);
    }

    @ParameterizedTest
    @ValueSource(ints = { -1, 0, 1, 4, 7, 21, 100, 100000, Integer.MAX_VALUE })
    void invalidSizesFallBackToDefault(int size) {
        assertThat(PageSizes.normalize(size, 3)).isEqualTo(3);
        assertThat(PageSizes.normalize(size, 5)).isEqualTo(5);
    }

    @Test
    void missingSizeUsesDefault() {
        assertThat(PageSizes.normalize(null, 5)).isEqualTo(5);
    }

    @Test
    void pageBelowOneBecomesOne() {
        assertThat(PageSizes.normalizePage(null)).isEqualTo(1);
        assertThat(PageSizes.normalizePage(0)).isEqualTo(1);
        assertThat(PageSizes.normalizePage(-5)).isEqualTo(1);
        assertThat(PageSizes.normalizePage(Integer.MIN_VALUE)).isEqualTo(1);
        assertThat(PageSizes.normalizePage(4)).isEqualTo(4);
    }
}
