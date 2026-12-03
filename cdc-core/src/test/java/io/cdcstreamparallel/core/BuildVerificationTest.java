package io.cdcstreamparallel.core;

import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class BuildVerificationTest {

    @Test
    void requiresJava25OrNewer() {
        assertTrue(Runtime.version().feature() >= 25, "Java 25 or newer is required");
    }
}
